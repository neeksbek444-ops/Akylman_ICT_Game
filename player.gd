extends CharacterBody3D

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 7.2
@export var fly_speed: float = 12.0
@export var jump_velocity: float = 4.2
@export var mouse_sensitivity: float = 0.0025

@onready var camera: Camera3D = $Camera3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var fly_mode: bool = false
var pitch: float = 0.0
var _interact_ray: RayCast3D
var _prompt_label: Label
var _hovered_door: Node = null


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_setup_interaction_ui()


func _setup_interaction_ui() -> void:
	_interact_ray = RayCast3D.new()
	_interact_ray.target_position = Vector3(0, 0, -3.4)
	_interact_ray.collide_with_areas = false
	_interact_ray.collide_with_bodies = true
	camera.add_child(_interact_ray)

	var hud := CanvasLayer.new()
	hud.name = "PlayerHUD"
	add_child(hud)

	# Crosshair dot
	var dot := ColorRect.new()
	dot.color = Color(1, 1, 1, 0.75)
	dot.size = Vector2(6, 6)
	dot.set_anchors_preset(Control.PRESET_CENTER)
	dot.offset_left = -3
	dot.offset_top = -3
	dot.offset_right = 3
	dot.offset_bottom = 3
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(dot)

	# Controls hint
	var hint := Label.new()
	hint.text = "WASD: Ходьба  |  Shift: Бег  |  E: Дверь  |  F: Полёт  |  Esc: Курсор"
	hint.position = Vector2(16, 14)
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	hint.add_theme_constant_override("outline_size", 4)
	hud.add_child(hint)

	# Door interaction prompt
	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt_label.offset_left = -260
	_prompt_label.offset_right = 260
	_prompt_label.offset_top = -90
	_prompt_label.offset_bottom = -50
	_prompt_label.add_theme_font_size_override("font_size", 20)
	_prompt_label.add_theme_color_override("font_color", Color(1, 0.96, 0.82))
	_prompt_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_prompt_label.add_theme_constant_override("outline_size", 5)
	_prompt_label.visible = false
	hud.add_child(_prompt_label)


func _find_door_controller(node: Node) -> Node:
	var cur := node
	while cur:
		if cur.has_method("toggle") and cur.has_method("get_prompt_text"):
			return cur
		cur = cur.get_parent()
	return null


func _process(_delta: float) -> void:
	if _interact_ray == null:
		return
	_interact_ray.force_raycast_update()
	var hit := _interact_ray.get_collider() if _interact_ray.is_colliding() else null
	var door := _find_door_controller(hit) if hit else null
	_hovered_door = door
	if door:
		_prompt_label.text = door.get_prompt_text()
		_prompt_label.visible = true
	else:
		_prompt_label.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		pitch = clamp(pitch - event.relative.y * mouse_sensitivity, -deg_to_rad(89.0), deg_to_rad(89.0))
		camera.rotation.x = pitch
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			else:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event.keycode == KEY_E and _hovered_door != null:
			_hovered_door.toggle()
		elif event.keycode == KEY_F:
			fly_mode = not fly_mode
			velocity = Vector3.ZERO


func _get_move_input() -> Vector2:
	var input_dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		input_dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		input_dir.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		input_dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		input_dir.x += 1.0
	return input_dir.normalized()


func _physics_process(delta: float) -> void:
	var input_dir := _get_move_input()
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var move_dir := (right * input_dir.x + forward * -input_dir.y).normalized()

	if fly_mode:
		var speed := fly_speed * (1.8 if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0)
		var vertical := 0.0
		if Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_E):
			vertical += 1.0
		if Input.is_physical_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_Q):
			vertical -= 1.0
		var fly_dir := (camera.global_transform.basis.x * input_dir.x + -camera.global_transform.basis.z * -input_dir.y + Vector3.UP * vertical).normalized()
		velocity = fly_dir * speed
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_physical_key_pressed(KEY_SPACE) and is_on_floor():
		velocity.y = jump_velocity

	var target_speed := sprint_speed if Input.is_physical_key_pressed(KEY_SHIFT) else walk_speed
	if move_dir != Vector3.ZERO:
		velocity.x = move_dir.x * target_speed
		velocity.z = move_dir.z * target_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, target_speed)
		velocity.z = move_toward(velocity.z, 0.0, target_speed)

	move_and_slide()
