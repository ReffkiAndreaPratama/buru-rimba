extends Node2D
## Desa hub: jalan-jalan santai, papan buruan, pandai besi, dan istirahat.

const TILE := 48.0
const VILLAGE_TILES := Vector2i(30, 20)

var village_size := Vector2(VILLAGE_TILES.x * TILE, VILLAGE_TILES.y * TILE)
var player: Player
var _ui: CanvasLayer
var _touch: TouchControls
var _prompt: Label
var _panel: Control

@onready var ground: Node2D = $Ground
@onready var props: Node2D = $Props
@onready var entities: Node2D = $Entities


func _ready() -> void:
	GameState.save_game()
	Audio.play_music(1.0)
	_build_ground()
	_build_walls()
	_spawn_player()
	_build_props()
	_build_ui()
	GameState.achievement_unlocked.connect(func(_id: String, ach_name: String) -> void:
		_toast("PENCAPAIAN TERBUKA: " + ach_name)
	)


# ---------------------------------------------------------------- dunia

func _build_ground() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	_make_source(ts, "res://assets/external/kenney_tiles/grass_a.png", 0)
	_make_source(ts, "res://assets/external/kenney_tiles/grass_b.png", 1)
	_make_source(ts, "res://assets/external/kenney_tiles/dirt.png", 2)
	var layer := TileMapLayer.new()
	layer.tile_set = ts
	layer.scale = Vector2(3, 3)
	layer.z_index = -10
	ground.add_child(layer)
	var rng := RandomNumberGenerator.new()
	rng.seed = 313
	for y in VILLAGE_TILES.y:
		for x in VILLAGE_TILES.x:
			var p := Vector2(x, y)
			var src := 1 if rng.randf() < 0.2 else 0
			var c := p - Vector2(14.5, 9.5)
			if absf(c.x) < 7.0 and absf(c.y) < 3.2:
				src = 2
			layer.set_cell(Vector2i(x, y), src, Vector2i.ZERO)


func _make_source(ts: TileSet, tex_path: String, id: int) -> void:
	var src := TileSetAtlasSource.new()
	src.texture = load(tex_path)
	src.texture_region_size = Vector2i(16, 16)
	src.create_tile(Vector2i.ZERO)
	ts.add_source(src, id)


func _spawn_player() -> void:
	player = load("res://scenes/actors/player.tscn").instantiate()
	player.position = village_size * 0.5
	entities.add_child(player)
	player.set_camera_limits(Rect2(Vector2.ZERO, village_size))


func _build_props() -> void:
	# tenda & tungku
	_add_prop_sprite("res://assets/sprites/tent.png", Vector2(720, 260))
	_add_prop_sprite("res://assets/sprites/campfire.png", Vector2(720, 340))
	_add_world_label(Vector2(720, 340), "Tungku")

	# papan buruan
	_add_prop_sprite("res://assets/sprites/board.png", Vector2(480, 470))
	_add_world_label(Vector2(480, 470), "Papan Buruan")

	# pandai besi
	_add_prop_sprite("res://assets/sprites/anvil.png", Vector2(960, 470))
	_add_prop_sprite("res://assets/sprites/npcs.png", Vector2(910, 430), 0, 2)
	_add_world_label(Vector2(960, 470), "Pandai Besi")

	# warga
	_add_prop_sprite("res://assets/sprites/npcs.png", Vector2(860, 590), 1, 2)
	_add_world_label(Vector2(860, 590), "Warga")
	var villager := _add_interactable(Vector2(860, 620), "Bicara dengan warga", 44.0)
	villager.interacted.connect(func(_p: Node) -> void:
		_open_villager_dialog()
	)

	# rumah warga (komposisi 2x2 dari kit Kenney)
	_add_house(Vector2(170, 170), "roof_wood")
	_add_house(Vector2(1090, 170), "roof_red")
	_add_house(Vector2(170, 700), "roof_blue")
	_add_house(Vector2(1090, 700), "roof_wood")

	# sumur dan pagar
	_add_prop_sprite("res://assets/external/kenney_tiles/well.png", Vector2(620, 780))
	_add_world_label(Vector2(620, 780), "Sumur")
	_add_solid_circle(Vector2(620, 800), 18.0)
	for i in 6:
		var fence := "a" if i % 2 == 0 else "b"
		_add_prop_sprite("res://assets/external/kenney_tiles/fence_%s.png" % fence, Vector2(430 + i * 48, 640))

	# pepohonan, batu, dan hiasan dari Kenney Tiny Town
	var tree_spots := [
		Vector2(120, 420), Vector2(360, 115), Vector2(700, 125), Vector2(1000, 105),
		Vector2(1345, 430), Vector2(115, 570), Vector2(1320, 600),
		Vector2(420, 885), Vector2(900, 885), Vector2(1245, 885),
	]
	var tree_i := 0
	for p in tree_spots:
		tree_i += 1
		_add_prop_sprite("res://assets/external/kenney_tiles/tree_%d.png" % (1 + tree_i % 4), p)
		_add_solid_circle(p + Vector2(0, 16), 9.0)
	_add_prop_sprite("res://assets/external/kenney_tiles/tree_apple.png", Vector2(760, 875))
	_add_prop_sprite("res://assets/external/kenney_tiles/rock_big.png", Vector2(1160, 615))
	_add_prop_sprite("res://assets/external/kenney_tiles/rock_med.png", Vector2(300, 615))
	_add_prop_sprite("res://assets/external/kenney_tiles/mushroom.png", Vector2(520, 665))
	_add_prop_sprite("res://assets/external/kenney_tiles/flowers.png", Vector2(920, 645))
	_add_prop_sprite("res://assets/external/kenney_tiles/hay.png", Vector2(540, 870))

	# titik interaksi
	var board := _add_interactable(Vector2(480, 500), "Papan Buruan", 44.0)
	board.interacted.connect(func(_p: Node) -> void:
		_open_quest_panel()
	)
	var smith := _add_interactable(Vector2(960, 500), "Pandai Besi", 44.0)
	smith.interacted.connect(func(_p: Node) -> void:
		_open_craft_panel()
	)
	var fire := _add_interactable(Vector2(720, 370), "Istirahat", 44.0)
	fire.interacted.connect(func(_p: Node) -> void:
		GameState.save_game()
		Audio.play("heal")
		_toast("Beristirahat... progres disimpan.")
	)


func _build_walls() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var t := 80.0
	_add_wall(body, Vector2(-t * 0.5, village_size.y * 0.5), Vector2(t, village_size.y + t * 2.0))
	_add_wall(body, Vector2(village_size.x + t * 0.5, village_size.y * 0.5), Vector2(t, village_size.y + t * 2.0))
	_add_wall(body, Vector2(village_size.x * 0.5, -t * 0.5), Vector2(village_size.x + t * 2.0, t))
	_add_wall(body, Vector2(village_size.x * 0.5, village_size.y + t * 0.5), Vector2(village_size.x + t * 2.0, t))


func _add_wall(body: StaticBody2D, pos: Vector2, sz: Vector2) -> void:
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = sz
	cs.shape = rect
	cs.position = pos
	body.add_child(cs)


func _add_house(pos: Vector2, roof: String) -> void:
	_add_prop_sprite("res://assets/external/kenney_tiles/%s_tl.png" % roof, pos)
	_add_prop_sprite("res://assets/external/kenney_tiles/%s_tr.png" % roof, pos + Vector2(48, 0))
	_add_prop_sprite("res://assets/external/kenney_tiles/%s_bl.png" % roof, pos + Vector2(0, 48))
	_add_prop_sprite("res://assets/external/kenney_tiles/%s_br.png" % roof, pos + Vector2(48, 48))
	_add_solid_rect(pos + Vector2(48, 44), Vector2(92, 36))


func _add_solid_rect(pos: Vector2, sz: Vector2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = sz
	cs.shape = rect
	body.add_child(cs)
	props.add_child(body)


func _add_solid_circle(pos: Vector2, radius: float) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	cs.shape = circle
	body.add_child(cs)
	props.add_child(body)


func _add_prop_sprite(tex_path: String, pos: Vector2, frame := 0, hframes := 1) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(tex_path)
	s.hframes = hframes
	s.frame = frame
	s.scale = Vector2(3, 3)
	s.position = pos
	s.z_index = 1
	props.add_child(s)
	return s


func _add_world_label(pos: Vector2, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color("f4e8c1"))
	l.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	l.add_theme_constant_override("outline_size", 5)
	l.position = pos + Vector2(-60, -66)
	l.size = Vector2(120, 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	props.add_child(l)


func _add_interactable(pos: Vector2, prompt: String, radius: float) -> Interactable:
	var area := Interactable.new()
	area.position = pos
	area.prompt = prompt
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	cs.shape = circle
	area.add_child(cs)
	entities.add_child(area)
	return area


# ---------------------------------------------------------------- UI

func _build_ui() -> void:
	_ui = CanvasLayer.new()
	add_child(_ui)

	_prompt = Label.new()
	_prompt.add_theme_font_size_override("font_size", 22)
	_prompt.add_theme_color_override("font_color", Color("f6d04d"))
	_prompt.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	_prompt.add_theme_constant_override("outline_size", 5)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_left = -300
	_prompt.offset_right = 300
	_prompt.offset_top = -235
	_prompt.offset_bottom = -195
	_ui.add_child(_prompt)

	_touch = load("res://scenes/ui/touch_controls.tscn").instantiate()
	_ui.add_child(_touch)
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
	_touch.interact_pressed.connect(func() -> void:
		if player:
			player.touch_interact()
	)
	_touch.item_pressed.connect(func() -> void:
		if player:
			player.touch_item()
	)
	_touch.trap_pressed.connect(func() -> void:
		if player:
			player.touch_trap()
	)
	_touch.bomb_pressed.connect(func() -> void:
		if player:
			player.touch_bomb()
	)

	player.prompt_changed.connect(func(text: String) -> void:
		_prompt.text = ("E   %s" % text) if text != "" else ""
	)

	var menu_btn := Button.new()
	menu_btn.text = "MENU"
	menu_btn.add_theme_font_size_override("font_size", 16)
	menu_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu_btn.offset_left = -104
	menu_btn.offset_top = 16
	menu_btn.offset_right = -16
	menu_btn.offset_bottom = 56
	UiTheme.style_button(menu_btn)
	menu_btn.pressed.connect(_open_village_menu)
	_ui.add_child(menu_btn)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if _panel:
			_close_panel()
		else:
			_open_village_menu()
		get_viewport().set_input_as_handled()


func _open_village_menu() -> void:
	Audio.play("menu_open")
	var vb := _show_panel("MENU DESA")
	var resume := Button.new()
	resume.text = "LANJUT BERJALAN"
	resume.custom_minimum_size = Vector2(0, 48)
	UiTheme.style_button(resume)
	resume.pressed.connect(_close_panel)
	vb.add_child(resume)

	var save_btn := Button.new()
	save_btn.text = "SIMPAN PROGRES"
	save_btn.custom_minimum_size = Vector2(0, 48)
	UiTheme.style_button(save_btn)
	save_btn.pressed.connect(func() -> void:
		GameState.save_game()
		Audio.play("heal")
		_toast("Progres disimpan.")
	)
	vb.add_child(save_btn)

	var quit_btn := Button.new()
	quit_btn.text = "KEMBALI KE JUDUL"
	quit_btn.custom_minimum_size = Vector2(0, 48)
	UiTheme.style_button(quit_btn)
	quit_btn.pressed.connect(func() -> void:
		GameState.save_game()
		_close_panel()
		get_tree().change_scene_to_file("res://scenes/title.tscn")
	)
	vb.add_child(quit_btn)

	_add_close_button(vb)


func _toast(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color("d8e8c8"))
	l.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	l.add_theme_constant_override("outline_size", 5)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_CENTER_TOP)
	l.offset_left = -300
	l.offset_right = 300
	l.offset_top = 28
	l.offset_bottom = 60
	_ui.add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(1.4)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)


func _show_panel(title: String) -> VBoxContainer:
	_close_panel()
	player.input_locked = true
	_touch.reset()
	_touch.visible = false
	_prompt.text = ""

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.panel_style(30))
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(640, 0)
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 32)
	t.add_theme_color_override("font_color", Color("f6d04d"))
	t.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	t.add_theme_constant_override("outline_size", 5)
	vb.add_child(t)

	_panel = root
	return vb


func _close_panel() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null
	if player:
		player.input_locked = false
		player.refresh_prompt()
	if _touch:
		_touch.visible = true


func _add_close_button(parent: Node) -> void:
	var b := Button.new()
	b.text = "TUTUP"
	b.custom_minimum_size = Vector2(0, 48)
	UiTheme.style_button(b)
	b.pressed.connect(func() -> void:
		Audio.play("ui")
		_close_panel()
	)
	parent.add_child(b)


func _open_quest_panel() -> void:
	Audio.play("ui")
	var vb := _show_panel("Papan Buruan")
	var head := Label.new()
	head.text = "Rank Pemburu: %d      Koin: %d" % [GameState.hunter_rank(), GameState.money]
	head.add_theme_font_size_override("font_size", 16)
	head.add_theme_color_override("font_color", Color("9ab08f"))
	vb.add_child(head)
	for id in GameState.available_quests():
		var q: Dictionary = GameState.QUESTS[id]
		var b := Button.new()
		b.text = "%s   [Rank %d]\n%s" % [q["name"], q["rank"], q["desc"]]
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 64)
		b.add_theme_font_size_override("font_size", 17)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		UiTheme.style_button(b)
		b.pressed.connect(func() -> void:
			Audio.play("ui")
			GameState.start_quest(id)
			_close_panel()
			get_tree().change_scene_to_file("res://scenes/hunt_world.tscn")
		)
		vb.add_child(b)
	_add_close_button(vb)


func _open_craft_panel() -> void:
	Audio.play("ui")
	var vb := _show_panel("Pandai Besi")
	vb.custom_minimum_size = Vector2(780, 0)
	var head := Label.new()
	head.text = "Koin: %d      Armor Lv.%d      Rank: %d" % [GameState.money, GameState.armor_level, GameState.hunter_rank()]
	head.add_theme_font_size_override("font_size", 16)
	head.add_theme_color_override("font_color", Color("9ab08f"))
	vb.add_child(head)

	for id in GameState.WEAPONS:
		var w: Dictionary = GameState.WEAPONS[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var icon := TextureRect.new()
		var at := AtlasTexture.new()
		at.atlas = load("res://assets/sprites/icons.png")
		at.region = Rect2(0, 0, 12, 12)
		icon.texture = at
		icon.custom_minimum_size = Vector2(30, 30)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)
		var lbl := Label.new()
		var status := ""
		if id in GameState.unlocked_weapons:
			status = "DIPAKAI" if GameState.equipped_weapon == id else "DIMILIKI"
		else:
			status = "Bahan: " + _cost_text(w["cost"])
		var elem := str(w.get("element", ""))
		var elem_text := ""
		if elem != "":
			elem_text = "  •  Elemen: " + str(GameState.ELEMENTS.get(elem, elem))
		if id in GameState.unlocked_weapons:
			lbl.text = "%s Lv.%d  (%d dmg)%s\n%s" % [w["name"], GameState.weapon_level(id), GameState.weapon_damage(id), elem_text, status]
		else:
			lbl.text = "%s  (%d dmg)%s\n%s" % [w["name"], w["damage"], elem_text, status]
		lbl.add_theme_font_size_override("font_size", 17)
		lbl.custom_minimum_size = Vector2(380, 0)
		row.add_child(lbl)

		var b := Button.new()
		b.custom_minimum_size = Vector2(130, 48)
		UiTheme.style_button(b)
		if id in GameState.unlocked_weapons:
			b.text = "Pakai" if GameState.equipped_weapon != id else "Dipakai"
			b.disabled = GameState.equipped_weapon == id
			b.pressed.connect(func() -> void:
				GameState.equip_weapon(id)
				Audio.play("ui")
				_open_craft_panel()
			)
		else:
			b.text = "Buat"
			b.disabled = not GameState.can_afford(w["cost"])
			b.pressed.connect(func() -> void:
				if GameState.craft_weapon(id):
					GameState.equip_weapon(id)
					Audio.play("complete")
					_open_craft_panel()
			)
		row.add_child(b)

		if id in GameState.unlocked_weapons and GameState.weapon_level(id) < 3:
			var lv := GameState.weapon_level(id)
			var cost := GameState.weapon_upgrade_cost(id)
			var ub := Button.new()
			ub.text = "Lv.%d→%d" % [lv, lv + 1]
			ub.tooltip_text = "Biaya: " + _cost_text(cost)
			ub.custom_minimum_size = Vector2(100, 48)
			UiTheme.style_button(ub)
			ub.disabled = not GameState.can_afford(cost)
			ub.pressed.connect(func() -> void:
				if GameState.upgrade_weapon(id):
					Audio.play("complete")
					_open_craft_panel()
			)
			row.add_child(ub)
		vb.add_child(row)

	var armor_cost := {"kulit_tebal": 2 + GameState.armor_level * 2}
	var ab := Button.new()
	ab.text = "Tingkatkan Armor Lv.%d → Lv.%d   (+20 HP, +4%% serangan)   Bahan: %s" % [
		GameState.armor_level, GameState.armor_level + 1, _cost_text(armor_cost)
	]
	ab.custom_minimum_size = Vector2(0, 48)
	UiTheme.style_button(ab)
	ab.disabled = GameState.armor_level >= 5 or not GameState.can_afford(armor_cost)
	ab.pressed.connect(func() -> void:
		if GameState.upgrade_armor():
			Audio.play("complete")
			_open_craft_panel()
	)
	vb.add_child(ab)

	var skill := Label.new()
	skill.text = "Bonus armor: Lv.3 regen stamina +25%  •  Lv.5 cooldown hindar -30%"
	skill.add_theme_font_size_override("font_size", 14)
	skill.add_theme_color_override("font_color", Color("9ab08f"))
	skill.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(skill)

	var pb := Button.new()
	pb.text = "Tas Ramuan Lv.%d → Lv.%d   (+1 ramuan per buruan)   %d koin" % [
		GameState.pouch_level, GameState.pouch_level + 1, GameState.pouch_cost()
	]
	pb.custom_minimum_size = Vector2(0, 48)
	UiTheme.style_button(pb)
	pb.disabled = GameState.pouch_level >= 3 or GameState.money < GameState.pouch_cost()
	pb.pressed.connect(func() -> void:
		if GameState.upgrade_pouch():
			Audio.play("complete")
			_open_craft_panel()
	)
	vb.add_child(pb)

	_add_close_button(vb)


func _open_villager_dialog() -> void:
	Audio.play("menu_open")
	var vb := _show_panel("Warga")
	var lines := [
		"Hati-hati di Rawa Kabut. Serigala di sana cepat sekali menyerang.",
		"Bawa senjata yang elemennya cocok. Setiap monster punya kelemahan!",
		"Kalau monster sudah memerah, segera hindar. Itu tanda ia mau menyerang.",
		"Babi Raksasa lemah terhadap Bara. Kadal Purba takut Daun. Kadal Bara takut Air.",
		"Kalau bagian monster rusak, kau dapat material bonus saat mengalahkannya.",
		"Jebakan dan bom bisa dibeli dari stok kamp setiap kali berburu.",
	]
	var l := Label.new()
	l.text = lines[randi() % lines.size()]
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 19)
	l.add_theme_color_override("font_color", Color("e8f0dc"))
	l.custom_minimum_size = Vector2(0, 0)
	vb.add_child(l)
	_add_close_button(vb)


func _cost_text(cost: Dictionary) -> String:
	var parts := []
	for id in cost:
		parts.append("%s x%d" % [GameState.material_name(id), cost[id]])
	return ", ".join(parts) if not parts.is_empty() else "gratis"
