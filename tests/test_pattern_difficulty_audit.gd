extends SceneTree

const SAMPLE_LEVELS: Array[int] = [
	11, # Heart — Easy / branching baseline
	17, # Pine Tree — Easy / forced-chain baseline
	28, # Mountain — Easy / denser baseline
	16, # Tree — Normal / branching
	19, # Mushroom — Normal / forced-chain
	52, # House — Normal / narrow opening
	13, # Flower — Hard / visual + branching
	66, # Train — Hard / forced chain
	69  # Gift — Hard / single-opening chain
]

func _init() -> void:
	print("--- Running Pathbreak Pattern Difficulty Audit ---")
	var passed := true
	for level_number in SAMPLE_LEVELS:
		var level := _load_level(level_number)
		if level == null:
			push_error("Could not load calibration level %d." % level_number)
			passed = false
			continue
		var report := LevelSolver.analyze(level, 100000)
		var quality := LevelQualityAnalyzer.analyze(level)
		print(
			"Level %d %-14s %-6s | pieces=%d open=%d blocked=%d ratio=%.0f%% solutions=%s forced=%d branches=%d chain=%d" % [
				level_number,
				_level_pattern_name(level_number),
				level.difficulty,
				int(report["piece_count"]),
				int(report["opening_move_count"]),
				int(quality["blocked_at_start"]),
				float(quality["opening_ratio"]) * 100.0,
				("%d+" % int(report["solution_count"])) if bool(report["solution_count_capped"]) else str(report["solution_count"]),
				int(report["forced_state_count"]),
				int(report["branch_state_count"]),
				int(report["longest_forced_chain"])
			]
		)
		if not bool(report["solvable"]) or bool(report["reachable_dead_end"]):
			push_error("Calibration level %d has invalid solve structure." % level_number)
			passed = false

	print("Pattern difficulty audit: %s" % ("PASS" if passed else "FAIL"))
	quit(0 if passed else 1)

func _load_level(level_number: int) -> PuzzleLevelData:
	var path := "res://data/level%d.json" % level_number
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return null
	var data: Dictionary = parsed
	var level := PuzzleLevelData.new()
	level.level_id = level_number
	level.board_size = Vector2i(int(data.get("width", 9)), int(data.get("height", 9)))
	level.difficulty = str(data.get("difficulty", "Normal"))
	level.starting_lives = int(data.get("lives", 3))
	var piece_id := 1
	for raw_piece in data.get("pieces", []):
		if not raw_piece is Dictionary:
			continue
		var raw_data: Dictionary = raw_piece
		var direction_data: Array = raw_data.get("direction", [0, 0])
		if direction_data.size() < 2:
			return null
		level.pieces.append(PuzzlePieceData.create(
			piece_id,
			raw_data.get("cells", []),
			Vector2i(int(direction_data[0]), int(direction_data[1]))
		))
		piece_id += 1
	return level

func _level_pattern_name(level_number: int) -> String:
	var path := "res://data/level%d.json" % level_number
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return "Unknown"
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return "Unknown"
	var data: Dictionary = parsed
	return str(data.get("pattern", "Unknown"))
