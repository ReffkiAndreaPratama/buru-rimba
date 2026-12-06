class_name Interactable
extends Area2D
## Titik interaksi dunia (papan quest, pandai besi, tanaman panen, dll).

signal interacted(player: Node)

@export var prompt := "Interaksi"


func _ready() -> void:
	add_to_group("interactables")
	collision_layer = 32
	collision_mask = 0
	monitoring = false
	monitorable = true


func interact(player: Node) -> void:
	interacted.emit(player)
