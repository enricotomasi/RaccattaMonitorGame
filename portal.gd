extends Node

var bridge: JavaScriptObject
var best := 0
var muted := false
var forced_mute := false
const SAVE := "user://best_v1.txt"

func _ready() -> void:
	if OS.has_feature("web"):
		bridge = JavaScriptBridge.get_interface("rmPortal")
	if bridge:
		_sync()
	elif FileAccess.file_exists(SAVE):
		best = FileAccess.get_file_as_string(SAVE).to_int()

func _process(_delta: float) -> void:
	if bridge:
		_sync()

func _sync() -> void:
	best = maxi(best, int(bridge.best))
	if forced_mute != bool(bridge.muted):
		forced_mute = bool(bridge.muted)
		AudioServer.set_bus_mute(0, muted or forced_mute)

func toggle_sound() -> void:
	if not forced_mute:
		muted = not muted
		AudioServer.set_bus_mute(0, muted)

func playing(active: bool) -> void:
	if bridge:
		bridge.play(active)

func record(score: int) -> void:
	if score <= best:
		return
	best = score
	if bridge:
		bridge.save(score)
	else:
		var file := FileAccess.open(SAVE, FileAccess.WRITE)
		if file:
			file.store_string(str(score))

func celebrate() -> void:
	if bridge:
		bridge.celebrate()
