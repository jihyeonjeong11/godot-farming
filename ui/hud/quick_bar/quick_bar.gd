class_name Quickbar extends Control

@onready var slot_container: HBoxContainer = $CenterContainer/MarginContainer/HBoxContainer

func _ready() -> void:
	var group := ButtonGroup.new()
	for i in slot_container.get_child_count():
		var slot: BaseInventorySlot = slot_container.get_child(i)
		slot.toggle_mode = true
		slot.button_group = group
		slot.clicked.connect(on_slot_clicked.bind(i))
		slot.focus_mode = Control.FOCUS_NONE

	InventoryManager.updated_inventory.connect(refresh)
	InventoryManager.stack_selected.connect(show_selected)
	refresh()
	show_selected(GameState.selected_slot)
	
func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var key: Key = event.keycode
	var digit := -1
	if key >= KEY_0 and key <= KEY_9:
		digit = key - KEY_0
	elif key >= KEY_KP_0 and key <= KEY_KP_9:
		digit = key - KEY_KP_0
	if digit < 0:
		return
	var index := wrapi(digit - 1, 0, 10)
	if index >= slot_container.get_child_count():
		return
	InventoryActions.quickbar_select(index)
	get_viewport().set_input_as_handled()

func on_slot_clicked(button: MouseButton, _shift: bool, index: int) -> void:
	if button == MOUSE_BUTTON_LEFT:
		InventoryActions.quickbar_select(index)
	if button == MOUSE_BUTTON_RIGHT:
		InventoryActions.consume(index)

func show_selected(index: int) -> void:
	if index < 0 or index >= slot_container.get_child_count():
		return
	var slot: BaseInventorySlot = slot_container.get_child(index)
	slot.button_pressed = true


func refresh() -> void:
	for i in slot_container.get_child_count():
		var slot: BaseInventorySlot = slot_container.get_child(i)
		slot.set_stack(InventoryManager.get_item_stack_by_index(i))
