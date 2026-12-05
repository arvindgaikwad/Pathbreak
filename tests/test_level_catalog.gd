extends SceneTree

func _init() -> void:
	print("--- Running Pathbreak Level Catalog Test ---")
	var passed := true
	var total_levels := LevelCatalog.get_total_levels()
	var expected_total := _expected_total_from_manifest()

	if total_levels <= 0:
		push_error("Level catalog found no levels.")
		passed = false
	if expected_total > 0 and total_levels != expected_total:
		push_error(
			"Level catalog expected %d levels from manifest, found %d." % [
				expected_total,
				total_levels
			]
		)
		passed = false
	if not LevelCatalog.level_exists(total_levels):
		push_error("Catalog last level %d does not exist." % total_levels)
		passed = false
	if LevelCatalog.level_exists(total_levels + 1):
		push_error("Catalog should stop at the first missing level after %d." % total_levels)
		passed = false

	print(
		"Level catalog: total=%d pattern_levels=%d (%s)" % [
			total_levels,
			LevelCatalog.get_pattern_level_count(),
			"PASS" if passed else "FAIL"
		]
	)
	quit(0 if passed else 1)

func _expected_total_from_manifest() -> int:
	var path := "res://data/pattern_pack_100_manifest.json"
	if not FileAccess.file_exists(path):
		return 0
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return 0
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return 0
	var data: Dictionary = parsed
	return int(data.get("last_level", 0))
