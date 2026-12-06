class_name GameHUD
extends CanvasLayer
## HUD saat berburu: bar HP/stamina, HP monster, quest, prompt interaksi,
## banner, menu jeda, dan kontrol sentuh.

signal return_to_village

var player: Player = null
var monster: MonsterBase = null

var _root: Control
var _hp_bar: ProgressBar
var _stamina_bar: ProgressBar
var _monster_panel: VBoxContainer
var _monster_name: Label
var _monster_bar: ProgressBar
var _quest_label: Label
var _potion_label: Label
var _gear_label: Label
var _minimap: Minimap
var _trap_count := 1
var _bomb_count := 1
var _prompt: Label
var _banner: Label
var _achieve_label: Label
var _pause_menu: Control
var _touch: TouchControls


func _ready() -> void:
	_build_ui()
	_touch = $TouchControls
	_touch.move_changed.connect(func(d: Vector2) -> void:
		if player:
			player.set_touch_dir(d)
	)
	_touch.attack_pressed.connect(func() -> void:
		if player:
			player.touch_attack()
	)
	_touch.dodge_pressed.connect(func() -> void:
		if player:
			player.touch_dodge()
	)
	_touch.item_pressed.connect(func() -> void:
		if player:
			player.touch_item()
	)
	_touch.interact_pressed.connect(func() -> void:
		if player:
			player.touch_interact()
	)
	_touch.trap_pressed.connect(func() -> void:
		if player:
			player.touch_trap()
	)
	_touch.bomb_pressed.connect(func() -> void:
		if player:
			player.touch_bomb()
	)
	GameState.achievement_unlocked.connect(func(_id: String, ach_name: String) -> void:
		_show_achieve("PENCAPAIAN: " + ach_name)
	)


func setup(p: Player, m: MonsterBase, q: Dictionary, arena := Vector2(2400, 1632), camp_pos := Vector2.ZERO) -> void:
	player = p
	monster = m
	_quest_label.text = "QUEST   %s  •  %s" % [q.get("name", "?"), q.get("area", "")]
	if m:
		var weak_text := ""
		if str(m.weakness) != "":
			weak_text = "   (lemah: %s)" % GameState.ELEMENTS.get(m.weakness, m.weakness)
		_monster_name.text = m.display_name + weak_text
		_monster_bar.max_value = m.max_health
		_monster_bar.value = m.max_health
	_minimap.player = p
	_minimap.monster = m
	_minimap.arena_size = arena
	_minimap.camp = camp_pos
	player.health_changed.connect(_on_hp)
	player.stamina_changed.connect(_on_stamina)
	player.potions_changed.connect(_on_potions)
	player.traps_changed.connect(_on_traps)
	player.bombs_changed.connect(_on_bombs)
	player.prompt_changed.connect(_on_prompt)
	_on_hp(player.hp, player.max_hp)
	_on_stamina(player.stamina, Player.STAMINA_MAX)
	_on_potions(player.potions)
	_on_traps(player.traps)
	_on_bombs(player.bombs)


# ---------------------------------------------------------------- UI

func _build_ui() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_hp_bar = _make_bar(_root, Vector2(28, 26), Vector2(320, 26), Color("e43b44"))
	_stamina_bar = _make_bar(_root, Vector2(28, 60), Vector2(270, 16), Color("f6d04d"))
	_quest_label = _make_label(_root, "", 20, Vector2(28, 88), Vector2(700, 30), Color("d8e8c8"))
	_potion_label = _make_label(_root, "", 18, Vector2(28, 118), Vector2(300, 26), Color("f2c48d"))
	_gear_label = _make_label(_root, "", 18, Vector2(28, 146), Vector2(400, 26), Color("c9b8a0"))

	_minimap = Minimap.new()
	_minimap.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_minimap.offset_left = -248
	_minimap.offset_top = 88
	_minimap.offset_right = -24
	_minimap.offset_bottom = 238
	_root.add_child(_minimap)

	_monster_panel = VBoxContainer.new()
	_monster_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_monster_panel.offset_left = -240
	_monster_panel.offset_right = 240
	_monster_panel.offset_top = 16
	_monster_panel.offset_bottom = 78
	_monster_panel.add_theme_constant_override("separation", 4)
	_root.add_child(_monster_panel)
	_monster_name = _make_label(_monster_panel, "", 22, Vector2.ZERO, Vector2(480, 28), Color.WHITE, true)
	_monster_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_monster_bar = _make_bar(_monster_panel, Vector2.ZERO, Vector2(480, 18), Color("c0392b"))

	_prompt = _make_label(_root, "", 24, Vector2.ZERO, Vector2.ZERO, Color("f6d04d"), true)
	_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_left = -300
	_prompt.offset_right = 300
	_prompt.offset_top = -230
	_prompt.offset_bottom = -190
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_achieve_label = _make_label(_root, "", 20, Vector2.ZERO, Vector2.ZERO, Color("f6d04d"), true)
	_achieve_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_achieve_label.offset_left = -420
	_achieve_label.offset_right = 420
	_achieve_label.offset_top = 96
	_achieve_label.offset_bottom = 126
	_achieve_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_achieve_label.modulate.a = 0.0

	_banner = _make_label(_root, "", 64, Vector2.ZERO, Vector2.ZERO, Color("f6d04d"), true)
	_banner.set_anchors_preset(Control.PRESET_CENTER)
	_banner.offset_left = -480
	_banner.offset_right = 480
	_banner.offset_top = -100
	_banner.offset_bottom = 40
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner.visible = false

	var pause_btn := Button.new()
	pause_btn.text = "II"
	pause_btn.add_theme_font_size_override("font_size", 22)
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_btn.offset_left = -78
	pause_btn.offset_top = 20
	pause_btn.offset_right = -24
	pause_btn.offset_bottom = 74
	pause_btn.pressed.connect(_toggle_pause)
	_root.add_child(pause_btn)

	_build_pause_menu()


func _build_pause_menu() -> void:
	_pause_menu = Control.new()
	_pause_menu.name = "PauseMenu"
	_pause_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_menu.visible = false
	_root.add_child(_pause_menu)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_menu.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_menu.add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.panel_style(28))
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.custom_minimum_size = Vector2(340, 0)
	panel.add_child(box)

	var title := Label.new()
	title.text = "JEDA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("f6d04d"))
	title.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	title.add_theme_constant_override("outline_size", 6)
	box.add_child(title)

	var resume := _make_menu_button(box, "Lanjutkan")
	resume.pressed.connect(_toggle_pause)

	var leave := _make_menu_button(box, "Kembali ke Desa")
	leave.pressed.connect(func() -> void:
		get_tree().paused = false
		return_to_village.emit()
	)


func _make_menu_button(parent: Node, text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300, 56)
	b.add_theme_font_size_override("font_size", 22)
	b.focus_mode = Control.FOCUS_NONE
	parent.add_child(b)
	return b


func _make_bar(parent: Node, pos: Vector2, sz: Vector2, fill: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.position = pos
	bar.size = sz
	bar.custom_minimum_size = sz
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.07, 0.09, 0.85)
	bg.set_corner_radius_all(5)
	bg.border_color = Color("1a1c2c")
	bg.set_border_width_all(3)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	parent.add_child(bar)
	return bar


func _make_label(parent: Node, text: String, font_size: int, pos: Vector2, sz: Vector2, color: Color, outline := false) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = sz
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if outline:
		l.add_theme_color_override("font_outline_color", Color("1a1c2c"))
		l.add_theme_constant_override("outline_size", 6)
	parent.add_child(l)
	return l


# ---------------------------------------------------------------- update

func _process(delta: float) -> void:
	if monster and is_instance_valid(monster):
		_monster_bar.value = move_toward(_monster_bar.value, monster.hp, 150.0 * delta)
		if monster.hp <= 0:
			_monster_panel.modulate.a = move_toward(_monster_panel.modulate.a, 0.0, delta)


func _on_hp(hp: int, max_hp: int) -> void:
	_hp_bar.max_value = max_hp
	_hp_bar.value = hp


func _on_stamina(st: float, max_st: float) -> void:
	_stamina_bar.max_value = max_st
	_stamina_bar.value = st


func _on_potions(count: int) -> void:
	_potion_label.text = "Ramuan x%d" % count


func _on_traps(count: int) -> void:
	_trap_count = count
	_update_gear()


func _on_bombs(count: int) -> void:
	_bomb_count = count
	_update_gear()


func _update_gear() -> void:
	_gear_label.text = "Jebakan x%d    Bom x%d" % [_trap_count, _bomb_count]


func _show_achieve(text: String) -> void:
	_achieve_label.text = text
	_achieve_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(_achieve_label, "modulate:a", 0.0, 0.5)


func _on_prompt(text: String) -> void:
	_prompt.text = ("E   %s" % text) if text != "" else ""


func show_banner(text: String, hold := 0.0) -> void:
	_banner.text = text
	_banner.visible = true
	_banner.modulate.a = 1.0
	_banner.pivot_offset = _banner.size * 0.5
	_banner.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(_banner, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hold > 0.0:
		var tw2 := create_tween()
		tw2.tween_interval(hold)
		tw2.tween_property(_banner, "modulate:a", 0.0, 0.5)


# ---------------------------------------------------------------- jeda

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	if _pause_menu.visible:
		_pause_menu.visible = false
		_touch.visible = true
		get_tree().paused = false
	else:
		_pause_menu.visible = true
		_touch.reset()
		_touch.visible = false
		get_tree().paused = true
