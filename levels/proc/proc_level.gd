# https://www.youtube.com/watch?v=G2_SGhmdYFo&t=351s
# zero sievert

# candidate1

# 통로형 - 동굴, 등 지금 코드로
# 야외 필드 - 노이즈 + 랜덤 워커(제로시버트)
# 프리팹 - 손으로 그리고 랜덤으로 배치함
# 도시 - 할까?

extends BaseLevel

const ROOM = preload("uid://44vl7fwvft2")

var tile_size = 32
var num_rooms = 50
var min_size = 4
var max_size = 10
var hspread = 400
var cull = 0.5

func _ready() -> void:
	make_rooms()
	
func make_rooms():
	for i in range(num_rooms):
		var pos = Vector2(randf_range(-hspread, hspread), 0)
		var r = ROOM.instantiate()
		var w = min_size + randi() % (max_size - min_size)
		var h = min_size + randi() % (max_size - min_size)
		r.make_room(pos, Vector2(w,h) * tile_size)
		add_child(r)
	await _rooms_settled()
	for room in get_children():
		if _is_room(room):
			if randf() < cull:
				room.queue_free()
			else:
				room.freeze = true

func _rooms_settled() -> void:
	await get_tree().physics_frame
	while get_children().any(func(r): return _is_room(r) and not r.sleeping):
		await get_tree().physics_frame

func _draw():
	for room in get_children():
		if _is_room(room):
			draw_rect(Rect2(room.position - room.size, room.size * 2), Color(32, 228, 0), false)

func _input(event):
	if event.is_action_pressed('ui_select'):
		for n in get_children():
			if _is_room(n):
				n.queue_free()
		make_rooms()
			
	
func _process(delta) -> void:
	queue_redraw()
		
		
func _is_room(r) -> bool:
	return r is RigidBody2D
