extends Control
## Layar hasil buruan: sukses/gagal, hadiah, rank.


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Audio.play_music(0.95)
	_build()


func _build() -> void:
	var r: Dictionary = GameState.hunt_result
	if r.is_empty():
		r = {"quest_name": "Latihan", "success": true, "rewards": {}, "money": 0}
	var success: bool = r.get("success", false)

	var bg := ColorRect.new()
	bg.color = Color("0d1410")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.panel_style(34))
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(520, 0)
	panel.add_child(box)

	var title := Label.new()
	title.text = "BURUAN SELESAI" if success else "BURUAN GAGAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color("f6d04d") if success else Color("e43b44"))
	title.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	title.add_theme_constant_override("outline_size", 6)
	box.add_child(title)

	var qn := Label.new()
	qn.text = str(r.get("quest_name", ""))
	qn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qn.add_theme_font_size_override("font_size", 20)
	qn.add_theme_color_override("font_color", Color("d8e8c8"))
	box.add_child(qn)

	var sep := HSeparator.new()
	box.add_child(sep)

	if success:
		var rewards: Dictionary = r.get("rewards", {})
		for id in rewards:
			_add_row(box, GameState.material_name(id), "x" + str(rewards[id]), Color("9df07a"), 8)
		if int(r.get("money", 0)) > 0:
			_add_row(box, "Koin Cakrawala", "+" + str(r.get("money", 0)), Color("f6d04d"), 7)
		var pb: Dictionary = r.get("part_bonus", {})
		if not pb.is_empty():
			_add_row(box, "Bagian rusak: " + GameState.material_name(str(pb.get("id", ""))), "x" + str(pb.get("count", 1)), Color("f6a04d"), 8)
	else:
		_add_row(box, "Kamu tumbang. Coba lagi dengan ramuan yang cukup.", "", Color("c98a8a"))

	if success and str(r.get("quest_name", "")) == "Naga Akar Bangkit":
		var end := Label.new()
		end.text = "Naga Akar telah tumbang. Rimba aman... untuk sekarang."
		end.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		end.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		end.add_theme_font_size_override("font_size", 16)
		end.add_theme_color_override("font_color", Color("f6d04d"))
		box.add_child(end)

	var rank := Label.new()
	rank.text = "Rank Pemburu: %d" % GameState.hunter_rank()
	rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank.add_theme_font_size_override("font_size", 16)
	rank.add_theme_color_override("font_color", Color("7f9a7a"))
	box.add_child(rank)

	var btn := Button.new()
	btn.text = "KEMBALI KE DESA"
	btn.custom_minimum_size = Vector2(340, 56)
	btn.add_theme_font_size_override("font_size", 22)
	btn.focus_mode = Control.FOCUS_NONE
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("1d2b1f")
	normal.border_color = Color("4f9e4a")
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_color_override("font_color", Color("e8f0dc"))
	btn.pressed.connect(func() -> void:
		Audio.play("ui")
		get_tree().change_scene_to_file("res://scenes/village.tscn")
	)
	box.add_child(btn)

	if GameState.last_quest != "" and not GameState.QUESTS.get(GameState.last_quest, {}).is_empty():
		var again := Button.new()
		again.text = "ULANGI BURUAN"
		again.custom_minimum_size = Vector2(340, 50)
		again.add_theme_font_size_override("font_size", 20)
		UiTheme.style_button(again)
		again.pressed.connect(func() -> void:
			Audio.play("ui")
			GameState.active_quest = GameState.last_quest
			get_tree().change_scene_to_file("res://scenes/hunt_world.tscn")
		)
		box.add_child(again)


func _add_row(parent: Node, left_text: String, right_text: String, color: Color, icon := -1) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	if icon >= 0:
		var tr := TextureRect.new()
		var at := AtlasTexture.new()
		at.atlas = load("res://assets/sprites/icons.png")
		at.region = Rect2(icon * 12, 0, 12, 12)
		tr.texture = at
		tr.custom_minimum_size = Vector2(22, 22)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(tr)
	var l := Label.new()
	l.text = left_text
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", color)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var rr := Label.new()
	rr.text = right_text
	rr.add_theme_font_size_override("font_size", 20)
	rr.add_theme_color_override("font_color", color)
	row.add_child(rr)
	parent.add_child(row)
