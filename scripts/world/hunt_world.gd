extends Node2D
## Arena berburu: membangun dunia, spawn pemain + monster sesuai quest aktif,
## dan mengatur alur selesai/gagal menuju layar hasil.

const TILE := 48.0
const ARENA_TILES := Vector2i(50, 34)
const MONSTER_SPAWN := Vector2(24.0 * TILE, 8.0 * TILE)

const AREA_THEMES := {
	"Rimba Hijau": {"base": 0, "base_alt": 1, "floor": 2, "pond_tile": 3, "pond": 1.0, "tint": Color(1.0, 1.0, 1.0)},
	"Rawa Kabut": {"base": 0, "base_alt": 1, "floor": 2, "pond_tile": 3, "pond": 2.4, "tint": Color(0.72, 0.82, 0.85)},
	"Gua Bara": {"base": 4, "base_alt": 4, "floor": 2, "pond_tile": 5, "pond": 1.2, "tint": Color(0.72, 0.55, 0.5)},
	"Sarang Akar": {"base": 2, "base_alt": 0, "floor": 4, "pond_tile": 3, "pond": 0.8, "tint": Color(0.8, 0.85, 0.7)},
}

var arena_size := Vector2(ARENA_TILES.x * TILE, ARENA_TILES.y * TILE)
var player_spawn := Vector2(24.0 * TILE, 24.0 * TILE)
var player: Player
var monster: MonsterBase
var quest: Dictionary
var _quest_done := false

@onready var hud: GameHUD = $HUD
@onready var entities: Node2D = $Entities
@onready var props: Node2D = $Props
@onready var ground: Node2D = $Ground


func _ready() -> void:
	Audio.play_music(1.12)
	quest = GameState.quest_data()
	if quest.is_empty():
		# fallback saat scene dibuka langsung (mis. untuk tes)
		GameState.active_quest = "q_babi"
		quest = GameState.quest_data()
	_build_ground()
	_build_walls()
	_spawn_props()
	_spawn_player()
	_spawn_monster()
	hud.setup(player, monster, quest, arena_size, player_spawn)
	hud.return_to_village.connect(_leave_hunt)
	hud.show_banner("BURU: " + str(monster.display_name), 1.3)


# ---------------------------------------------------------------- dunia

func _build_ground() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	_make_source(ts, "res://assets/external/kenney_tiles/grass_a.png", 0)
	_make_source(ts, "res://assets/external/kenney_tiles/grass_b.png", 1)
	_make_source(ts, "res://assets/external/kenney_tiles/dirt.png", 2)
	_make_source(ts, "res://assets/sprites/tile_water.png", 3)
	_make_source(ts, "res://assets/external/kenney_tiles/floor_stone.png", 4)
	_make_source(ts, "res://assets/sprites/tile_lava.png", 5)

	var layer := TileMapLayer.new()
	layer.name = "TileLayer"
	layer.tile_set = ts
	layer.scale = Vector2(3, 3)
	layer.z_index = -10
	ground.add_child(layer)

	var theme: Dictionary = AREA_THEMES.get(str(quest.get("area", "Rimba Hijau")), AREA_THEMES["Rimba Hijau"])
	var base_main: int = theme["base"]
	var base_alt: int = theme["base_alt"]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(quest.get("name", "")) + "|" + str(quest.get("monster", "")))
	var center := Vector2(ARENA_TILES.x * 0.5, ARENA_TILES.y * 0.62) + Vector2(rng.randi_range(-3, 3), rng.randi_range(-2, 2))
	var pond_center := Vector2(rng.randi_range(6, 14), rng.randi_range(4, 10))
	var layout := str(quest.get("layout", "biasa"))
	var pond_r: float = 4.0 * float(theme["pond"])
	if layout == "rawa":
		pond_r *= 1.6
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = hash(str(quest.get("name", "")) + "|rocks")
	var rock_centers: Array = []
	for i in 6:
		rock_centers.append(Vector2(rng2.randi_range(4, ARENA_TILES.x - 4), rng2.randi_range(4, ARENA_TILES.y - 4)))
	for y in ARENA_TILES.y:
		for x in ARENA_TILES.x:
			var p := Vector2(x, y)
			var src := base_alt if rng.randf() < 0.22 else base_main
			var d := p - center
			if (d.x * d.x) / 196.0 + (d.y * d.y) / 64.0 < 1.0:
				src = int(theme["floor"])
			var pond := p - pond_center
			if (pond.x * pond.x) / (pond_r * pond_r) + (pond.y * pond.y) / (pond_r * 0.75 * pond_r * 0.75) < 1.0:
				src = int(theme["pond_tile"])
			if p.distance_to(Vector2(43, 27)) < 5.0:
				src = 4
			if layout == "sesak":
				for rc in rock_centers:
					if p.distance_to(rc) < 2.6:
						src = 4
						break
			layer.set_cell(Vector2i(x, y), src, Vector2i.ZERO)

	var mod := CanvasModulate.new()
	mod.color = theme["tint"]
	add_child(mod)


func _make_source(ts: TileSet, tex_path: String, id: int) -> void:
	var src := TileSetAtlasSource.new()
	src.texture = load(tex_path)
	src.texture_region_size = Vector2i(16, 16)
	src.create_tile(Vector2i.ZERO)
	ts.add_source(src, id)


func _build_walls() -> void:
	var body := StaticBody2D.new()
	body.name = "Boundary"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var t := 80.0
	_add_wall(body, Vector2(-t * 0.5, arena_size.y * 0.5), Vector2(t, arena_size.y + t * 2.0))
	_add_wall(body, Vector2(arena_size.x + t * 0.5, arena_size.y * 0.5), Vector2(t, arena_size.y + t * 2.0))
	_add_wall(body, Vector2(arena_size.x * 0.5, -t * 0.5), Vector2(arena_size.x + t * 2.0, t))
	_add_wall(body, Vector2(arena_size.x * 0.5, arena_size.y + t * 0.5), Vector2(arena_size.x + t * 2.0, t))


func _add_wall(body: StaticBody2D, pos: Vector2, sz: Vector2) -> void:
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = sz
	cs.shape = rect
	cs.position = pos
	body.add_child(cs)


func _spawn_props() -> void:
	# kemah di titik spawn pemain
	_add_sprite("res://assets/sprites/tent.png", player_spawn + Vector2(-90, -10))
	_add_sprite("res://assets/sprites/campfire.png", player_spawn + Vector2(20, 30))

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(quest.get("name", "")) + "|props") 
	var layout := str(quest.get("layout", "biasa"))
	var target_props := 22 + rng.randi_range(0, 10)
	if layout == "sesak":
		target_props += 8
	elif layout == "rawa":
		target_props -= 5
	var placed: Array = []
	var tries := 0
	while placed.size() < target_props and tries < 500:
		tries += 1
		var p := Vector2(rng.randf_range(90, arena_size.x - 90), rng.randf_range(90, arena_size.y - 90))
		if p.distance_to(player_spawn) < 230 or p.distance_to(MONSTER_SPAWN) < 230:
			continue
		var ok := true
		for q in placed:
			if p.distance_to(q) < 150:
				ok = false
				break
		if not ok:
			continue
		placed.append(p)
		var theme_name := str(quest.get("area", "Rimba Hijau"))
		var roll := rng.randf()
		var tree := "res://assets/external/kenney_tiles/tree_%d.png" % (1 + rng.randi() % 4)
		var bush := "res://assets/external/kenney_tiles/bush_%d.png" % (1 + rng.randi() % 2)
		if theme_name == "Gua Bara":
			if roll < 0.55:
				_add_prop("res://assets/external/kenney_tiles/rock_med.png", p, 11.0)
			elif roll < 0.75:
				_add_sprite("res://assets/external/kenney_tiles/torch.png", p + Vector2(0, -10), 2)
			elif roll < 0.9:
				_add_sprite("res://assets/external/kenney_tiles/barrel.png", p, 1)
			else:
				_add_sprite("res://assets/external/kenney_tiles/skull.png", p, 1)
		elif theme_name == "Sarang Akar":
			if roll < 0.4:
				_add_prop("res://assets/external/kenney_tiles/tree_apple.png", p, 9.0)
			elif roll < 0.65:
				_add_prop("res://assets/external/kenney_tiles/rock_big.png", p, 12.0)
			elif roll < 0.85:
				_add_sprite("res://assets/external/kenney_tiles/skull.png", p, 1)
			else:
				_add_sprite("res://assets/external/kenney_tiles/chest.png", p, 1)
		elif theme_name == "Rawa Kabut":
			if roll < 0.3:
				_add_prop(tree, p, 9.0)
			elif roll < 0.55:
				_add_prop("res://assets/external/kenney_tiles/rock_med.png", p, 11.0)
			else:
				_add_prop(bush, p, -1.0)
		else:
			var tree_max := 0.5
			var rock_max := 0.75
			if layout == "sesak":
				tree_max = 0.3
				rock_max = 0.8
			elif layout == "rawa":
				tree_max = 0.3
				rock_max = 0.5
			if roll < tree_max:
				_add_prop(tree, p, 9.0)
			elif roll < rock_max:
				_add_prop("res://assets/external/kenney_tiles/rock_med.png", p, 11.0)
			else:
				_add_prop(bush, p, -1.0)

	# titik panen
	_add_gather(Vector2(420, 640), "res://assets/sprites/bush.png", "Panen buah rimba", "buah_rimba")
	_add_gather(Vector2(1960, 560), "res://assets/sprites/bush.png", "Panen buah rimba", "buah_rimba")
	_add_gather(Vector2(360, 1280), "res://assets/sprites/rock.png", "Tambang bijih", "batu_bijih")
	_add_gather(Vector2(2080, 1300), "res://assets/sprites/rock.png", "Tambang bijih", "batu_bijih")


func _add_sprite(tex_path: String, pos: Vector2, z := 1) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(tex_path)
	s.scale = Vector2(3, 3)
	s.position = pos
	s.z_index = z
	props.add_child(s)
	return s


func _add_prop(tex_path: String, pos: Vector2, solid_radius: float) -> void:
	_add_sprite(tex_path, pos)
	if solid_radius <= 0.0:
		return
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos + Vector2(0, 20)
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = solid_radius
	cs.shape = circle
	body.add_child(cs)
	props.add_child(body)


func _add_gather(pos: Vector2, tex_path: String, prompt: String, mat_id: String) -> void:
	var area := Interactable.new()
	area.prompt = prompt
	area.position = pos
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 26.0
	shape.shape = circle
	area.add_child(shape)
	var spr := Sprite2D.new()
	spr.texture = load(tex_path)
	spr.scale = Vector2(3, 3)
	area.add_child(spr)
	entities.add_child(area)
	area.interacted.connect(func(_p: Node) -> void:
		GameState.add_material(mat_id, 2)
		_spawn_float_text("+2 " + GameState.material_name(mat_id), area.global_position)
		Audio.play("pickup")
		spr.modulate = Color(0.5, 0.5, 0.5, 0.6)
		area.monitorable = false
		area.prompt = ""
	)


func _spawn_float_text(text: String, pos: Vector2, color := Color("9df07a")) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	label.add_theme_constant_override("outline_size", 5)
	label.z_index = 10
	label.global_position = pos + Vector2(-30, -30)
	entities.add_child(label)
	var tw := label.create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "global_position:y", label.global_position.y - 36.0, 0.6)
	tw.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.2)
	tw.set_parallel(false)
	tw.tween_callback(label.queue_free)


# ---------------------------------------------------------------- aktor

func _spawn_player() -> void:
	player = load("res://scenes/actors/player.tscn").instantiate()
	player.position = player_spawn
	entities.add_child(player)
	player.set_camera_limits(Rect2(Vector2.ZERO, arena_size))
	player.died.connect(_on_player_died)


func _spawn_monster() -> void:
	var scene_path := "res://scenes/actors/boar.tscn"
	match str(quest.get("monster", "boar")):
		"lizard":
			scene_path = "res://scenes/actors/lizard.tscn"
		"fire_lizard":
			scene_path = "res://scenes/actors/fire_lizard.tscn"
		"root_dragon":
			scene_path = "res://scenes/actors/root_dragon.tscn"
		"mist_wolf":
			scene_path = "res://scenes/actors/mist_wolf.tscn"
		"shadow_dragon":
			scene_path = "res://scenes/actors/root_shadow.tscn"
	monster = load(scene_path).instantiate()
	monster.max_health = int(round(monster.max_health * float(quest.get("hp_mult", 1.0))))
	monster.attack_damage = int(round(monster.attack_damage * float(quest.get("dmg_mult", 1.0))))
	monster.position = MONSTER_SPAWN
	monster.died.connect(_on_monster_died)
	entities.add_child(monster)


# ---------------------------------------------------------------- alur quest

func _on_monster_died(m: MonsterBase) -> void:
	if _quest_done:
		return
	_quest_done = true
	GameState.record_kill(m.monster_id)
	var broken := m.part_broken
	var mat := str(m.part_material)
	hud.show_banner("BURUAN SELESAI!")
	Audio.play("complete")
	await get_tree().create_timer(2.2).timeout
	GameState.finish_hunt(true)
	if broken and mat != "":
		GameState.add_material(mat, 1)
		GameState.hunt_result["part_bonus"] = {"id": mat, "count": 1}
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://scenes/results.tscn")


func _on_player_died() -> void:
	if _quest_done:
		return
	_quest_done = true
	hud.show_banner("KAU TUMBANG...")
	Audio.play("fail")
	await get_tree().create_timer(2.4).timeout
	GameState.finish_hunt(false)
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://scenes/results.tscn")


func _leave_hunt() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	GameState.active_quest = ""
	get_tree().change_scene_to_file("res://scenes/village.tscn")
