extends SceneTree

func _init() -> void:
	print("--- Running Pathbreak 100 Unique Pattern Gallery Tests ---")
	var passed := 0
	var seen_names: Dictionary = {}
	var seen_signatures: Dictionary = {}
	for level_number in range(11, 111):
		if _validate_pattern_level(level_number, seen_names, seen_signatures):
			passed += 1
	print("Unique pattern pack levels: %d/100 passed" % passed)
	quit(0 if passed == 100 else 1)

func _validate_pattern_level(
	level_number: int,
	seen_names: Dictionary,
	seen_signatures: Dictionary
) -> bool:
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
	var pattern_name := str(data.get("pattern", ""))
	if pattern_name.is_empty():
		push_error("Pattern metadata missing in level %d." % level_number)
		return false
	if seen_names.has(pattern_name):
		push_error("Duplicate pattern name %s in levels %d and %d." % [
			pattern_name,
			int(seen_names[pattern_name]),
			level_number
		])
		return false
	seen_names[pattern_name] = level_number

	var level := PuzzleLevelData.new()
	level.level_id = level_number
	level.board_size = Vector2i(int(data.get("width", 9)), int(data.get("height", 9)))
	level.difficulty = str(data.get("difficulty", "Normal"))
	level.starting_lives = int(data.get("lives", 3))
	var piece_id := 1
	var occupied_cells: Array[String] = []
	for raw_piece in data.get("pieces", []):
		if not raw_piece is Dictionary:
			continue
		var direction_data: Array = raw_piece.get("direction", [0, 0])
		if direction_data.size() < 2:
			return false
		var raw_cells: Array = raw_piece.get("cells", [])
		for raw_cell in raw_cells:
			if raw_cell is Array and raw_cell.size() >= 2:
				occupied_cells.append("%d,%d" % [int(raw_cell[0]), int(raw_cell[1])])
		level.pieces.append(PuzzlePieceData.create(
			piece_id,
			raw_cells,
			Vector2i(int(direction_data[0]), int(direction_data[1]))
		))
		piece_id += 1

	if level.pieces.size() < 4:
		push_error("Pattern level %d has too few pieces for a production puzzle." % level_number)
		return false

	occupied_cells.sort()
	var silhouette_signature := "|".join(PackedStringArray(occupied_cells))
	if seen_signatures.has(silhouette_signature):
		push_error("Duplicate playable silhouette in levels %d and %d." % [
			int(seen_signatures[silhouette_signature]),
			level_number
		])
		return false
	seen_signatures[silhouette_signature] = level_number

	var errors := LevelDataValidator.validate(level)
	if not errors.is_empty():
		push_error("Level %d validation failed: %s" % [level_number, errors])
		return false
	if LevelSolver.get_initial_escapable_piece_ids(level).is_empty():
		push_error("Level %d has no opening move." % level_number)
		return false

	var quality_report := LevelQualityAnalyzer.analyze(level)
	if not bool(quality_report["passes_pattern_gate"]):
		push_error(
			"Level %d failed pattern logic gate: %s" % [
				level_number,
				LevelQualityAnalyzer.pattern_gate_error(level)
			]
		)
		return false
	var solution := LevelSolver.find_one_solution(level)
	if solution.size() != level.pieces.size():
		push_error("Level %d is not fully solver-clearable." % level_number)
		return false
	return true
