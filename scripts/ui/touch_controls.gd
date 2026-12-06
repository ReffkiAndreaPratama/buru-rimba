class_name TouchControls
extends Control
## Joystick virtual (kiri) + tombol aksi (kanan). Mendukung multi-touch,
## jadi pemain bisa bergerak sambil menyerang.

signal move_changed(dir: Vector2)
signal attack_pressed
signal dodge_pressed
signal item_pressed
signal interact_pressed
signal trap_pressed
signal bomb_pressed

const JOY_RADIUS := 110.0
const KNOB_RADIUS := 44.0
const BUTTONS := [
	{"key": "attack", "radius": 62.0, "icon": 0},
	{"key": "dodge", "radius": 46.0, "icon": 1},
	{"key": "interact", "radius": 40.0, "icon": 3},
	{"key": "item", "radius": 40.0, "icon": 2},
	{"key": "trap", "radius": 32.0, "icon": 10},
	{"key": "bomb", "radius": 32.0, "icon": 9},
]

var _joy_id := -1
var _joy_center := Vector2.ZERO
var _knob := Vector2.ZERO
var _pressed := {}
var _icons: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icons = load("res://assets/sprites/icons.png")
	for b in BUTTONS:
		_pressed[b["key"]] = []
	resized.connect(queue_redraw)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < size.x * 0.5 and _joy_id == -1:
				_joy_id = event.index
				_joy_center = event.position
				_knob = event.position
				queue_redraw()
			else:
				var key := _button_at(event.position)
				if key != "":
					var list: Array = _pressed[key]
					if list.is_empty():
						_fire(key)
					list.append(event.index)
					queue_redraw()
		else:
			if event.index == _joy_id:
				_joy_id = -1
				move_changed.emit(Vector2.ZERO)
			for key in _pressed:
				(_pressed[key] as Array).erase(event.index)
			queue_redraw()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index != _joy_id:
			return
		var v: Vector2 = drag.position - _joy_center
		if v.length() > JOY_RADIUS:
			_joy_center = drag.position - v.normalized() * JOY_RADIUS
			v = v.normalized() * JOY_RADIUS
		_knob = _joy_center + v
		var out: Vector2 = v / JOY_RADIUS
		if out.length() < 0.18:
			out = Vector2.ZERO
		move_changed.emit(out)
		queue_redraw()


func reset() -> void:
	_joy_id = -1
	_joy_center = Vector2.ZERO
	_knob = Vector2.ZERO
	for key in _pressed:
		(_pressed[key] as Array).clear()
	move_changed.emit(Vector2.ZERO)
	queue_redraw()


func _fire(key: String) -> void:
	match key:
		"attack":
			attack_pressed.emit()
		"dodge":
			dodge_pressed.emit()
		"interact":
			interact_pressed.emit()
		"item":
			item_pressed.emit()
		"trap":
			trap_pressed.emit()
		"bomb":
			bomb_pressed.emit()


func _button_at(p: Vector2) -> String:
	for b in BUTTONS:
		if p.distance_to(_btn_pos(b["key"])) <= float(b["radius"]) + 18.0:
			return b["key"]
	return ""


func _btn_pos(key: String) -> Vector2:
	match key:
		"attack":
			return Vector2(size.x - 150, size.y - 150)
		"dodge":
			return Vector2(size.x - 300, size.y - 135)
		"interact":
			return Vector2(size.x - 155, size.y - 305)
		"item":
			return Vector2(size.x - 305, size.y - 285)
		"trap":
			return Vector2(size.x - 70, size.y - 320)
		"bomb":
			return Vector2(size.x - 70, size.y - 410)
	return Vector2.ZERO


func _draw() -> void:
	var base := _joy_center if _joy_id != -1 else Vector2(180, size.y - 180)
	draw_circle(base, JOY_RADIUS, Color(1, 1, 1, 0.05))
	draw_arc(base, JOY_RADIUS, 0.0, TAU, 40, Color(1, 1, 1, 0.18), 3.0)
	if _joy_id != -1:
		draw_circle(_knob, KNOB_RADIUS, Color(1, 1, 1, 0.25))
	for b in BUTTONS:
		var key: String = b["key"]
		var r: float = b["radius"]
		var c := _btn_pos(key)
		var pressed: bool = not (_pressed[key] as Array).is_empty()
		draw_circle(c, r, Color(1, 1, 1, 0.28 if pressed else 0.12))
		draw_arc(c, r, 0.0, TAU, 36, Color(1, 1, 1, 0.45 if pressed else 0.28), 3.0)
		var icon: int = b["icon"]
		var s := r * 1.1
		draw_texture_rect_region(_icons, Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s)), Rect2(icon * 12, 0, 12, 12))
