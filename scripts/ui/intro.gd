extends Control
## Intro sinematik singkat (bukan file video, tapi animasi in-engine).
## Bisa dilewati dengan sentuhan / tombol apa pun.

var _done := false
var _skip := false


func _ready() -> void:
	_build()
	_play()


func _input(event: InputEvent) -> void:
	if _skip:
		return
	if event is InputEventKey and event.pressed:
		_skip = true
	elif event is InputEventMouseButton and event.pressed:
		_skip = true
	elif event is InputEventScreenTouch and event.pressed:
		_skip = true


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	center.add_child(vb)

	var line := Label.new()
	line.name = "Line"
	line.text = "Empat pemburu. Satu rimba."
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_theme_font_size_override("font_size", 26)
	line.add_theme_color_override("font_color", Color("d8e8c8"))
	line.modulate.a = 0.0
	vb.add_child(line)

	var logo := Label.new()
	logo.name = "Logo"
	logo.text = "BURU"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.add_theme_font_size_override("font_size", 150)
	logo.add_theme_color_override("font_color", Color("f6d04d"))
	logo.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	logo.add_theme_constant_override("outline_size", 16)
	logo.modulate.a = 0.0
	vb.add_child(logo)

	var sub := Label.new()
	sub.name = "Sub"
	sub.text = "PEMBURU RIMBA"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 30)
	sub.add_theme_color_override("font_color", Color("d8e8c8"))
	sub.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	sub.add_theme_constant_override("outline_size", 6)
	sub.modulate.a = 0.0
	vb.add_child(sub)

	var hint := Label.new()
	hint.text = "sentuh / tekan apa saja untuk melewati"
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.35))
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.offset_left = -220
	hint.offset_right = 220
	hint.offset_top = -40
	hint.offset_bottom = -14
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)


func _wait(t: float) -> void:
	var remaining := t
	while remaining > 0.0 and not _skip:
		await get_tree().create_timer(0.05).timeout
		remaining -= 0.05


func _fade(label: Label, to: float, dur: float) -> void:
	var tw := create_tween()
	tw.tween_property(label, "modulate:a", to, dur)


func _play() -> void:
	var line: Label = $CenterContainer/VBoxContainer/Line
	var logo: Label = $CenterContainer/VBoxContainer/Logo
	var sub: Label = $CenterContainer/VBoxContainer/Sub

	await _wait(0.5)
	if _skip:
		_finish()
		return
	_fade(line, 1.0, 0.5)
	await _wait(1.7)
	_fade(line, 0.0, 0.4)
	await _wait(0.5)
	if _skip:
		_finish()
		return

	await get_tree().process_frame
	logo.pivot_offset = logo.size * 0.5
	logo.scale = Vector2(1.8, 1.8)
	Audio.play("roar", 0.55)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(logo, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(logo, "modulate:a", 1.0, 0.2)
	await _wait(0.9)
	if _skip:
		_finish()
		return

	_fade(sub, 1.0, 0.5)
	Audio.play("complete", 0.8)
	await _wait(1.5)
	if _skip:
		_finish()
		return
	_fade(sub, 0.0, 0.4)
	_fade(logo, 0.0, 0.4)
	await _wait(0.6)
	_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	get_tree().change_scene_to_file("res://scenes/village.tscn")
