extends RigidBody2D

var size: Vector2
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func make_room(_pos: Vector2, _size: Vector2) -> void:
	position = _pos
	size = _size
	var s = RectangleShape2D.new()
	s.custom_solver_bias = 0.4
	s.size = size * 2
	$CollisionShape2D.shape = s
