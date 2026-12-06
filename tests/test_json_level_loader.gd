extends SceneTree

const LevelManagerScript = preload("res://scripts/gameplay/level_manager.gd")
const TEMP_PATH := "user://pathbreak_loader_zero_trust.json"

func _init() -> void:
	print("--- Running Pathbreak Strict JSON Loader Tests ---")
	var tests: Array[Callable] = [
		test_valid_end_endpoint,
		test_valid_start_endpoint,
		test_direction_mismatch_rejected,
		test_level_id_mismatch_rejected,
		test_invalid_endpoint_rejected,
		test_missing_direction_rejected
	]
	var passed := 0
	for test_index in range(tests.size()):
		var result: bool = tests[test_index].call()
		print("%s Strict loader test %d" % ["PASS" if result else "FAIL", test_index + 1])
		if result:
			passed += 1
	print("Strict JSON loader: %d/%d passed" % [passed, tests.size()])
	quit(0 if passed == tests.size() else 1)

func _base_data() -> Dictionary:
	return {
		"level_id": 42,
		"width": 4,
		"height": 4,
		"difficulty": "Easy",
		"lives": 3,
		"pieces": [
			{
				"cells": [[1, 1], [2, 1]],
				"direction": [1, 0],
				"head_endpoint": "end"
			}
		]
	}

func _load(data: Dictionary) -> PuzzleLevelData:
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		return null
	file.store_string(JSON.stringify(data))
	file = null
	var manager = LevelManagerScript.new()
	var level: PuzzleLevelData = manager._load_json_level(TEMP_PATH, 42)
	manager.free()
	return level

func test_valid_end_endpoint() -> bool:
	var level := _load(_base_data())
	return (
		level != null
		and level.pieces.size() == 1
		and level.pieces[0].exit_direction == Vector2i.RIGHT
		and level.pieces[0].head_endpoint == PathVisualGeometry.HeadEndpoint.END
	)

func test_valid_start_endpoint() -> bool:
	var data := _base_data()
	data["pieces"][0] = {
		"cells": [[2, 1], [3, 1]],
		"direction": [-1, 0],
		"head_endpoint": "start"
	}
	var level := _load(data)
	return (
		level != null
		and level.pieces[0].exit_direction == Vector2i.LEFT
		and level.pieces[0].head_endpoint == PathVisualGeometry.HeadEndpoint.START
	)

func test_direction_mismatch_rejected() -> bool:
	var data := _base_data()
	data["pieces"][0]["direction"] = [0, 1]
	return _load(data) == null

func test_level_id_mismatch_rejected() -> bool:
	var data := _base_data()
	data["level_id"] = 99
	return _load(data) == null

func test_invalid_endpoint_rejected() -> bool:
	var data := _base_data()
	data["pieces"][0]["head_endpoint"] = "middle"
	return _load(data) == null

func test_missing_direction_rejected() -> bool:
	var data := _base_data()
	data["pieces"][0].erase("direction")
	return _load(data) == null
