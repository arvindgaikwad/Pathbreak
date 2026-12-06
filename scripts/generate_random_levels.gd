extends SceneTree

# Deprecated intentionally.
#
# This legacy generator used random placement and wrote directly into production
# data/level5.json ... data/level10.json without the shared validator, solver,
# pattern-quality gate, preview workflow, or overwrite protection.
#
# Production content must be authored/promoted through Level Studio. Keeping this
# script as an explicit failure is safer than silently deleting it while old notes
# or shell history may still reference the path.

func _init() -> void:
	push_error(
		"generate_random_levels.gd is disabled. Use Production Level Studio so levels " +
		"pass validation, solver analysis, preview, and guarded export."
	)
	quit(1)
