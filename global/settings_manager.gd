extends Node

const SETTINGS_FILE: String = "user://settings.json"

var master_volume: float = 0.8
var music_volume: float = 0.8
var sfx_volume: float = 0.8
var fullscreen: bool = false
var vsync: bool = true

signal settings_changed

func _ready() -> void:
	load_settings()


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	apply_audio()
	settings_changed.emit()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	apply_audio()
	settings_changed.emit()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	apply_audio()
	settings_changed.emit()


func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	apply_display()
	settings_changed.emit()


func set_vsync(enabled: bool) -> void:
	vsync = enabled
	apply_display()
	settings_changed.emit()


func apply_audio() -> void:
	var master_idx = AudioServer.get_bus_index("Master")
	if master_idx != -1:
		AudioServer.set_bus_mute(master_idx, master_volume <= 0.001)
		if master_volume > 0.001:
			AudioServer.set_bus_volume_db(master_idx, linear_to_db(master_volume))
			
	var music_idx = AudioServer.get_bus_index("Music")
	if music_idx != -1:
		AudioServer.set_bus_mute(music_idx, music_volume <= 0.001)
		if music_volume > 0.001:
			AudioServer.set_bus_volume_db(music_idx, linear_to_db(music_volume))
			
	var sfx_idx = AudioServer.get_bus_index("SFX")
	if sfx_idx != -1:
		AudioServer.set_bus_mute(sfx_idx, sfx_volume <= 0.001)
		if sfx_volume > 0.001:
			AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(sfx_volume))


func apply_display() -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		
	var vsync_mode = DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(vsync_mode)


func apply_all() -> void:
	apply_audio()
	apply_display()


func save_settings() -> bool:
	var data = {
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"fullscreen": fullscreen,
		"vsync": vsync
	}
	var file = FileAccess.open(SETTINGS_FILE, FileAccess.WRITE)
	if not file:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func load_settings() -> bool:
	if not FileAccess.file_exists(SETTINGS_FILE):
		apply_all()
		return false
		
	var file = FileAccess.open(SETTINGS_FILE, FileAccess.READ)
	if not file:
		apply_all()
		return false
		
	var json_str = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	if json.parse(json_str) != OK:
		apply_all()
		return false
		
	var data = json.data
	if typeof(data) != TYPE_DICTIONARY:
		apply_all()
		return false
		
	master_volume = float(data.get("master_volume", 0.8))
	music_volume = float(data.get("music_volume", 0.8))
	sfx_volume = float(data.get("sfx_volume", 0.8))
	fullscreen = bool(data.get("fullscreen", false))
	vsync = bool(data.get("vsync", true))
	
	apply_all()
	return true
