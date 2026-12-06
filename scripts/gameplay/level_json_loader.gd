class_name LevelJsonLoader
extends RefCounted

const VALID_DIFFICULTIES: Array[String] = ["Easy", "Normal", "Hard"]

static func load_file(
	json_path: String,
	level_number: int,
	fallback_difficulty: String = "Normal"
) -> Dictionary:
	var errors := PackedStringArray()
	var file := FileAccess.open(json_path, FileAccess.READ)
	if file == null:
		errors.append("Could not open level definition: %s" % json_path)
		return {"level": null, "errors": errors}

	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		errors.append("Invalid level JSON: %s" % json_path)
		return {"level": null, "errors": errors}

	return decode_data(parsed, level_number, fallback_difficulty)

static func decode_data(
	data: Dictionary,
	level_number: int,
	fallback_difficulty: String = "Normal"
) -> Dictionary:
	var errors := PackedStringArray()

	if level_number <= 0:
		errors.append("Level number must be positive.")
		return {"level": null, "errors": errors}

	if data.has("level_id"):
		if not _is_integer_number(data["level_id"]):
			errors.append("level_id must be an integer.")
		elif int(data["level_id"]) != level_number:
			errors.append(
				"Level id mismatch: declared %d, expected %d." % [
					int(data["level_id"]),
					level_number
				]
			)

	for required_key in ["width", "height", "pieces"]:
		if not data.has(required_key):
			errors.append("Level JSON is missing required field '%s'." % required_key)

	if not errors.is_empty():
		return {"level": null, "errors": errors}

	if not _is_integer_number(data["width"]) or not _is_integer_number(data["height"]):
		errors.append("Board width and height must be integers.")
	if not data["pieces"] is Array:
		errors.append("Level pieces must be an array.")

	var difficulty := str(data.get("difficulty", fallback_difficulty))
	if difficulty not in VALID_DIFFICULTIES:
		errors.append("Difficulty must be Easy, Normal, or Hard.")

	var starting_lives := 3
	if data.has("lives"):
		if not _is_integer_number(data["lives"]):
			errors.append("Starting lives must be an integer.")
		else:
			starting_lives = int(data["lives"])

	if not errors.is_empty():
		return {"level": null, "errors": errors}

	var level := PuzzleLevelData.new()
	level.level_id = level_number
	level.board_size = Vector2i(int(data["width"]), int(data["height"]))
	level.difficulty = difficulty
	level.starting_lives = starting_lives

	var raw_pieces: Array = data["pieces"]
	for piece_index in range(raw_pieces.size()):
		var piece_id := piece_index + 1
		var raw_piece = raw_pieces[piece_index]
		if not raw_piece is Dictionary:
			errors.append("Piece %d must be a dictionary." % piece_id)
			continue

		var piece_data: Dictionary = raw_piece
		if not piece_data.has("cells") or not piece_data["cells"] is Array:
			errors.append("Piece %d is missing a cells array." % piece_id)
			continue
		if not piece_data.has("direction") or not piece_data["direction"] is Array:
			errors.append("Piece %d is missing a direction array." % piece_id)
			continue

		var endpoint_name := str(piece_data.get("head_endpoint", "end")).to_lower()
		if endpoint_name != "end" and endpoint_name != "start":
			errors.append(
				"Piece %d has invalid head_endpoint '%s'." % [piece_id, endpoint_name]
			)
			continue
		var head_endpoint := (
			PathVisualGeometry.HeadEndpoint.END
			if endpoint_name == "end"
			else PathVisualGeometry.HeadEndpoint.START
		)

		var raw_cells: Array = piece_data["cells"]
		var cells: Array[Vector2i] = []
		var cells_valid := true
		for cell_index in range(raw_cells.size()):
			var raw_cell = raw_cells[cell_index]
			if (
				not raw_cell is Array
				or raw_cell.size() != 2
				or not _is_integer_number(raw_cell[0])
				or not _is_integer_number(raw_cell[1])
			):
				errors.append(
					"Piece %d cell %d must contain exactly two integer coordinates." % [
						piece_id,
						cell_index
					]
				)
				cells_valid = false
				continue
			cells.append(Vector2i(int(raw_cell[0]), int(raw_cell[1])))

		var direction_data: Array = piece_data["direction"]
		if (
			direction_data.size() != 2
			or not _is_integer_number(direction_data[0])
			or not _is_integer_number(direction_data[1])
		):
			errors.append("Piece %d direction must contain exactly two integers." % piece_id)
			continue
		if not cells_valid:
			continue

		var stored_direction := Vector2i(
			int(direction_data[0]),
			int(direction_data[1])
		)
		var derived_direction := PathVisualGeometry.direction_from_cells(
			cells,
			head_endpoint
		)
		if stored_direction != derived_direction:
			errors.append(
				"Piece %d direction %s does not match ordered %s head direction %s." % [
					piece_id,
					stored_direction,
					endpoint_name,
					derived_direction
				]
			)
			continue

		var piece := PuzzlePieceData.create(
			piece_id,
			cells,
			stored_direction,
			head_endpoint == PathVisualGeometry.HeadEndpoint.END
		)
		level.pieces.append(piece)

	if not errors.is_empty():
		return {"level": null, "errors": errors}

	var validation_errors := LevelDataValidator.validate(level)
	for error in validation_errors:
		errors.append(error)

	return {
		"level": level if errors.is_empty() else null,
		"errors": errors
	}

static func _is_integer_number(value: Variant) -> bool:
	var value_type := typeof(value)
	if value_type == TYPE_INT:
		return true
	if value_type != TYPE_FLOAT:
		return false
	var numeric_value := float(value)
	return is_finite(numeric_value) and is_equal_approx(numeric_value, round(numeric_value))
