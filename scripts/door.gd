extends Node3D

@export var open_angle_deg: float = 88.0
@export var door_label: String = "Дверь"

var is_open: bool = false
var _tween: Tween = null
var _pivots: Array[Node3D] = []
var _signs: Array[float] = []


func setup_pivots(pivots: Array[Node3D], signs: Array[float]) -> void:
	_pivots = pivots
	_signs = signs


func get_prompt_text() -> String:
	var action := "Закрыть" if is_open else "Открыть"
	return "[E] %s: %s" % [action, door_label]


func toggle() -> void:
	is_open = not is_open
	if _tween and _tween.is_running():
		_tween.kill()
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.set_trans(Tween.TRANS_CUBIC)
	_tween.set_ease(Tween.EASE_OUT)
	for i in _pivots.size():
		var pivot := _pivots[i]
		var s := _signs[i] if i < _signs.size() else 1.0
		var target_rot := deg_to_rad(open_angle_deg * s) if is_open else 0.0
		_tween.tween_property(pivot, "rotation:y", target_rot, 0.35)
