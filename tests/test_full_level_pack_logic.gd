extends SceneTree

func _init() -> void:
	print("--- Running Pathbreak Full Level Pack Logic Audit ---")
	var manifest := _load_pattern_manifest()
	var manifest_by_level: Dictionary = {}
	for entry in manifest.get("levels", []):
		if entry is Dictionary:
			manifest_by_level[int(entry.get("level", 0))] = entry

	var total_levels := LevelCatalog.get_total_levels()
	var passed := 0
	for level_number in range(1, total_levels + 1):
		if _audit_level(level_number, manifest_by_level):
			passed += 1

	print("Full level pack logic: %d/%d passed" % [passed, total_levels])
	quit(0 if passed == total_levels else 1)

func _audit_level(level_number: int, manifest_by_level: Dictionary) -> bool:
	var path := "res://data/level%d.json" % level_number
	var result := LevelJsonLoader.load_file(
		path,
		level_number,
		_fallback_difficulty(level_number)
	)
	var errors: PackedStringArray = result.get("errors", PackedStringArray())
	if not errors.is_empty():
		push_error("Strict loader rejected level %d: %s" % [level_number, errors])
		return false
	var level: PuzzleLevelData = result.get("level", null)
	if level == null:
		push_error("Strict loader returned no level for %d." % level_number)
		return false

	var openings := LevelSolver.get_initial_escapable_piece_ids(level)
	if openings.is_empty():
		push_error("Level %d has no opening move." % level_number)
		return false

	var solution := LevelSolver.find_one_solution(level)
	if solution.size() != level.pieces.size():
		push_error("Level %d does not have a full-clear solution." % level_number)
		return false

	var opening_ratio := float(openings.size()) / float(level.pieces.size())
	if level_number >= 4 and opening_ratio > LevelQualityAnalyzer.MAX_PATTERN_OPENING_RATIO:
		push_error(
			"Level %d is too open for post-tutorial production: %.0f%%." % [
				level_number,
				opening_ratio * 100.0
			]
		)
		return false

	if level_number >= 11:
		if not bool(LevelQualityAnalyzer.analyze(level)["passes_pattern_gate"]):
			push_error(
				"Pattern level %d failed quality gate: %s" % [
					level_number,
					LevelQualityAnalyzer.pattern_gate_error(level)
				]
			)
			return false
		if not manifest_by_level.has(level_number):
			push_error("Pattern manifest is missing level %d." % level_number)
			return false
		var entry: Dictionary = manifest_by_level[level_number]
		if int(entry.get("pieces", -1)) != level.pieces.size():
			push_error("Manifest piece count is stale for level %d." % level_number)
			return false
		if int(entry.get("openings", -1)) != openings.size():
			push_error("Manifest opening count is stale for level %d." % level_number)
			return false
		if str(entry.get("difficulty", "")) != level.difficulty:
			push_error("Manifest difficulty is stale for level %d." % level_number)
			return false

	return true

func _fallback_difficulty(level_number: int) -> String:
	if level_number <= 3:
		return "Easy"
	if level_number <= 7:
		return "Normal"
	return "Hard"

func _load_pattern_manifest() -> Dictionary:
	var file := FileAccess.open("res://data/pattern_pack_100_manifest.json", FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}
