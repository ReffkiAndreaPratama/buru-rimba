extends Node
## QA visual: buka sebuah layar, tangkap screenshot ke res://shots/, lalu keluar.
## Jalankan (butuh display, bukan headless):
##   godot --path . res://tools/shot.tscn -- <title|village|hunt|combat|results>

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var target := args[0] if args.size() > 0 else "hunt"
	var scene_path := "res://scenes/title.tscn"
	match target:
		"village":
			scene_path = "res://scenes/village.tscn"
		"village_panel":
			scene_path = "res://scenes/village.tscn"
		"achievements":
			scene_path = "res://scenes/title.tscn"
		"pause":
			scene_path = "res://scenes/hunt_world.tscn"
		"hunt", "combat":
			scene_path = "res://scenes/hunt_world.tscn"
		"results":
			GameState.hunt_result = {
				"success": true,
				"quest_name": "Babi Ngamuk di Ladang",
				"rewards": {"taring_babi": 2, "daging": 3},
				"money": 50,
			}
			scene_path = "res://scenes/results.tscn"

	var scene: Node = (load(scene_path) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(1.0).timeout

	if target == "village_panel":
		scene.call("_open_quest_panel")
		await get_tree().create_timer(0.3).timeout
	if target == "achievements":
		GameState.unlock("kill_boar")
		GameState.unlock("first_craft")
		scene.call("_open_achievements")
		await get_tree().create_timer(0.3).timeout
	if target == "pause":
		var hud: Node = scene.get_node("HUD")
		hud.call("_toggle_pause")
		await get_tree().create_timer(0.3).timeout

	if target == "combat":
		var player := get_tree().get_first_node_in_group("player")
		var monster := get_tree().get_first_node_in_group("monsters")
		if player and monster:
			monster.global_position = player.global_position + Vector2(80, -12)
			await get_tree().create_timer(0.4).timeout
			player.touch_attack()

	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	img.save_png("res://shots/%s.png" % target)
	if target == "hunt" or target == "combat":
		var crop := img.get_region(Rect2i(0, 0, 720, 160))
		crop.resize(1440, 320, Image.INTERPOLATE_NEAREST)
		crop.save_png("res://shots/%s_hud.png" % target)
	print("SHOT saved: ", target)
	get_tree().quit()
