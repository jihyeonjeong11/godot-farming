extends Sprite2D

const STRIP_X := 768
const CELL := 32

@export var tool_index: int = 0:
	set(value):
		tool_index = value
		region_rect = Rect2(STRIP_X, tool_index * CELL, hframes * CELL, CELL)
