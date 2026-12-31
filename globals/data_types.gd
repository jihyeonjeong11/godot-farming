class_name DataTypes

enum Vanity {
	Hair,
	Shirt,
	Pant,
	Shoes
}

enum QuestGoal {
	Gather,
	Harvest,
	Slay,
}

enum GameState {
	MainMenu,
	Game
}

enum UI_Layer { PAUSE_MENU, INGAME_MENU, CONTAINER, SHOP, DIALOG }


enum Levels {
	MainMenu,
	CharacterCustomization,
	# 메인메뉴에서는 따로 씬이 아닌가? 아니면 지울것
	Setting,
	Farm,
	RuinCity,
	Tutorial
}

enum Tools {
	None,        # 0
	AxeWood,     # 1
	MineRock,    # 2 
	TillGround,  # 3
	WaterCrops,  # 4
	PlantPotato, # 5
	Melee,       # 6
	Ranged,      # 7
	PlantWheat,  # 8
	PlantCorn,   # 9
	Hazard,      # 10
	Seed,
}

enum WearSlot {
	None,
	Helmet,
	Armor, 
	Boots,
}
enum ItemType {
	Misc,       # 0  아직 분류 안 된 것
	Junk,       # 1  주워서 팔거나 분해하는 잡동사니
	Consumable, # 2  먹거나 써서 없어지는 것
	Seeds,      # 3
	WildSeeds,  # 4
	Tool,       # 5  tool_type 을 가진 도구
	Material,   # 6  제작 재료 (옛 "material" + "resource")
	Placeable,  # 7  땅에 놓는 것 (모닥불·가구 등)
	Wearable,   # 8  입는 것
	Melee,      # 9  근접 무기
	Ranged
}

const HAND_HELD_TYPES: Array[ItemType] = [
	ItemType.Tool,
	ItemType.Melee,
	ItemType.Ranged,
]

enum ObjectType {
	Nature,
	Furniture,
	Crops,
	Spanwer,
	Foragable,
}

enum RecipeType {
	General,
	Cooking,
}

enum WeatherType {
	Sunny,
	Raining,
}

enum InfluenceType {
	Radiation,
}

enum InteractableActions {
	None,
	Sleep,
	Craft,
	Shake,
	Harvest,
	Toggle,
	Open,
	Enter,
	Barter,
	Process,
	Loot
	
}

static func quest_goal_label(goal: QuestGoal) -> String:
	match goal:
		QuestGoal.Gather: return "채집"
		QuestGoal.Harvest: return "수확"
		QuestGoal.Slay: return "처치"
	return ""


static func item_type_label(type: ItemType) -> String:
	match type:
		ItemType.Junk: return "junk"
		ItemType.Consumable: return "consumable"
		ItemType.Seeds: return "seeds"
		ItemType.WildSeeds: return "wild seeds"
		ItemType.Tool: return "tool"
		ItemType.Material: return "material"
		ItemType.Placeable: return "placeable"
		ItemType.Wearable: return "wearable"
		ItemType.Melee: return "melee"
	return ""


const SOIL_TERRAIN_SET: int = 0

enum SoilTerrains {
	TilledDirt = 3,
	WateredDirt = 5,
}

enum GrowthStates {
	Seed,
	Germination,
	Vegetative,
	Reproduction,
	Maturity,
	Harvesting
}
