extends Node
## Bagian pemantau smoke test: backup save, tunggu alur quest selesai,
## cetak hasil, pulihkan save, lalu keluar dengan kode yang sesuai.

func _ready() -> void:
	var had := FileAccess.file_exists(GameState.SAVE_PATH)
	var backup := FileAccess.get_file_as_string(GameState.SAVE_PATH) if had else ""

	await get_tree().create_timer(4.0).timeout

	print("SMOKE: result=", GameState.hunt_result)
	print("SMOKE: achievements=", GameState.achievement_count())
	var ok: bool = bool(GameState.hunt_result.get("success", false))
	print("SMOKE: ", "PASS" if ok else "FAIL")

	if had:
		var f := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
		if f:
			f.store_string(backup)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.SAVE_PATH))
	get_tree().quit(0 if ok else 1)
