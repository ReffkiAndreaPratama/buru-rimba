extends Area2D
## Proyektil generik: panah pemain dan serangan jarak jauh monster.

var direction := Vector2.RIGHT
var speed := 520.0
var damage := 10
var team := "enemy" # "enemy" = menyerang monster, "player" = menyerang pemain
var lifetime := 1.6


func _ready() -> void:
	collision_layer = 0
	collision_mask = 4 if team == "enemy" else 2
	body_entered.connect(_on_body)
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body(body: Node2D) -> void:
	if team == "enemy" and body.has_method("take_damage"):
		body.call("take_damage", damage, direction)
		queue_free()
	elif team == "player" and body.has_method("take_hit"):
		body.call("take_hit", damage, global_position)
		queue_free()
