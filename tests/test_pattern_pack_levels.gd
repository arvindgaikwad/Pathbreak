extends SceneTree

func _init() -> void:
	print("--- Running Pathbreak Pattern Pack Tests ---")
	var passed := 0
	for level_number in range(11, 111):
		if _validate_pattern_level(level_number):
			passed += 1
	print("Pattern pack levels: %d/100 passed" % passed)
	quit(0 if passed == 100 else 1)

func _validate_pattern_level(level_number: int) -> bool:
	var path := "res://data/level%d.json" % level_number
	if not FileAccess.file_exists(path):
		push_error("Missing pattern level %d." % level_number)
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Invalid JSON in level %d." % level_number)
		return false
	var data: Dictionary = parsed
	if str(data.get("pattern", "")).is_empty():
		push_error("Pattern metadata missing in level %d." % level_number)
		return false
	var level := PuzzleLevelData.new()
	level.level_id = level_number
	level.board_size = Vector2i(int(data.get("width", 9)), int(data.get("height", 9)))
	level.difficulty = str(data.get("difficulty", "Normal"))
	level.starting_lives = int(data.get("lives", 3))
	var piece_id := 1
	for raw_piece in data.get("pieces", []):
		if not raw_piece is Dictionary:
			continue
		var direction_data: Array = raw_piece.get("direction", [0, 0])
		if direction_data.size() < 2:
			return false
		level.pieces.append(PuzzlePieceData.create(
			piece_id,
			raw_piece.get("cells", []),
			Vector2i(int(direction_data[0]), int(direction_data[1]))
		))
		piece_id += 1
	var errors := LevelDataValidator.validate(level)
	if not errors.is_empty():
		push_error("Level %d validation failed: %s" % [level_number, errors])
		return false
	if LevelSolver.get_initial_escapable_piece_ids(level).is_empty():
		push_error("Level %d has no opening move." % level_number)
		return false
	var solution := LevelSolver.find_one_solution(level)
	if solution.size() != level.pieces.size():
		push_error("Level %d is not fully solver-clearable." % level_number)
		return false
	return true
