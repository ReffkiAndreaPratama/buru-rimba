extends Node
## Smoke test end-to-end: jalankan arena, bunuh monster, lalu pemantau
## (smoke_watcher) memastikan alur hasil buruan berjalan tanpa merusak save.
## Jalankan: godot --headless --path . res://tools/smoke_test.tscn


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		GameState.active_quest = args[0]
	var world: Node = (load("res://scenes/hunt_world.tscn") as PackedScene).instantiate()
	add_child(world)
	await get_tree().create_timer(0.6).timeout

	var player := get_tree().get_first_node_in_group("player")
	var monster := get_tree().get_first_node_in_group("monsters")
	print("SMOKE: player=", player != null, " monster=", monster != null)
	if monster == null:
		print("SMOKE: FAIL - monster tidak spawn")
		get_tree().quit(1)
		return

	# uji jebakan
	var trap: Node2D = (load("res://scenes/fx/trap.tscn") as PackedScene).instantiate()
	trap.position = monster.global_position
	trap.set("arm_time", 0.0)
	world.add_child(trap)
	await get_tree().create_timer(0.4).timeout
	print("SMOKE: trapped=", monster.state == MonsterBase.State.TRAPPED)

	# uji bom
	var bomb: Node2D = (load("res://scenes/fx/bomb.tscn") as PackedScene).instantiate()
	bomb.position = monster.global_position
	world.add_child(bomb)
	var hp_before: int = monster.hp
	await get_tree().create_timer(1.5).timeout
	print("SMOKE: bomb_damage=", hp_before - monster.hp)

	# uji kelemahan elemen & bagian rusak (Babi Raksasa lemah Bara)
	var hp0: int = monster.hp
	monster.take_damage(20, Vector2.RIGHT, "api")
	print("SMOKE: weak_hit=", hp0 - monster.hp, " part_broken=", monster.part_broken)

	# pemantau ditempel ke root agar selamat dari pergantian scene
	var watcher: Node = (load("res://tools/smoke_watcher.gd") as Script).new()
	get_tree().root.add_child(watcher)

	monster.take_damage(99999, Vector2.RIGHT)
