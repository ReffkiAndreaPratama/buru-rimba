extends Node
## State global: progres, material, senjata, quest, dan save/load.
## Juga menyiapkan InputMap secara runtime agar project.godot tetap ringkas.

signal materials_changed
signal money_changed
signal achievement_unlocked(id: String, ach_name: String)

const SAVE_PATH := "user://save.json"

const WEAPONS := {
	"pedang_besar": {
		"name": "Pedang Besar",
		"desc": "Ayunan lambat, damage besar.",
		"damage": 26, "swing": 0.42, "reach": 46.0, "combo": 2,
		"cost": {},
	},
	"pedang_perisai": {
		"name": "Pedang & Perisai",
		"desc": "Cepat dan seimbang, bisa combo 3x.",
		"damage": 13, "swing": 0.24, "reach": 36.0, "combo": 3, "element": "daun",
		"cost": {"taring_babi": 3},
	},
	"palu": {
		"name": "Palu Besi",
		"desc": "Lambat, tapi mudah membuat monster staggger.",
		"damage": 34, "swing": 0.55, "reach": 42.0, "combo": 2, "element": "api",
		"cost": {"taring_babi": 5, "sisik_kadal": 2},
	},
	"panah": {
		"name": "Panah Rimba",
		"desc": "Serang dari jauh. Aman, tapi damage kecil.",
		"damage": 12, "swing": 0.32, "reach": 220.0, "combo": 1, "type": "ranged", "element": "air",
		"cost": {"sisik_kadal": 3},
	},
}

const ACHIEVEMENTS := {
	"first_hunt": {"name": "Pemburu Pertama", "desc": "Selesaikan buruan pertamamu."},
	"kills_5": {"name": "Berpengalaman", "desc": "Kalahkan 5 monster."},
	"kills_15": {"name": "Pemburu Sejati", "desc": "Kalahkan 15 monster."},
	"kill_boar": {"name": "Penakluk Babi", "desc": "Kalahkan Babi Raksasa."},
	"kill_lizard": {"name": "Sisik Terkumpul", "desc": "Kalahkan Kadal Purba."},
	"kill_fire": {"name": "Pemadam Bara", "desc": "Kalahkan Kadal Bara."},
	"kill_wolf": {"name": "Penjinak Kabut", "desc": "Kalahkan Serigala Kabut."},
	"kill_naga": {"name": "Naga Akar Tumbang", "desc": "Kalahkan Naga Akar."},
	"kill_shadow": {"name": "Pengusir Bayangan", "desc": "Kalahkan Naga Bayangan."},
	"first_craft": {"name": "Pandai Besi", "desc": "Buat senjatamu sendiri."},
	"armor_max": {"name": "Baja Berlapis", "desc": "Armor sampai Lv.5."},
	"pouch_max": {"name": "Bekal Penuh", "desc": "Tas ramuan sampai Lv.3."},
	"rank_5": {"name": "Legenda Rimba", "desc": "Capai Rank Pemburu 5."},
}

const ELEMENTS := {
	"api": "Bara",
	"air": "Air",
	"daun": "Daun",
}

const MATERIAL_NAMES := {
	"taring_babi": "Taring Babi",
	"kulit_tebal": "Kulit Tebal",
	"daging": "Daging Segar",
	"sisik_kadal": "Sisik Kadal",
	"ekor_kadal": "Ekor Kadal",
	"sirip_akar": "Sirip Akar",
	"ramuan": "Ramuan",
	"buah_rimba": "Buah Rimba",
	"batu_bijih": "Batu Bijih",
	"sisik_bara": "Sisik Bara",
	"taring_naga": "Taring Naga",
	"bulu_serigala": "Bulu Serigala",
}

const QUESTS := {
	"q_babi": {
		"name": "Babi Ngamuk di Ladang",
		"desc": "Satu Babi Raksasa menerobos ladang warga. Usir!",
		"monster": "boar", "count": 1, "area": "Rimba Hijau", "rank": 1,
		"hp_mult": 1.0, "dmg_mult": 1.0,
		"reward": {"taring_babi": 2, "daging": 3}, "money": 50,
	},
	"q_kadal": {
		"name": "Sisik di Rawa Kabut",
		"desc": "Kadal Purba berkeliaran di rawa. Kumpulkan sisiknya.",
		"monster": "lizard", "count": 1, "area": "Rawa Kabut", "rank": 1, "layout": "rawa",
		"hp_mult": 1.0, "dmg_mult": 1.0,
		"reward": {"sisik_kadal": 3, "ekor_kadal": 1}, "money": 80,
	},
	"q_serigala": {
		"name": "Serigala di Balik Kabut",
		"desc": "Serigala Kabut memangsa ternak warga. Ia cepat - hindar tepat waktu!",
		"monster": "mist_wolf", "count": 1, "area": "Rawa Kabut", "rank": 2, "layout": "rawa",
		"hp_mult": 1.0, "dmg_mult": 1.0,
		"reward": {"bulu_serigala": 3, "daging": 2}, "money": 130,
	},
	"q_babi_2": {
		"name": "Taring Sang Raja",
		"desc": "Babi Raksasa yang lebih ganas muncul. Waspada!",
		"monster": "boar", "count": 1, "area": "Rimba Hijau", "rank": 2,
		"hp_mult": 1.8, "dmg_mult": 1.4,
		"reward": {"taring_babi": 4, "kulit_tebal": 2}, "money": 120,
	},
	"q_kadal_bara": {
		"name": "Bara di Gua Gelap",
		"desc": "Kadal Bara terbangun di Gua Bara. Jangan biarkan ia lolos.",
		"monster": "fire_lizard", "count": 1, "area": "Gua Bara", "rank": 2, "layout": "sesak",
		"hp_mult": 1.1, "dmg_mult": 1.1,
		"reward": {"sisik_bara": 3, "daging": 2}, "money": 150,
	},
	"q_naga": {
		"name": "Naga Akar Bangkit",
		"desc": "Monster terkuat rimba. Kalahkan Naga Akar di sarangnya.",
		"monster": "root_dragon", "count": 1, "area": "Sarang Akar", "rank": 3, "layout": "sesak",
		"hp_mult": 1.0, "dmg_mult": 1.0,
		"reward": {"sirip_akar": 3, "taring_naga": 2}, "money": 250,
	},
	"q_bara_2": {
		"name": "Bara yang Membara",
		"desc": "Kadal Bara yang lebih ganas kembali. Bawa senjata air?",
		"monster": "fire_lizard", "count": 1, "area": "Gua Bara", "rank": 3, "layout": "sesak",
		"hp_mult": 1.6, "dmg_mult": 1.4,
		"reward": {"sisik_bara": 5, "kulit_tebal": 1}, "money": 200,
	},
	"q_naga_2": {
		"name": "Akar yang Tak Pernah Mati",
		"desc": "Naga Akar bangkit lagi, lebih kuat. Buktikan kau pemburu sejati.",
		"monster": "root_dragon", "count": 1, "area": "Sarang Akar", "rank": 4, "layout": "sesak",
		"hp_mult": 1.5, "dmg_mult": 1.3,
		"reward": {"sirip_akar": 5, "taring_naga": 3}, "money": 400,
	},
	"q_naga_bayangan": {
		"name": "Bayangan di Sarang Akar",
		"desc": "Naga Bayangan - wujud gelap Naga Akar - berkeliaran. Kelemahannya: Daun.",
		"monster": "shadow_dragon", "count": 1, "area": "Sarang Akar", "rank": 4, "layout": "sesak",
		"hp_mult": 1.0, "dmg_mult": 1.0,
		"reward": {"sirip_akar": 4, "taring_naga": 2}, "money": 350,
	},
}

# --- progres permanen ---
var money := 0
var materials := {}
var unlocked_weapons := ["pedang_besar"]
var equipped_weapon := "pedang_besar"
var armor_level := 0
var pouch_level := 0
var completed_quests := {}
var achievements := {}
var total_kills := 0
var kills_by_monster := {}
var weapon_levels := {}

# --- state sementara (per sesi) ---
var active_quest := ""
var hunt_result := {}
var sfx_volume := 0.8
var intro_played := false
var last_quest := ""


func _ready() -> void:
	_setup_input()
	load_game()
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(sfx_volume, 0.0001)))


# ------------------------------------------------------------ data helpers

func unlock(id: String) -> void:
	if achievements.has(id) or not ACHIEVEMENTS.has(id):
		return
	achievements[id] = true
	achievement_unlocked.emit(id, str(ACHIEVEMENTS[id]["name"]))
	save_game()


func achievement_count() -> int:
	return achievements.size()


func record_kill(monster_id: String) -> void:
	if monster_id == "":
		return
	total_kills += 1
	kills_by_monster[monster_id] = kills_by_monster.get(monster_id, 0) + 1
	match monster_id:
		"boar":
			unlock("kill_boar")
		"lizard":
			unlock("kill_lizard")
		"fire_lizard":
			unlock("kill_fire")
		"mist_wolf":
			unlock("kill_wolf")
		"root_dragon":
			unlock("kill_naga")
		"shadow_dragon":
			unlock("kill_shadow")
	if total_kills >= 5:
		unlock("kills_5")
	if total_kills >= 15:
		unlock("kills_15")


func hunter_rank() -> int:
	var done := 0
	for k in completed_quests:
		done += completed_quests[k]
	return clampi(1 + done / 2, 1, 5)


func weapon_data() -> Dictionary:
	return WEAPONS.get(equipped_weapon, WEAPONS["pedang_besar"])


func max_health() -> int:
	return 100 + armor_level * 20


func material_name(id: String) -> String:
	return MATERIAL_NAMES.get(id, id.capitalize())


func quest_data() -> Dictionary:
	return QUESTS.get(active_quest, {})


func available_quests() -> Array:
	var out := []
	for id in QUESTS:
		if QUESTS[id]["rank"] <= hunter_rank():
			out.append(id)
	return out


func start_quest(id: String) -> void:
	active_quest = id


# ------------------------------------------------------------ inventory

func add_material(id: String, amount := 1) -> void:
	materials[id] = materials.get(id, 0) + amount
	materials_changed.emit()


func can_afford(cost: Dictionary) -> bool:
	for id in cost:
		if materials.get(id, 0) < cost[id]:
			return false
	return true


func spend(cost: Dictionary) -> void:
	for id in cost:
		materials[id] -= cost[id]
	materials_changed.emit()


func craft_weapon(id: String) -> bool:
	if id in unlocked_weapons or not WEAPONS.has(id):
		return false
	if not can_afford(WEAPONS[id]["cost"]):
		return false
	spend(WEAPONS[id]["cost"])
	unlocked_weapons.append(id)
	unlock("first_craft")
	save_game()
	return true


func weapon_level(id: String) -> int:
	return int(weapon_levels.get(id, 1))


func weapon_damage(id: String) -> int:
	if not WEAPONS.has(id):
		return 0
	return int(round(float(WEAPONS[id]["damage"]) * (1.0 + 0.25 * (weapon_level(id) - 1))))


func effective_weapon_damage() -> int:
	return weapon_damage(equipped_weapon)


func weapon_upgrade_cost(id: String) -> Dictionary:
	var lv := weapon_level(id)
	if lv >= 3:
		return {}
	return {"taring_babi": 2 * lv, "sisik_kadal": 1 * lv}


func upgrade_weapon(id: String) -> bool:
	if id not in unlocked_weapons:
		return false
	var lv := weapon_level(id)
	if lv >= 3:
		return false
	var cost := weapon_upgrade_cost(id)
	if not can_afford(cost):
		return false
	spend(cost)
	weapon_levels[id] = lv + 1
	save_game()
	return true


func equip_weapon(id: String) -> void:
	if id in unlocked_weapons:
		equipped_weapon = id
		save_game()


func pouch_cost() -> int:
	return 80 + pouch_level * 80


func upgrade_pouch() -> bool:
	if pouch_level >= 3 or money < pouch_cost():
		return false
	money -= pouch_cost()
	pouch_level += 1
	money_changed.emit()
	if pouch_level >= 3:
		unlock("pouch_max")
	save_game()
	return true


func upgrade_armor() -> bool:
	var cost := {"kulit_tebal": 2 + armor_level * 2}
	if armor_level >= 5 or not can_afford(cost):
		return false
	spend(cost)
	armor_level += 1
	if armor_level >= 5:
		unlock("armor_max")
	save_game()
	return true


# ------------------------------------------------------------ hasil buruan

func finish_hunt(success: bool) -> Dictionary:
	var q := quest_data()
	last_quest = active_quest
	var result := {
		"success": success,
		"quest_name": q.get("name", "Buruan"),
		"rewards": {},
		"money": 0,
	}
	if success and not q.is_empty():
		var rewards: Dictionary = q.get("reward", {}).duplicate()
		for id in rewards:
			add_material(id, rewards[id])
		var m: int = q.get("money", 0)
		money += m
		money_changed.emit()
		result["rewards"] = rewards
		result["money"] = m
		completed_quests[active_quest] = completed_quests.get(active_quest, 0) + 1
		unlock("first_hunt")
		if hunter_rank() >= 5:
			unlock("rank_5")
		save_game()
	hunt_result = result
	active_quest = ""
	return result


# ------------------------------------------------------------ feel / fx

var _hitstop_token := 0


func hitstop(duration := 0.06, time_scale := 0.05) -> void:
	_hitstop_token += 1
	var token := _hitstop_token
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	if token == _hitstop_token:
		Engine.time_scale = 1.0


# ------------------------------------------------------------ save / load

func save_game() -> void:
	var data := {
		"money": money,
		"materials": materials,
		"unlocked_weapons": unlocked_weapons,
		"equipped_weapon": equipped_weapon,
		"armor_level": armor_level,
		"pouch_level": pouch_level,
		"completed_quests": completed_quests,
		"achievements": achievements,
		"total_kills": total_kills,
		"kills_by_monster": kills_by_monster,
		"weapon_levels": weapon_levels,
		"sfx_volume": sfx_volume,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	money = int(parsed.get("money", 0))
	materials = _dict_int(parsed.get("materials", {}))
	unlocked_weapons = _str_array(parsed.get("unlocked_weapons", ["pedang_besar"]))
	equipped_weapon = str(parsed.get("equipped_weapon", "pedang_besar"))
	armor_level = int(parsed.get("armor_level", 0))
	pouch_level = int(parsed.get("pouch_level", 0))
	completed_quests = _dict_int(parsed.get("completed_quests", {}))
	achievements = _dict_int(parsed.get("achievements", {}))
	total_kills = int(parsed.get("total_kills", 0))
	kills_by_monster = _dict_int(parsed.get("kills_by_monster", {}))
	weapon_levels = _dict_int(parsed.get("weapon_levels", {}))
	sfx_volume = clampf(float(parsed.get("sfx_volume", 0.8)), 0.0, 1.0)


func _dict_int(d) -> Dictionary:
	var out := {}
	if typeof(d) == TYPE_DICTIONARY:
		for k in d:
			out[str(k)] = int(d[k])
	return out


func _str_array(a) -> Array:
	var out := []
	if typeof(a) == TYPE_ARRAY:
		for v in a:
			out.append(str(v))
	return out


# ------------------------------------------------------------ input map

func _setup_input() -> void:
	_add_keys("move_left", [KEY_A, KEY_LEFT])
	_add_keys("move_right", [KEY_D, KEY_RIGHT])
	_add_keys("move_up", [KEY_W, KEY_UP])
	_add_keys("move_down", [KEY_S, KEY_DOWN])
	_add_keys("attack", [KEY_J])
	_add_keys("dodge", [KEY_K, KEY_SPACE])
	_add_keys("interact", [KEY_E, KEY_F])
	_add_keys("item", [KEY_Q])
	_add_keys("trap", [KEY_T])
	_add_keys("bomb", [KEY_B])
	_add_keys("pause", [KEY_ESCAPE])
	_add_joy("attack", JOY_BUTTON_A)
	_add_joy("dodge", JOY_BUTTON_B)
	_add_joy("interact", JOY_BUTTON_X)
	_add_joy("item", JOY_BUTTON_Y)
	_add_joy("trap", JOY_BUTTON_LEFT_SHOULDER)
	_add_joy("bomb", JOY_BUTTON_RIGHT_SHOULDER)
	_add_joy("pause", JOY_BUTTON_START)


func _add_keys(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)


func _add_joy(action: StringName, button: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)
