class_name MonsterBase
extends CharacterBody2D
## AI monster generik: roam → kejar → telegraph → serang → recover,
## plus stagger, enrage, dan kematian. Diwariskan lewat override di scene.

signal died(monster: MonsterBase)

const SPARK_TEX := preload("res://assets/sprites/spark.png")

@export var display_name := "Monster"
@export var max_health := 120
@export var speed := 75.0
@export var charge_speed := 260.0
@export var detection_range := 320.0
@export var attack_range := 64.0
@export var windup_time := 0.55
@export var recover_time := 0.8
@export var attack_damage := 12
@export var material_drops: Array = ["daging"]
@export var drop_count := 2
@export var shoots_projectiles := false
@export var weakness := ""
@export var part_material := ""
@export var monster_id := ""

enum State { IDLE, ROAM, CHASE, WINDUP, ATTACK, RECOVER, STAGGER, TRAPPED, DEAD }

var state := State.IDLE
var hp := 0
var player: Node2D = null
var enraged := false
var part_broken := false

var _t := 0.0
var _state_time := 0.0
var _stagger_buildup := 0.0
var _stagger_threshold := 70.0
var _roam_target := Vector2.ZERO
var _home := Vector2.ZERO
var _last_dir := Vector2.DOWN
var _hit_this_attack := false
var _base_modulate := Color.WHITE
var _attack_counter := 0
var _trapped_duration := 3.0

@onready var sprite: Sprite2D = $Sprite
@onready var hitbox: Area2D = $AttackHitbox


func _ready() -> void:
	hp = max_health
	_home = global_position
	_roam_target = _home
	add_to_group("monsters")
	player = get_tree().get_first_node_in_group("player")
	hitbox.body_entered.connect(_on_attack_body)


func _physics_process(delta: float) -> void:
	_state_time += delta
	_t += delta
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")

	match state:
		State.IDLE:
			_do_idle()
		State.ROAM:
			_do_roam()
		State.CHASE:
			_do_chase()
		State.WINDUP:
			_do_windup()
		State.ATTACK:
			_do_attack(delta)
		State.RECOVER:
			_do_recover()
		State.STAGGER:
			_do_stagger(delta)
		State.TRAPPED:
			_do_trapped()
		State.DEAD:
			velocity = Vector2.ZERO

	move_and_slide()
	sprite.flip_h = _last_dir.x < -0.1
	_animate()


# ---------------------------------------------------------------- state machine

func _set_state(s: State) -> void:
	state = s
	_state_time = 0.0


func _distance_to_player() -> float:
	if player == null or not is_instance_valid(player):
		return INF
	return global_position.distance_to(player.global_position)


func _do_idle() -> void:
	velocity = Vector2.ZERO
	sprite.frame = 0
	if _distance_to_player() < detection_range:
		_notice()
	elif _state_time > 1.8:
		_roam_target = _home + Vector2(randf_range(-140, 140), randf_range(-110, 110))
		_set_state(State.ROAM)


func _do_roam() -> void:
	sprite.frame = 1 + int(_t * 7.0) % 2
	var to := _roam_target - global_position
	if to.length() < 12.0 or _state_time > 4.0:
		_set_state(State.IDLE)
		return
	velocity = to.normalized() * speed * 0.45
	_last_dir = to.normalized()
	if _distance_to_player() < detection_range:
		_notice()


func _notice() -> void:
	_set_state(State.CHASE)
	Audio.play("roar", 1.5)


func _do_chase() -> void:
	if player == null or not is_instance_valid(player):
		_set_state(State.ROAM)
		return
	var to := player.global_position - global_position
	if to.length() > detection_range * 1.8:
		_set_state(State.ROAM)
		return
	if to.length() < attack_range:
		_start_windup(to.normalized())
		return
	sprite.frame = 1 + int(_t * 9.0) % 2
	velocity = to.normalized() * speed
	_last_dir = to.normalized()


func _start_windup(dir: Vector2) -> void:
	_set_state(State.WINDUP)
	velocity = Vector2.ZERO
	_last_dir = dir
	_hit_this_attack = false
	sprite.modulate = Color(1.0, 0.55, 0.55) if not enraged else Color(1.0, 0.4, 0.4)
	Audio.play("roar", 1.3)


func _do_windup() -> void:
	velocity = Vector2.ZERO
	sprite.frame = 3
	hitbox.position = _last_dir * 26.0
	if _state_time >= windup_time:
		sprite.modulate = _base_modulate
		if shoots_projectiles and _attack_counter % 2 == 1 and _distance_to_player() > 120.0:
			_fire_spread()
			_set_state(State.RECOVER)
		else:
			_set_state(State.ATTACK)
			velocity = _last_dir * charge_speed
		_attack_counter += 1


func _do_attack(delta: float) -> void:
	sprite.frame = 4
	hitbox.position = _last_dir * 30.0
	velocity = velocity.move_toward(Vector2.ZERO, 520.0 * delta)
	if _state_time >= 0.45:
		_set_state(State.RECOVER)


func _do_recover() -> void:
	velocity = Vector2.ZERO
	sprite.frame = 0
	if _state_time >= recover_time:
		if _distance_to_player() < detection_range:
			_set_state(State.CHASE)
		else:
			_set_state(State.ROAM)


func _do_stagger(delta: float) -> void:
	sprite.frame = 5
	velocity = velocity.move_toward(Vector2.ZERO, 500.0 * delta)
	if _state_time >= 0.7:
		_set_state(State.CHASE)


func _do_trapped() -> void:
	sprite.frame = 5
	velocity = Vector2.ZERO
	if _state_time >= _trapped_duration:
		_set_state(State.CHASE)


func get_trapped(duration: float) -> void:
	if state == State.DEAD:
		return
	_trapped_duration = duration
	_set_state(State.TRAPPED)


func _animate() -> void:
	if state == State.DEAD:
		return
	if state == State.WINDUP:
		sprite.offset = Vector2(randf_range(-2.0, 2.0), randf_range(-1.0, 1.0)) * 2.0
	else:
		sprite.offset = Vector2(0.0, sin(_t * 5.0) * 1.0)


# ---------------------------------------------------------------- serangan

func _on_attack_body(body: Node2D) -> void:
	if state != State.ATTACK or _hit_this_attack:
		return
	if body.has_method("take_hit"):
		_hit_this_attack = true
		body.call("take_hit", attack_damage, global_position)


func _fire_spread() -> void:
	if player == null or not is_instance_valid(player):
		return
	var dir := (player.global_position - global_position).normalized()
	for i in 3:
		var angle := (i - 1) * 0.28
		var proj: Node2D = (load("res://scenes/fx/projectile.tscn") as PackedScene).instantiate()
		proj.position = global_position + dir.rotated(angle) * 34.0
		proj.set("direction", dir.rotated(angle))
		proj.set("speed", 300.0)
		proj.set("damage", attack_damage)
		proj.set("team", "player")
		proj.set("lifetime", 2.2)
		var spr := proj.get_node("Sprite") as Sprite2D
		spr.texture = load("res://assets/sprites/spike.png")
		spr.rotation = -PI * 0.5
		get_parent().add_child(proj)
	Audio.play("swing", 0.7)


# ---------------------------------------------------------------- damage masuk

func take_damage(amount: int, from_dir: Vector2, element := "") -> void:
	if state == State.DEAD:
		return
	var weak := element != "" and element == weakness
	var dmg := int(round(amount * (1.35 if weak else 1.0)))
	hp = maxi(0, hp - dmg)
	_stagger_buildup += dmg
	_spawn_damage_number(dmg, weak)
	_spawn_hit_spark(from_dir)
	_flash()
	velocity += from_dir.normalized() * 160.0
	if not part_broken and hp > 0 and hp <= max_health * 0.5:
		_break_part()
	if hp <= 0:
		_die()
		return
	if _stagger_buildup >= _stagger_threshold and state != State.TRAPPED:
		_stagger_buildup = 0.0
		_set_state(State.STAGGER)
		Audio.play("hit_heavy", 0.8)
	elif not enraged and hp <= max_health * 0.4:
		_enrage()
	elif state in [State.IDLE, State.ROAM, State.CHASE]:
		_set_state(State.CHASE)


func _spawn_hit_spark(dir: Vector2) -> void:
	for i in 4:
		var s := Sprite2D.new()
		s.texture = SPARK_TEX
		s.scale = Vector2(2, 2)
		s.global_position = global_position + Vector2(randf_range(-8, 8), randf_range(-10, 4))
		s.z_index = 6
		get_parent().add_child(s)
		var v := dir.normalized().rotated(randf_range(-0.8, 0.8)) * randf_range(70.0, 150.0)
		var tw := s.create_tween()
		tw.set_parallel(true)
		tw.tween_property(s, "global_position", s.global_position + v * 0.2, 0.18)
		tw.tween_property(s, "modulate:a", 0.0, 0.18)
		tw.set_parallel(false)
		tw.tween_callback(s.queue_free)


func _flash() -> void:
	sprite.modulate = Color(2.5, 2.5, 2.5)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", _base_modulate, 0.12)


func _spawn_damage_number(amount: int, weak := false) -> void:
	var label := Label.new()
	label.text = (str(amount) + "!") if weak else str(amount)
	label.add_theme_font_size_override("font_size", 30 if weak else 26)
	label.add_theme_color_override("font_color", Color("ff9d3d") if weak else Color("ffd94d"))
	label.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	label.add_theme_constant_override("outline_size", 6)
	label.z_index = 10
	label.global_position = global_position + Vector2(randf_range(-16, 10), -36)
	get_parent().add_child(label)
	var tw := label.create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "global_position:y", label.global_position.y - 42.0, 0.45)
	tw.tween_property(label, "modulate:a", 0.0, 0.45).set_delay(0.12)
	tw.set_parallel(false)
	tw.tween_callback(label.queue_free)


func _break_part() -> void:
	part_broken = true
	Audio.play("hit_heavy", 0.6)
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(6.0)
	sprite.self_modulate = Color(0.92, 0.82, 0.78)
	var label := Label.new()
	label.text = "BAGIAN RUSAK!"
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color("f6a04d"))
	label.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	label.add_theme_constant_override("outline_size", 5)
	label.z_index = 10
	label.global_position = global_position + Vector2(-70, -52)
	get_parent().add_child(label)
	var tw := label.create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "global_position:y", label.global_position.y - 30.0, 0.6)
	tw.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.3)
	tw.set_parallel(false)
	tw.tween_callback(label.queue_free)


func _enrage() -> void:
	enraged = true
	speed *= 1.25
	charge_speed *= 1.15
	_stagger_threshold *= 1.25
	_base_modulate = Color(1.0, 0.72, 0.72)
	sprite.modulate = _base_modulate
	Audio.play("roar", 0.8)
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(5.0)


func _die() -> void:
	_set_state(State.DEAD)
	hitbox.set_deferred("monitoring", false)
	sprite.frame = 6
	Audio.play("death", 0.7)
	died.emit(self)
	var tw := create_tween()
	tw.tween_interval(0.7)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.8)
	tw.tween_callback(queue_free)
