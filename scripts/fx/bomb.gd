extends Node2D
## Bom: menyala sebentar lalu meledak, memberi damage area ke monster.

var fuse := 1.2
var damage := 45
var radius := 95.0
var _exploded := false

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	var tw := create_tween().set_loops(3)
	tw.tween_property(sprite, "modulate", Color(2.0, 0.6, 0.5), 0.18)
	tw.tween_property(sprite, "modulate", Color.WHITE, 0.18)


func _physics_process(delta: float) -> void:
	if _exploded:
		return
	fuse -= delta
	if fuse <= 0.0:
		_explode()


func _explode() -> void:
	_exploded = true
	Audio.play("hit_heavy", 0.7)
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(9.0)
	for m in get_tree().get_nodes_in_group("monsters"):
		if is_instance_valid(m) and m.global_position.distance_to(global_position) <= radius:
			var dir: Vector2 = (m.global_position - global_position).normalized()
			m.call("take_damage", damage, dir)
	_spawn_burst()
	queue_free()


func _spawn_burst() -> void:
	var tex: Texture2D = load("res://assets/sprites/spark.png")
	for i in 10:
		var s := Sprite2D.new()
		s.texture = tex
		s.scale = Vector2(2.5, 2.5)
		s.modulate = Color("f6a04d") if i % 2 == 0 else Color("f6d04d")
		s.global_position = global_position + Vector2(randf_range(-10, 10), randf_range(-10, 10))
		s.z_index = 8
		get_parent().add_child(s)
		var v := Vector2.RIGHT.rotated(randf() * TAU) * randf_range(80, 190)
		var tw := s.create_tween()
		tw.set_parallel(true)
		tw.tween_property(s, "global_position", s.global_position + v * 0.3, 0.35)
		tw.tween_property(s, "modulate:a", 0.0, 0.35)
		tw.set_parallel(false)
		tw.tween_callback(s.queue_free)
