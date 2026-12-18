extends WorldObject

func _ready() -> void:
	super()
	# on time passes, restock
	pass

func on_interact() -> void:
	# open merchant ui
	SignalBus.barter_opened.emit()
	return
