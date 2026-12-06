extends SceneTree

func _init() -> void:
	print("--- Running Pathbreak Production Safety Tests ---")
	var passed := true

	var legacy_generator := _read_text("res://scripts/generate_random_levels.gd")
	if legacy_generator.contains("FileAccess.WRITE") or legacy_generator.contains("store_string("):
		push_error("Legacy random generator still contains production write logic.")
		passed = false
	if not legacy_generator.contains("disabled") and not legacy_generator.contains("Deprecated"):
		push_error("Legacy random generator is not explicitly quarantined.")
		passed = false

	for ui_path in ["res://scripts/MainMenu.gd", "res://scripts/LevelSelect.gd"]:
		var ui_source := _read_text(ui_path)
		if ui_source.contains("TOTAL_LEVELS"):
			push_error("%s reintroduced a hardcoded TOTAL_LEVELS constant." % ui_path)
			passed = false
		if not ui_source.contains("LevelCatalog.get_total_levels()"):
			push_error("%s is not using the shared LevelCatalog." % ui_path)
			passed = false

	var manager_source := _read_text("res://scripts/gameplay/level_manager.gd")
	if not manager_source.contains("LevelCatalog.get_total_levels()"):
		push_error("Gameplay level loader is not using the shared LevelCatalog.")
		passed = false
	if not manager_source.contains("LevelJsonLoader.load_file("):
		push_error("Gameplay level loader is not using the shared strict LevelJsonLoader.")
		passed = false

	print("Production safety: %s" % ("PASS" if passed else "FAIL"))
	quit(0 if passed else 1)

func _read_text(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	return "" if file == null else file.get_as_text()
