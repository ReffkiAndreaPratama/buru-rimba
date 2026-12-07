extends Node
## Uji UI desa: buka panel quest & pandai besi, lalu tutup.
## Jalankan: godot --headless --path . res://tools/ui_test.tscn

func _ready() -> void:
	var had := FileAccess.file_exists(GameState.SAVE_PATH)
	var backup := FileAccess.get_file_as_string(GameState.SAVE_PATH) if had else ""

	GameState.materials["taring_babi"] = GameState.materials.get("taring_babi", 0) + 10
	GameState.materials["sisik_kadal"] = GameState.materials.get("sisik_kadal", 0) + 10
	var village: Node = (load("res://scenes/village.tscn") as PackedScene).instantiate()
	add_child(village)
	await get_tree().create_timer(0.6).timeout

	village.call("_open_quest_panel")
	await get_tree().create_timer(0.2).timeout
	print("UI_TEST: panel quest dibuka")

	village.call("_open_craft_panel")
	await get_tree().create_timer(0.2).timeout
	print("UI_TEST: panel craft dibuka")

	var crafted := GameState.craft_weapon("pedang_perisai")
	print("UI_TEST: craft pedang_perisai=", crafted)
	print("UI_TEST: achievements=", GameState.achievement_count())
	var lv_before := GameState.weapon_level("pedang_perisai")
	var upgraded := GameState.upgrade_weapon("pedang_perisai")
	print("UI_TEST: upgrade ", lv_before, "->", GameState.weapon_level("pedang_perisai"), " dmg=", GameState.weapon_damage("pedang_perisai"), " ok=", upgraded)
	var equipped := GameState.equipped_weapon
	GameState.equip_weapon("pedang_perisai")
	print("UI_TEST: equip ", equipped, " -> ", GameState.equipped_weapon)

	village.call("_close_panel")
	await get_tree().create_timer(0.2).timeout
	print("UI_TEST: panel ditutup")

	village.call("_open_villager_dialog")
	await get_tree().create_timer(0.2).timeout
	village.call("_close_panel")
	print("UI_TEST: dialog warga OK")

	if had:
		var f := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
		if f:
			f.store_string(backup)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.SAVE_PATH))
	print("UI_TEST: PASS")
	get_tree().quit(0)
