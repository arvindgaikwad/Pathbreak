class_name LevelCatalog
extends RefCounted

const MAX_SCAN_LEVELS := 1000
const FOUNDATION_LEVEL_COUNT := 10

static func get_total_levels() -> int:
	var total := 0
	for level_number in range(1, MAX_SCAN_LEVELS + 1):
		if not level_exists(level_number):
			break
		total += 1
	return total

static func level_exists(level_number: int) -> bool:
	if level_number <= 0:
		return false
	return (
		FileAccess.file_exists("res://data/level%d.json" % level_number)
		or ResourceLoader.exists("res://data/levels/level_%d.tres" % level_number)
	)

static func get_pattern_level_count() -> int:
	return maxi(get_total_levels() - FOUNDATION_LEVEL_COUNT, 0)
