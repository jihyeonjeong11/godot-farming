## TODO: Savemanager 추가한다음에 abstract_class 추가 상속할
extends AbstractGameState

signal lighting_changed()
signal add_status_effect()
signal remove_status_effect()
const PLAYER_STAT_BASE = preload("res://scenes/characters/player/player_stat.tres")


enum BaseLighting{
	None, 
	Day, 
	Dusk, 
	Overcast, 
	Night, 
	House, 
	Cave, 
	Darkness
}

var current_level : DataTypes.Levels = 0

var base_lighting: BaseLighting = BaseLighting.Day:
	set(value):
		if base_lighting != value:
			base_lighting = value
			lighting_changed.emit()
	get:
		return base_lighting

var current_scene: DataTypes.Levels = DataTypes.Levels.MainMenu
## TODO: 인벤토리와 버프는 딕셔너리 형태로 변환해야 세이브 가능하
var inventory: Array[ItemStack] = []
var equipments: Array[ItemStack] = []

var selected_slot: int = 0
## TODO: 아직 계절이 없음
var current_weather: DataTypes.WeatherType = DataTypes.WeatherType.Sunny
var current_time : Dictionary = {
	"day": 0,
	"hour": 6,
	"minute": 0
}

var player_name: String = ""

var player_stat: BaseCharacterStats

var buffs: Array[StatBuff] = []
var status_effects: Array = []
var player_vanity: Array[int] = [-1, -1, -1, -1]
var level_data: Dictionary = {}

var did_skip_tutorial: bool = false
var did_kill_first_zombie: bool = false

const FARM_LEVEL_ID := "farm"

var world_seed: int = 0

# {level_farm: [], level_forest: []...}
var snapshots: Dictionary = {}

## tillable, untillable한 지형만
var interactable_snapshots: Dictionary = {}
## 갈린 흙, 물준 갈린 흙만 해당, 비료 mulching
var farmland_snapshots: Dictionary = {}
# 그 외에도 있을 수 있음
var spawner_shopshots: Dictionary = {}
# worldobject 좌표
var object_snapshots: Dictionary = {}

var tutorial_flags: Dictionary = {
	"startup": false,
	"sighted_corpse": false,
	"obtained_sword": false,
	"sighted_horde": false,
	"sighted_anomaly": false,
	"passed_anomaly": false,
	"sighted_house": false,
	"obtained_medicine": false,
	"ambushed": false,
	"arrived_farm_entrance": false
}

func _ready() -> void:
	_ensure_player_stat()
	_ensure_equipment_slots()
	
func get_selected_slot() -> ItemStack:
	return inventory[selected_slot]
	
func has_tutorial_flag(key: String) -> bool:
	return tutorial_flags.get(key, false)


func set_tutorial_flag(key: String) -> void:
	if not tutorial_flags.has(key):
		push_warning("모르는 튜토리얼 플래그: %s" % key)
	tutorial_flags[key] = true


func _after_deserialized() -> void:
	inventory.resize(InventoryManager.BASE_INVENTORY_LIMIT)
	_ensure_equipment_slots()
	StatActions.apply_equipment()

func _ensure_equipment_slots() -> void:
	equipments.resize(3)


func _ensure_player_stat() -> void:
	if player_stat != null:
		return
	player_stat = PLAYER_STAT_BASE.duplicate()
	player_stat.setup_stats()


func _serialize_property(property: String, value: Variant) -> Variant:
	match property:
		"player_stat":
			return value.to_dict() if value else null
		"inventory", "armor", "boots", "equipments":
			return value.map(func(stack: ItemStack) -> Variant: return stack.to_dict() if stack else null)
	return value


func _deserialize_property(property: String, value: Variant) -> Variant:
	_ensure_player_stat()
	match property:
		"player_stat":
			if value is Dictionary:
				player_stat.from_dict(value)
			else:
				player_stat.setup_stats()
			return player_stat
		"inventory", "armor", "boots", "equipments":
			var stacks: Array[ItemStack] = []
			for data in value:
				stacks.append(ItemStack.from_dict(data))
			return stacks
		"player_vanity":
			var vanity: Array[int] = []
			vanity.assign(value)
			return vanity
		"current_time":
			var time: Dictionary = {}
			for key in value:
				time[key] = int(value[key])
			return time
		"snapshots", "object_snapshots":
			var levels: Dictionary = {}
			for level_id: String in value:
				levels[level_id] = _deserialize_cells(value[level_id])
			return levels
		"interactable_snapshots", "spawner_shopshots":
			var levels: Dictionary = {}
			for level_id: String in value:
				var cells := _deserialize_cells(value[level_id])
				for cell: Vector2i in cells:
					cells[cell] = int(cells[cell])
				levels[level_id] = cells
			return levels
	return value


func _deserialize_cells(value: Dictionary) -> Dictionary:
	var snapshot: Dictionary = {}
	for key: String in value:
		var parts := key.trim_prefix("(").trim_suffix(")").split(",")
		snapshot[Vector2i(parts[0].to_int(), parts[1].strip_edges().to_int())] = value[key]
	return snapshot
