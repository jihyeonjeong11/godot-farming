class_name PlayerDetector extends Area2D


@export var ray_origin: Node2D
@export var scale_with_direction: bool = false
@export_flags_2d_physics var ray_collision_mask = 128

@onready var ray_cast: RayCast2D = $Container / RayCast
@onready var debug_polygon: Polygon2D = $DebugPolygon
@onready var debug_line: Line2D = $Container / DebugLine

var player: HomeSteader
var ray_is_ready: bool = false
var can_see_player: bool = false
var can_see_player_delay: float = 0.1
var has_ever_seen_player: bool = false
var last_known_player_position: Vector2


func _ready() -> void:
	ray_cast.collision_mask = ray_collision_mask
	for child in get_children():
		if child is CollisionPolygon2D:
			child.visible = false
			debug_polygon.position = child.position
			debug_polygon.polygon = child.polygon


func _physics_process(delta: float) -> void:
	debug_polygon.color = Color(Color.GREEN, 0.2)
	debug_line.modulate = Color.TRANSPARENT

	var max_distance: float = 150.0
	if scale_with_direction:
		max_distance = max_distance * (0.55 + abs(Vector2.from_angle(global_rotation).dot(Vector2.RIGHT)) * 0.45)

	if can_see_player_delay > 0.0:
		can_see_player_delay -= delta
		can_see_player = false
	elif is_instance_valid(player):
		ray_cast.visible = true
		ray_cast.global_position = ray_origin.global_position if is_instance_valid(ray_origin) else owner.global_position
		ray_cast.target_position = player.global_position - ray_cast.global_position
		ray_cast.force_raycast_update()

		var distance_squared: float = ray_cast.target_position.length_squared()

		debug_line.modulate = Color(Color.YELLOW, 0.4)
		debug_line.global_rotation = 0
		debug_line.global_position = ray_cast.global_position
		debug_line.points = [Vector2.ZERO, ray_cast.target_position.limit_length(max_distance)]

		can_see_player = not ray_cast.is_colliding() and distance_squared < pow(max_distance, 2)
		if can_see_player:
			has_ever_seen_player = true
			last_known_player_position = player.global_position
			debug_polygon.color = Color(Color.RED, 0.2)
			debug_line.modulate = Color(Color.RED, 0.4)
	else:
		can_see_player = false
		ray_cast.visible = false


func _on_body_entered(body: Node2D) -> void:
	if body is HomeSteader:
		player = body
		can_see_player_delay = 0.1


func _on_body_exited(body: Node2D) -> void:
	if body is HomeSteader:
		player = null
