class_name MovementValidator
extends RefCounted

const HEAD_ENDPOINT_START := 0
const HEAD_ENDPOINT_END := 1

static func is_inside_board(cell: Vector2i, board_size: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < board_size.x and cell.y >= 0 and cell.y < board_size.y

static func can_escape_piece(
	piece_id: int,
	cells: Array[Vector2i],
	exit_direction: Vector2i,
	board_size: Vector2i,
	occupancy: Dictionary,
	head_endpoint: int = HEAD_ENDPOINT_END
) -> bool:
	if cells.size() < 2:
		return false
	if exit_direction not in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		return false
	if head_endpoint != HEAD_ENDPOINT_START and head_endpoint != HEAD_ENDPOINT_END:
		return false

	# Pathbreak's accepted escape model is snake-like: the body follows its already
	# occupied path and only the head creates new board occupancy. Therefore the
	# collision ray starts at the authored head endpoint, not at every body cell.
	var head_cell: Vector2i = cells[0] if head_endpoint == HEAD_ENDPOINT_START else cells[-1]
	var check_cell := head_cell + exit_direction
	while is_inside_board(check_cell, board_size):
		var occupying_piece_id = occupancy.get(check_cell, null)
		if occupying_piece_id != null and occupying_piece_id != piece_id:
			return false
		check_cell += exit_direction

	return true

static func can_escape(piece_data: PuzzlePieceData, board_size: Vector2i, occupancy: Dictionary) -> bool:
	if not piece_data:
		return false
	return can_escape_piece(
		piece_data.piece_id,
		piece_data.cells,
		piece_data.exit_direction,
		board_size,
		occupancy,
		piece_data.head_endpoint
	)
