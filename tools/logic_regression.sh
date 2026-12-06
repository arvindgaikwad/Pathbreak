#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KNOWN_GODOT="/home/silver/Downloads/godot games /Godot_v4.7.1-stable_linux.x86_64"

find_godot() {
  if [[ -n "${GODOT:-}" && -x "${GODOT}" ]]; then
    printf '%s\n' "$GODOT"
    return
  fi
  if [[ -x "$KNOWN_GODOT" ]]; then
    printf '%s\n' "$KNOWN_GODOT"
    return
  fi
  if command -v godot >/dev/null 2>&1; then
    command -v godot
    return
  fi
  if command -v godot4 >/dev/null 2>&1; then
    command -v godot4
    return
  fi
  return 1
}

GODOT_BIN="$(find_godot || true)"
if [[ -z "$GODOT_BIN" ]]; then
  echo "ERROR: Godot executable not found. Set GODOT=/absolute/path/to/Godot."
  exit 1
fi

cd "$PROJECT_ROOT"
echo "Godot: $GODOT_BIN"
"$GODOT_BIN" --version

"$GODOT_BIN" --headless --path . --editor --quit
"$GODOT_BIN" --headless --path . --script tests/test_mobile_project_settings.gd
"$GODOT_BIN" --headless --path . --script tools/path_level_migration_preview.gd
"$GODOT_BIN" --headless --path . --script tests/test_path_visual_geometry.gd
"$GODOT_BIN" --headless --path . --script tests/test_movement_validator.gd
"$GODOT_BIN" --headless --path . --script tests/test_level_data_validator.gd
"$GODOT_BIN" --headless --path . --script tests/test_vertical_slice_levels.gd
"$GODOT_BIN" --headless --path . --script tests/test_satisfaction_feedback.gd
"$GODOT_BIN" --headless --path . --script tests/test_release_polish.gd
"$GODOT_BIN" --headless --path . --script tests/test_completion_finish.gd
"$GODOT_BIN" --headless --path . --script tests/test_level_studio_analysis.gd
"$GODOT_BIN" --headless --path . --script tests/test_level_studio_preview.gd
"$GODOT_BIN" --headless --path . --script tests/test_pattern_pack_levels.gd
"$GODOT_BIN" --headless --path . --script tests/test_level_catalog.gd
"$GODOT_BIN" --headless --path . --script tests/test_json_level_loader.gd
"$GODOT_BIN" --headless --path . --script tests/test_production_safety.gd
"$GODOT_BIN" --headless --path . --script tests/test_full_level_pack_logic.gd
"$GODOT_BIN" --headless --path . --script tests/test_pattern_difficulty_audit.gd

echo "Pathbreak logic regression: PASS"
