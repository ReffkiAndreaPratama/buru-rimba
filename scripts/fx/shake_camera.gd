extends Camera2D
## Kamera pemain dengan screen shake sederhana.

var _shake := 0.0


func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func _process(delta: float) -> void:
	if _shake > 0.2:
		offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake
		_shake = lerpf(_shake, 0.0, delta * 10.0)
	else:
		offset = Vector2.ZERO
		_shake = 0.0
