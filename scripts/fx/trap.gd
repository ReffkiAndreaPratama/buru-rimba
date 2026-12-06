extends Area2D
## Jebakan: menjerat monster yang melewatinya selama beberapa detik.

var arm_time := 0.4
var trap_duration := 3.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 4
	body_entered.connect(_on_body)


func _physics_process(delta: float) -> void:
	arm_time -= delta


func _on_body(body: Node2D) -> void:
	if arm_time > 0.0:
		return
	if body.has_method("get_trapped"):
		body.call("get_trapped", trap_duration)
		Audio.play("hit_metal", 1.1)
		queue_free()
