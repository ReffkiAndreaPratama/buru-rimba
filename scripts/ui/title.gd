extends Control
## Layar judul: logo beranimasi, kunang-kunang, dan menu lengkap.

var _t := 0.0
var _logo: Label
var _subtitle: Label
var _menu_panel: PanelContainer
var _player_spr: Sprite2D
var _boar_spr: Sprite2D
var _fireflies: Array = []
var _overlay: Control = null


func _ready() -> void:
	_build()
	_animate_in()
	Audio.play_music(1.0)


func _process(delta: float) -> void:
	_t += delta
	if _player_spr:
		_player_spr.position.y = 566.0 + sin(_t * 2.0) * 5.0
	if _boar_spr:
		_boar_spr.position.y = 590.0 + sin(_t * 2.0 + 1.2) * 5.0
	for f in _fireflies:
		var s: Sprite2D = f["node"]
		var base: Vector2 = f["base"]
		var ph: float = f["ph"]
		s.position = base + Vector2(sin(_t * float(f["sx"]) + ph) * 26.0, cos(_t * float(f["sy"]) + ph) * 18.0)
		s.modulate.a = 0.3 + 0.35 * (0.5 + 0.5 * sin(_t * 2.2 + ph))


# ------------------------------------------------------------ membangun layar

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color("101a12")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var tree_tex: Texture2D = load("res://assets/external/kenney_tiles/tree_4.png")
	for i in 7:
		var tr := Sprite2D.new()
		tr.texture = tree_tex
		tr.scale = Vector2(9, 9)
		tr.position = Vector2(30 + i * 200 + (i % 2) * 70, 700)
		tr.modulate = Color(0.32, 0.45, 0.32, 0.85)
		tr.z_index = -1
		add_child(tr)

	var spark_tex: Texture2D = load("res://assets/sprites/spark.png")
	for i in 12:
		var s := Sprite2D.new()
		s.texture = spark_tex
		s.scale = Vector2(1.5, 1.5)
		s.modulate = Color("f6d04d")
		var base := Vector2(randf_range(60, 1220), randf_range(70, 430))
		s.position = base
		add_child(s)
		_fireflies.append({
			"node": s, "base": base,
			"sx": randf_range(0.6, 1.4), "sy": randf_range(0.5, 1.2),
			"ph": randf() * TAU,
		})

	_player_spr = Sprite2D.new()
	_player_spr.texture = load("res://assets/sprites/player.png")
	_player_spr.hframes = 8
	_player_spr.scale = Vector2(6, 6)
	_player_spr.position = Vector2(250, 566)
	add_child(_player_spr)

	_boar_spr = Sprite2D.new()
	_boar_spr.texture = load("res://assets/sprites/boar.png")
	_boar_spr.hframes = 7
	_boar_spr.scale = Vector2(6, 6)
	_boar_spr.flip_h = true
	_boar_spr.position = Vector2(1030, 590)
	add_child(_boar_spr)

	_logo = _label("BURU", 112, Color("f6d04d"), 46, 14)
	_subtitle = _label("PEMBURU RIMBA", 28, Color("d8e8c8"), 190, 6)
	_subtitle.modulate.a = 0.0
	_label("Berburu  •  Craft  •  Kuat", 17, Color("7f9a7a"), 232, 0)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 100
	add_child(center)

	_menu_panel = PanelContainer.new()
	_menu_panel.add_theme_stylebox_override("panel", UiTheme.panel_style(22))
	_menu_panel.modulate.a = 0.0
	center.add_child(_menu_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	_menu_panel.add_child(box)

	_add_menu_button(box, "MULAI BERBURU", _start_game)
	_add_menu_button(box, "CARA MAIN", _open_help)
	_add_menu_button(box, "PENCAPAIAN", _open_achievements)
	_add_menu_button(box, "PENGATURAN", _open_settings)
	_add_menu_button(box, "KREDIT", _open_credits)
	if FileAccess.file_exists(GameState.SAVE_PATH):
		_add_menu_button(box, "HAPUS DATA", _confirm_delete)
	_add_menu_button(box, "KELUAR", func() -> void:
		get_tree().quit()
	)

	var ver := Label.new()
	ver.text = "v0.2  •  Godot 4.7"
	ver.position = Vector2(20, 688)
	ver.add_theme_font_size_override("font_size", 15)
	ver.add_theme_color_override("font_color", Color("5c6b58"))
	add_child(ver)


func _animate_in() -> void:
	await get_tree().process_frame
	_logo.pivot_offset = _logo.size * 0.5
	_logo.scale = Vector2(0.5, 0.5)
	_logo.modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_logo, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_logo, "modulate:a", 1.0, 0.3)
	var tw2 := create_tween()
	tw2.tween_interval(0.35)
	tw2.tween_property(_subtitle, "modulate:a", 1.0, 0.4)
	var tw3 := create_tween()
	tw3.tween_interval(0.55)
	tw3.tween_property(_menu_panel, "modulate:a", 1.0, 0.4)
	Audio.play("menu_open", 0.7)


func _label(text: String, font_size: int, color: Color, y: float, outline: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if outline > 0:
		l.add_theme_color_override("font_outline_color", Color("1a1c2c"))
		l.add_theme_constant_override("outline_size", outline)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_CENTER_TOP)
	l.offset_left = -600
	l.offset_right = 600
	l.offset_top = y
	l.offset_bottom = y + font_size + 20
	add_child(l)
	return l


func _add_menu_button(parent: Node, text: String, handler: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(380, 46)
	b.add_theme_font_size_override("font_size", 20)
	UiTheme.style_button(b)
	b.pressed.connect(func() -> void:
		Audio.play("ui")
		handler.call()
	)
	parent.add_child(b)
	return b


# ------------------------------------------------------------ aksi menu

func _start_game() -> void:
	if GameState.intro_played:
		get_tree().change_scene_to_file("res://scenes/village.tscn")
	else:
		GameState.intro_played = true
		get_tree().change_scene_to_file("res://scenes/intro.tscn")


func _confirm_delete() -> void:
	var d := ConfirmationDialog.new()
	d.title = "Hapus Data"
	d.dialog_text = "Semua progres (material, senjata, quest) akan dihapus. Yakin?"
	add_child(d)
	d.confirmed.connect(func() -> void:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.SAVE_PATH))
		get_tree().reload_current_scene()
	)
	d.popup_centered()


# ------------------------------------------------------------ panel overlay

func _open_panel(title: String, build_content: Callable) -> void:
	_close_panel()
	Audio.play("menu_open")
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.panel_style(30))
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(560, 0)
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 32)
	t.add_theme_color_override("font_color", Color("f6d04d"))
	t.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	t.add_theme_constant_override("outline_size", 5)
	vb.add_child(t)
	build_content.call(vb)
	var close := Button.new()
	close.text = "TUTUP"
	close.custom_minimum_size = Vector2(0, 46)
	close.add_theme_font_size_override("font_size", 18)
	UiTheme.style_button(close)
	close.pressed.connect(_close_panel)
	vb.add_child(close)
	_overlay = root


func _close_panel() -> void:
	if _overlay:
		Audio.play("menu_close")
		_overlay.queue_free()
		_overlay = null


func _help_row(vb: Node, left: String, right: String) -> void:
	var row := HBoxContainer.new()
	var a := Label.new()
	a.text = left
	a.custom_minimum_size = Vector2(130, 0)
	a.add_theme_font_size_override("font_size", 18)
	a.add_theme_color_override("font_color", Color("f6d04d"))
	row.add_child(a)
	var b := Label.new()
	b.text = right
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", Color("e8f0dc"))
	row.add_child(b)
	vb.add_child(row)


func _open_help() -> void:
	_open_panel("CARA MAIN", func(vb) -> void:
		_help_row(vb, "Gerak", "WASD / panah / joystick kiri")
		_help_row(vb, "Serang", "J / tombol pedang")
		_help_row(vb, "Hindar", "K / Spasi / tombol hindar")
		_help_row(vb, "Interaksi", "E / F / tombol tangan")
		_help_row(vb, "Ramuan", "Q / tombol ramuan")
		_help_row(vb, "Jeda", "Esc / tombol II")
		var tip := Label.new()
		tip.text = "Tips: hindar memberi i-frame. Monster memerah sebelum menyerang. Panen bahan di arena, lalu kembali ke desa lewat menu jeda."
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip.add_theme_font_size_override("font_size", 15)
		tip.add_theme_color_override("font_color", Color("9ab08f"))
		vb.add_child(tip)
	)


func _open_achievements() -> void:
	_open_panel("PENCAPAIAN  (%d/%d)" % [GameState.achievement_count(), GameState.ACHIEVEMENTS.size()], func(vb) -> void:
		for id in GameState.ACHIEVEMENTS:
			var a: Dictionary = GameState.ACHIEVEMENTS[id]
			var done: bool = GameState.achievements.has(id)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			var mark := Label.new()
			mark.text = "[X]" if done else "[  ]"
			mark.add_theme_font_size_override("font_size", 17)
			mark.add_theme_color_override("font_color", Color("9df07a") if done else Color("6b7f90"))
			row.add_child(mark)
			var l := Label.new()
			l.text = "%s - %s" % [a["name"], a["desc"]]
			l.add_theme_font_size_override("font_size", 17)
			l.add_theme_color_override("font_color", Color("e8f0dc") if done else Color("6b7f90"))
			row.add_child(l)
			vb.add_child(row)
	)


func _open_settings() -> void:
	_open_panel("PENGATURAN", func(vb) -> void:
		var vol := Label.new()
		vol.text = "Volume SFX"
		vol.add_theme_font_size_override("font_size", 18)
		vb.add_child(vol)
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 100.0
		slider.value = GameState.sfx_volume * 100.0
		slider.custom_minimum_size = Vector2(0, 32)
		slider.value_changed.connect(func(v: float) -> void:
			GameState.sfx_volume = v / 100.0
			AudioServer.set_bus_volume_db(0, linear_to_db(maxf(GameState.sfx_volume, 0.0001)))
		)
		slider.drag_ended.connect(func(_changed: bool) -> void:
			Audio.play("ui")
			GameState.save_game()
		)
		vb.add_child(slider)
		var fs := CheckButton.new()
		fs.text = "Layar Penuh"
		fs.add_theme_font_size_override("font_size", 18)
		fs.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		fs.toggled.connect(func(on: bool) -> void:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
		)
		vb.add_child(fs)
	)


func _open_credits() -> void:
	_open_panel("KREDIT", func(vb) -> void:
		for line in [
			"BURU: Pemburu Rimba - dibuat dengan Godot 4.7",
			"Desain, kode, pixel art karakter & monster: buatan sendiri",
			"Aset publik CC0: Kenney (kenney.nl)",
			"   - Tiny Town & Tiny Dungeon",
			"   - Fantasy UI Borders",
			"   - RPG Audio",
			"   - Roguelike/RPG Pack",
			"SFX combat: sintesis prosedural",
			"Inspirasi: Monster Hunter",
		]:
			var l := Label.new()
			l.text = line
			l.add_theme_font_size_override("font_size", 17)
			l.add_theme_color_override("font_color", Color("d8e8c8"))
			vb.add_child(l)
	)
