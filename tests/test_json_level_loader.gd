extends SceneTree

func _init() -> void:
	print("--- Running Pathbreak Strict JSON Loader Tests ---")
	var tests: Array[Callable] = [
		test_valid_end_endpoint,
		test_valid_start_endpoint,
		test_direction_mismatch_rejected,
		test_level_id_mismatch_rejected,
		test_invalid_endpoint_rejected,
		test_missing_direction_rejected,
		test_fractional_coordinate_rejected,
		test_nonpositive_lives_rejected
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

func _decode(data: Dictionary) -> Dictionary:
	return LevelJsonLoader.decode_data(data, 42, "Normal")

func _decoded_level(data: Dictionary) -> PuzzleLevelData:
	return _decode(data).get("level", null) as PuzzleLevelData

func test_valid_end_endpoint() -> bool:
	var result := _decode(_base_data())
	var level: PuzzleLevelData = result.get("level", null)
	var errors: PackedStringArray = result.get("errors", PackedStringArray())
	return (
		level != null
		and errors.is_empty()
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
	var level := _decoded_level(data)
	return (
		level != null
		and level.pieces[0].exit_direction == Vector2i.LEFT
		and level.pieces[0].head_endpoint == PathVisualGeometry.HeadEndpoint.START
	)

func test_direction_mismatch_rejected() -> bool:
	var data := _base_data()
	data["pieces"][0]["direction"] = [0, 1]
	return _decoded_level(data) == null

func test_level_id_mismatch_rejected() -> bool:
	var data := _base_data()
	data["level_id"] = 99
	return _decoded_level(data) == null

func test_invalid_endpoint_rejected() -> bool:
	var data := _base_data()
	data["pieces"][0]["head_endpoint"] = "middle"
	return _decoded_level(data) == null

func test_missing_direction_rejected() -> bool:
	var data := _base_data()
	data["pieces"][0].erase("direction")
	return _decoded_level(data) == null

func test_fractional_coordinate_rejected() -> bool:
	var data := _base_data()
	data["pieces"][0]["cells"] = [[1, 1], [2.5, 1]]
	return _decoded_level(data) == null

func test_nonpositive_lives_rejected() -> bool:
	var data := _base_data()
	data["lives"] = 0
	return _decoded_level(data) == null
