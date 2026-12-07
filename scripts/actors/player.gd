class_name Player
extends CharacterBody2D
## Pemburu yang dikendalikan pemain: gerak 8 arah, combo serangan,
## dodge ber-i-frame, stamina, dan interaksi dengan objek dunia.

signal health_changed(hp: int, max_hp: int)
signal stamina_changed(st: float, max_st: float)
signal potions_changed(count: int)
signal traps_changed(count: int)
signal bombs_changed(count: int)
signal prompt_changed(text: String)
signal died

const SPEED := 175.0
const DODGE_SPEED := 430.0
const DODGE_TIME := 0.20
const DODGE_COOLDOWN := 0.30
const STAMINA_MAX := 100.0
const STAMINA_REGEN := 22.0
const STAMINA_DELAY := 0.7
const DODGE_COST := 25.0
const ATTACK_COST := 8.0
const WALK_FPS := 9.0

enum State { FREE, ATTACK, DODGE, HURT, DEAD }

var state := State.FREE
var max_hp := 100
var hp := 100
var stamina := STAMINA_MAX
var facing := Vector2.DOWN
var touch_dir := Vector2.ZERO
var invulnerable := false
var potions := 3
var traps := 1
var bombs := 1
var input_locked := false

var _weapon: Dictionary
var _ranged := false
var _state_time := 0.0
var _walk_time := 0.0
var _combo := 0
var _combo_window := 0.0
var _stamina_delay := 0.0
var _dodge_cd := 0.0
var _dodge_dir := Vector2.ZERO
var _attack_hits: Array = []
var _afterimage_time := 0.0
var _step_timer := 0.0
var _nearest_interactable: Interactable = null

@onready var sprite: Sprite2D = $Sprite
@onready var hitbox: Area2D = $WeaponHitbox
@onready var hitbox_shape: CollisionShape2D = $WeaponHitbox/CollisionShape2D
@onready var interact_area: Area2D = $InteractArea


func _ready() -> void:
	add_to_group("player")
	_weapon = GameState.weapon_data()
	_ranged = str(_weapon.get("type", "melee")) == "ranged"
	max_hp = GameState.max_health()
	hp = max_hp
	potions = 3 + GameState.pouch_level
	var shape := CircleShape2D.new()
	shape.radius = _weapon["reach"] * 0.45
	hitbox_shape.shape = shape
	health_changed.emit(hp, max_hp)
	stamina_changed.emit(stamina, STAMINA_MAX)
	potions_changed.emit(potions)
	traps_changed.emit(traps)
	bombs_changed.emit(bombs)


func _physics_process(delta: float) -> void:
	_state_time += delta
	_dodge_cd = maxf(0.0, _dodge_cd - delta)
	_combo_window = maxf(0.0, _combo_window - delta)

	if _stamina_delay > 0.0:
		_stamina_delay -= delta
	else:
		var regen := STAMINA_REGEN * (1.25 if GameState.armor_level >= 3 else 1.0)
		stamina = minf(STAMINA_MAX, stamina + regen * delta)
		stamina_changed.emit(stamina, STAMINA_MAX)

	match state:
		State.FREE:
			_process_free(delta)
		State.ATTACK:
			_process_attack(delta)
		State.DODGE:
			_process_dodge(delta)
		State.HURT:
			velocity = velocity.move_toward(Vector2.ZERO, 900.0 * delta)
		State.DEAD:
			velocity = Vector2.ZERO
	move_and_slide()


# ---------------------------------------------------------------- state: bebas

func _process_free(delta: float) -> void:
	var dir := _read_move()
	if input_locked:
		dir = Vector2.ZERO
	if dir != Vector2.ZERO:
		velocity = dir * SPEED
		facing = dir.normalized()
		_walk_time += delta
		sprite.frame = 1 + int(_walk_time * WALK_FPS) % 3
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = 0.33
			Audio.play("step_%d" % (randi() % 4), randf_range(0.9, 1.1))
	else:
		velocity = Vector2.ZERO
		_walk_time = 0.0
		sprite.frame = 0
	sprite.flip_h = facing.x < -0.1

	_update_interactable()

	if input_locked:
		return

	if Input.is_action_just_pressed("attack"):
		_start_attack()
	elif Input.is_action_just_pressed("dodge"):
		_start_dodge(dir)
	elif Input.is_action_just_pressed("item"):
		use_potion()
	elif Input.is_action_just_pressed("trap"):
		use_trap()
	elif Input.is_action_just_pressed("bomb"):
		use_bomb()
	elif Input.is_action_just_pressed("interact") and _nearest_interactable:
		_nearest_interactable.interact(self)


func _read_move() -> Vector2:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	v += touch_dir
	if v.length() > 1.0:
		v = v.normalized()
	return v


# ---------------------------------------------------------------- state: serang

func _start_attack() -> void:
	if stamina < ATTACK_COST:
		return
	stamina -= ATTACK_COST
	_stamina_delay = STAMINA_DELAY
	state = State.ATTACK
	_state_time = 0.0
	var combo_max: int = _weapon["combo"]
	if _combo_window > 0.0:
		_combo = (_combo % combo_max) + 1
	else:
		_combo = 1
	_combo_window = 0.0
	_attack_hits.clear()
	sprite.frame = 4 if _combo % 2 == 1 else 5
	sprite.flip_h = facing.x < -0.1
	if _ranged:
		_shoot_arrow()
		Audio.play("swing")
	else:
		hitbox.position = facing * (_weapon["reach"] * 0.55 + 10.0)
		Audio.play("slash", randf_range(0.9, 1.1))
	velocity = facing * 70.0


func _shoot_arrow() -> void:
	var proj: Node2D = (load("res://scenes/fx/projectile.tscn") as PackedScene).instantiate()
	proj.position = global_position + facing * 22.0
	proj.set("direction", facing)
	proj.set("speed", 540.0)
	proj.set("damage", int(round(float(GameState.effective_weapon_damage()) * (1.0 + GameState.armor_level * 0.04))))
	proj.set("team", "enemy")
	get_parent().add_child(proj)


func _process_attack(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, 700.0 * delta)
	var swing: float = _weapon["swing"]
	var windup := swing * 0.28
	var active := swing * 0.30
	if not _ranged and _state_time >= windup and _state_time <= windup + active:
		_check_hits()
	if _state_time >= swing:
		state = State.FREE
		_combo_window = 0.45
		sprite.frame = 0


func _check_hits() -> void:
	for body in hitbox.get_overlapping_bodies():
		if body in _attack_hits or not body.has_method("take_damage"):
			continue
		_attack_hits.append(body)
		var dmg := int(round(float(GameState.effective_weapon_damage()) * (1.0 + GameState.armor_level * 0.04)))
		body.call("take_damage", dmg, facing, _weapon.get("element", ""))
		GameState.hitstop(0.055)
		var cam := get_viewport().get_camera_2d()
		if cam and cam.has_method("shake"):
			cam.shake(4.0)
		Audio.play("hit_heavy" if _weapon["damage"] >= 30 else "hit")


# ---------------------------------------------------------------- state: dodge

func _start_dodge(dir: Vector2) -> void:
	if _dodge_cd > 0.0 or stamina < DODGE_COST:
		return
	stamina -= DODGE_COST
	_stamina_delay = STAMINA_DELAY
	var cd_mult := 0.7 if GameState.armor_level >= 5 else 1.0
	_dodge_cd = DODGE_TIME + DODGE_COOLDOWN * cd_mult
	_dodge_dir = dir.normalized() if dir != Vector2.ZERO else facing
	facing = _dodge_dir
	state = State.DODGE
	_state_time = 0.0
	invulnerable = true
	_afterimage_time = 0.0
	Audio.play("dodge")


func _process_dodge(delta: float) -> void:
	var t := clampf(_state_time / DODGE_TIME, 0.0, 1.0)
	velocity = _dodge_dir * DODGE_SPEED * (1.0 - t * 0.4)
	sprite.modulate.a = 0.55
	_afterimage_time -= delta
	if _afterimage_time <= 0.0:
		_afterimage_time = 0.05
		_spawn_afterimage()
	if _state_time >= DODGE_TIME:
		invulnerable = false
		sprite.modulate.a = 1.0
		state = State.FREE


func _spawn_afterimage() -> void:
	if get_parent() == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = sprite.texture
	ghost.hframes = sprite.hframes
	ghost.frame = sprite.frame
	ghost.flip_h = sprite.flip_h
	ghost.scale = sprite.scale
	ghost.global_position = global_position
	ghost.modulate = Color(0.45, 0.9, 1.0, 0.45)
	ghost.z_index = 1
	get_parent().add_child(ghost)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.22)
	tw.tween_callback(ghost.queue_free)


# ---------------------------------------------------------------- menerima damage

func take_hit(amount: int, from_position: Vector2) -> void:
	if invulnerable or state == State.DEAD:
		return
	hp = maxi(0, hp - amount)
	health_changed.emit(hp, max_hp)
	Audio.play("hurt")
	invulnerable = true
	state = State.HURT
	_state_time = 0.0
	var away := global_position - from_position
	velocity = away.normalized() * 280.0 if away != Vector2.ZERO else Vector2.DOWN * 280.0
	sprite.modulate = Color(1.0, 0.35, 0.35)
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(7.0)
	await get_tree().create_timer(0.18).timeout
	sprite.modulate = Color.WHITE
	if hp <= 0:
		_die()
	else:
		state = State.FREE
	await get_tree().create_timer(0.55).timeout
	if state != State.DEAD:
		invulnerable = false


func _die() -> void:
	state = State.DEAD
	sprite.frame = 7
	velocity = Vector2.ZERO
	Audio.play("death")
	died.emit()


# ---------------------------------------------------------------- item

func use_potion() -> void:
	if potions <= 0 or state == State.DEAD:
		return
	if hp >= max_hp:
		return
	potions -= 1
	hp = mini(max_hp, hp + 40)
	health_changed.emit(hp, max_hp)
	potions_changed.emit(potions)
	Audio.play("heal")
	sprite.modulate = Color(0.65, 1.0, 0.65)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color.WHITE, 0.35)


func use_trap() -> void:
	if traps <= 0 or state == State.DEAD:
		return
	traps -= 1
	traps_changed.emit(traps)
	var trap: Node2D = (load("res://scenes/fx/trap.tscn") as PackedScene).instantiate()
	trap.position = global_position
	get_parent().add_child(trap)
	Audio.play("hit_metal", 1.3)


func use_bomb() -> void:
	if bombs <= 0 or state == State.DEAD:
		return
	bombs -= 1
	bombs_changed.emit(bombs)
	var bomb: Node2D = (load("res://scenes/fx/bomb.tscn") as PackedScene).instantiate()
	bomb.position = global_position + facing * 46.0
	get_parent().add_child(bomb)
	Audio.play("ui", 0.7)


# ---------------------------------------------------------------- interaksi

func _update_interactable() -> void:
	var best: Interactable = null
	var best_d := INF
	for area in interact_area.get_overlapping_areas():
		var it := area as Interactable
		if it == null:
			continue
		var d := global_position.distance_squared_to(it.global_position)
		if d < best_d:
			best_d = d
			best = it
	if best != _nearest_interactable:
		_nearest_interactable = best
		prompt_changed.emit(best.prompt if best else "")


func refresh_prompt() -> void:
	prompt_changed.emit(_nearest_interactable.prompt if _nearest_interactable else "")


# ---------------------------------------------------------------- kontrol sentuh

func set_touch_dir(v: Vector2) -> void:
	touch_dir = v


func touch_attack() -> void:
	if state == State.FREE:
		_start_attack()


func touch_dodge() -> void:
	if state == State.FREE:
		_start_dodge(_read_move())


func touch_item() -> void:
	use_potion()


func touch_trap() -> void:
	use_trap()


func touch_bomb() -> void:
	use_bomb()


func touch_interact() -> void:
	if _nearest_interactable:
		_nearest_interactable.interact(self)


# ---------------------------------------------------------------- kamera

func set_camera_limits(rect: Rect2) -> void:
	var cam: Camera2D = $Camera2D
	cam.limit_left = int(rect.position.x)
	cam.limit_top = int(rect.position.y)
	cam.limit_right = int(rect.end.x)
	cam.limit_bottom = int(rect.end.y)
