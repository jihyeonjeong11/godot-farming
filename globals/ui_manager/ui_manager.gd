extends CanvasLayer

@export var ingame_menu_scene: PackedScene
@export var settings_scene: PackedScene
@export var container_scene: PackedScene
@export var shop_scene: PackedScene
@export var crafting_scene: PackedScene

var ingame_menu: CanvasLayer
var container_ui: ContainerInventoryUI
var shop_menu: ShopMenu
var crafting_menu: CraftingMenu

func _ready() -> void:
	SignalBus.container_opened.connect(show_container)
	SignalBus.crafting_opened.connect(show_crafting)
	SignalBus.barter_opened.connect(show_shop)
	SignalBus.dialogue_requested.connect(_on_dialogue_requested)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func _on_dialogue_requested(resource: DialogueResource, key: String, from_node: Node) -> void:
	var extra_states: Array = []
	if is_instance_valid(from_node):
		extra_states.append(from_node)
	SessionState.cinematic_stack_size += 1
	DialogueManager.show_dialogue_balloon(resource, key, extra_states)
	
func _on_dialogue_ended(_resource: DialogueResource) -> void:
	SessionState.cinematic_stack_size = maxi(SessionState.cinematic_stack_size - 1, 0)


func _input(event: InputEvent) -> void :
	if not TransitionManager.is_transitioning and event.is_action("pause") and event.is_pressed():
		get_viewport().set_input_as_handled()
		show_ingame_menu()

func show_ingame_menu() -> void :
	if is_instance_valid(ingame_menu):
		return

	ingame_menu = ingame_menu_scene.instantiate()
	ingame_menu.settings_requested.connect(show_settings)
	add_child(ingame_menu)

func show_container(slots: Array) -> void:
	if is_instance_valid(container_ui):
		return
	container_ui = container_scene.instantiate()
	add_child(container_ui)
	container_ui.setup(slots)

func show_crafting(recipe_type: DataTypes.RecipeType) -> void:
	if is_instance_valid(crafting_menu):
		return
	crafting_menu = crafting_scene.instantiate()
	add_child(crafting_menu)
	crafting_menu.setup(recipe_type)

func show_shop() -> void:
	if is_instance_valid(shop_menu):
		return
	var stacks: Array = []
	for id in ItemDB.all_ids():
		stacks.append(ItemStack.new(ItemDB.get_item(id), 1))
	shop_menu = shop_scene.instantiate()
	add_child(shop_menu)
	shop_menu.setup(stacks)

func show_settings() -> void:
	var settings_menu: SettingsMenu = settings_scene.instantiate()
	settings_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	settings_menu.closed.connect(on_settings_closed)
	add_child(settings_menu)

func on_settings_closed() -> void:
	SignalBus.pause_game(false)
