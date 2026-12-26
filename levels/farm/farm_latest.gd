extends BaseLevel


func _enter() -> void:
	GameState.current_scene = DataTypes.Levels.Farm
	super()
