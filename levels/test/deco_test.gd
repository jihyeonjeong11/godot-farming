extends BaseLevel

@onready var back: TileMapLayer = $Tilemap/Back
@onready var farmland: TileMapLayer = $Tilemap/Farmland
@onready var building: TileMapLayer = $Tilemap/Building
@onready var water: TileMapLayer = $Tilemap/Water


func _ready() -> void:
	super()
	
