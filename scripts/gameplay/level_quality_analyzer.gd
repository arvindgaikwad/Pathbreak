class_name LevelQualityAnalyzer
extends RefCounted

const MAX_PATTERN_OPENING_RATIO := 0.60

static func analyze(level: PuzzleLevelData) -> Dictionary:
	var piece_count := 0
	var opening_count := 0
	if level != null:
		piece_count = level.pieces.size()
		opening_count = LevelSolver.get_initial_escapable_piece_ids(level).size()

	var opening_ratio := 0.0
	if piece_count > 0:
		opening_ratio = float(opening_count) / float(piece_count)

	return {
		"piece_count": piece_count,
		"opening_count": opening_count,
		"blocked_at_start": maxi(piece_count - opening_count, 0),
		"opening_ratio": opening_ratio,
		"has_dependency": piece_count > 1 and opening_count < piece_count,
		"passes_pattern_gate": (
			piece_count >= 4
			and opening_count > 0
			and opening_count < piece_count
			and opening_ratio <= MAX_PATTERN_OPENING_RATIO
		)
	}

static func pattern_gate_error(level: PuzzleLevelData) -> String:
	var report := analyze(level)
	if int(report["piece_count"]) < 4:
		return "Pattern puzzle needs at least four pieces."
	if int(report["opening_count"]) <= 0:
		return "Pattern puzzle needs at least one opening move."
	if int(report["opening_count"]) >= int(report["piece_count"]):
		return "Pattern puzzle is trivial: every piece is escapable at the start."
	if float(report["opening_ratio"]) > MAX_PATTERN_OPENING_RATIO:
		return (
			"Pattern puzzle is too open: %.0f%% of pieces are immediately escapable." %
			(float(report["opening_ratio"]) * 100.0)
		)
	return ""
