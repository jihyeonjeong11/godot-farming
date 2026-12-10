extends Node2D
## AnimationDirector 테스트 씬
## - 키보드 모드: 플레이어를 직접 조작 (WASD / hit)
## - 퍼펫 모드: 오른쪽 패널로 디렉터를 직접 조작
##   방향 8개 버튼, 애니메이션 목록, 재시작, 속도, 마우스 바라보기

@onready var player: HomeSteader = $HomeSteader
@onready var director: AnimationDirector = $HomeSteader.animation_director

var info: Label
var anim_list: ItemList
var keyboard_toggle: CheckButton
var mouse_toggle: CheckButton
var restart_toggle: CheckBox
var speed_label: Label


func _ready() -> void:
	_build_ui()
	_add_direction_arrow()
	_set_keyboard_mode(false)
	director.animation_finished.connect(func(n): _log("finished: %s" % n))
	director.direction_changed.connect(func(d): _log("direction: %s" % d))


func _process(_delta: float) -> void:
	if mouse_toggle.button_pressed and not keyboard_toggle.button_pressed:
		director.look_in_direction_of(get_global_mouse_position())

	var ap: AnimationPlayer = director.animation_player
	info.text = "\n".join([
		"current (base): %s" % director.current_animation,
		"playing (raw):  %s" % ap.current_animation,
		"direction:      (%.2f, %.2f)" % [director.direction.x, director.direction.y],
		"rotation:       %d°" % roundi(rad_to_deg(director.rotation)),
		"position:       %.2f / %.2f" % [director.current_animation_position, director.current_animation_length],
		"looping:        %s" % director.is_looping,
		"swinging:       %s" % player.swinging,
	])


# ── 모드 ──────────────────────────────────────────────

func _set_keyboard_mode(on: bool) -> void:
	player.set_physics_process(on)
	player.set_process_unhandled_input(on)
	player.swinging = false
	if not on:
		player.velocity = Vector2.ZERO
	_log("keyboard mode: %s" % on)


# ── 디렉터 조작 ────────────────────────────────────────

func _set_direction(d: Vector2) -> void:
	director.direction = d


func _play_selected(index: int) -> void:
	var anim_name: String = anim_list.get_item_text(index)
	director.play(anim_name, restart_toggle.button_pressed)
	_log("play: %s" % anim_name)


# ── UI 생성 ───────────────────────────────────────────

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -280
	layer.add_child(panel)

	var box := VBoxContainer.new()
	panel.add_child(box)

	keyboard_toggle = CheckButton.new()
	keyboard_toggle.text = "키보드 조작 (WASD)"
	keyboard_toggle.toggled.connect(_set_keyboard_mode)
	box.add_child(keyboard_toggle)

	mouse_toggle = CheckButton.new()
	mouse_toggle.text = "마우스 바라보기"
	box.add_child(mouse_toggle)

	# 방향 패드 (3x3)
	box.add_child(_title("방향"))
	var grid := GridContainer.new()
	grid.columns = 3
	box.add_child(grid)
	var pad := [
		["↖", Vector2(-1, -1)], ["↑", Vector2.UP], ["↗", Vector2(1, -1)],
		["←", Vector2.LEFT], ["·", Vector2.ZERO], ["→", Vector2.RIGHT],
		["↙", Vector2(-1, 1)], ["↓", Vector2.DOWN], ["↘", Vector2(1, 1)],
	]
	for entry in pad:
		var b := Button.new()
		b.text = entry[0]
		b.custom_minimum_size = Vector2(48, 32)
		var d: Vector2 = entry[1]
		if d == Vector2.ZERO:
			b.disabled = true
		else:
			b.pressed.connect(_set_direction.bind(d))
		grid.add_child(b)

	# 애니메이션 목록 (디렉터가 묶은 base 이름)
	box.add_child(_title("애니메이션 (base 이름)"))
	restart_toggle = CheckBox.new()
	restart_toggle.text = "같은 애니메이션이면 재시작"
	restart_toggle.button_pressed = true
	box.add_child(restart_toggle)

	anim_list = ItemList.new()
	anim_list.custom_minimum_size = Vector2(0, 220)
	var names: Array = director.animations.keys()
	names.sort()
	for n in names:
		var dirs: Dictionary = director.animations[n]
		anim_list.add_item(n)
		anim_list.set_item_tooltip(anim_list.item_count - 1, "%d 방향" % dirs.size())
	anim_list.item_clicked.connect(func(i, _p, _b): _play_selected(i))
	box.add_child(anim_list)

	# 속도
	speed_label = _title("속도 x1.0")
	box.add_child(speed_label)
	var slider := HSlider.new()
	slider.min_value = 0.1
	slider.max_value = 3.0
	slider.step = 0.1
	slider.value = 1.0
	slider.value_changed.connect(func(v):
		director.speed_scale = v
		speed_label.text = "속도 x%.1f" % v
	)
	box.add_child(slider)

	var default_btn := Button.new()
	default_btn.text = "play_default()"
	default_btn.pressed.connect(director.play_default)
	box.add_child(default_btn)

	box.add_child(_title("상태"))
	info = Label.new()
	info.add_theme_font_size_override("font_size", 12)
	box.add_child(info)


func _title(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color(1, 0.8, 0.4))
	return l


## 디렉터 회전 확인용 화살표 (AttackBox 가 붙을 자리)
func _add_direction_arrow() -> void:
	var arrow := Line2D.new()
	arrow.width = 1.5
	arrow.default_color = Color(1, 0.3, 0.2, 0.8)
	arrow.points = PackedVector2Array([Vector2.ZERO, Vector2(20, 0), Vector2(16, -3), Vector2(20, 0), Vector2(16, 3)])
	arrow.position = Vector2(0, -8)
	director.add_child(arrow)


func _log(msg: String) -> void:
	print("[director_test] ", msg)
