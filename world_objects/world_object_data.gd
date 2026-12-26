class_name WorldObjectData
extends Resource

@export var id: StringName
@export var name: StringName
@export var description: String
@export var texture: Texture2D
@export var type: DataTypes.ObjectType
@export var is_interactable: bool = false
@export var loot_pool: Array[LootData]

@export var initial_scale: Vector2

@export var item_id: StringName

@export var max_health: int = 1

@export var is_light_source: bool

# nature
@export var max_growth_stage: int
@export var growth_textures: Array[Texture]
@export var spawn_terrains: Array[FarmPos.CellTerrains] = []

# crops
@export var days_until_harvest: int
@export var regrow_days: int
@export var is_raised: bool


func can_spawn_on(terrain: FarmPos.CellTerrains) -> bool:
	return spawn_terrains.is_empty() or terrain in spawn_terrains
