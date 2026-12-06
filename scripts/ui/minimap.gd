class_name Minimap
extends Control
## Peta kecil arena: posisi pemain, monster, dan kemah.

var player: Node2D = null
var monster: Node2D = null
var arena_size := Vector2(2400, 1632)
var camp := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _to_map(world: Vector2) -> Vector2:
	var inner := Rect2(Vector2(5, 5), size - Vector2(10, 10))
	return inner.position + (world / arena_size) * inner.size


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.08, 0.05, 0.8))
	draw_rect(Rect2(Vector2.ZERO, size), Color("4f9e4a"), false, 2.0)
	if camp != Vector2.ZERO:
		draw_circle(_to_map(camp), 4.0, Color("63c74d"))
	if monster and is_instance_valid(monster):
		draw_circle(_to_map(monster.global_position), 5.0, Color("e43b44"))
	if player and is_instance_valid(player):
		draw_circle(_to_map(player.global_position), 4.0, Color.WHITE)
