extends Node3D
@onready var screen_area: Area3D = $IPadHolder/IPad/Screen/ScreenArea
@onready var TransitionCamera: Camera3D = $TransitionCamera
@onready var selected_camera: Camera3D = $Camera3D
@onready var IPadHolder: Node3D = $IPadHolder
@export var ipad_hidden_position: Vector3 = Vector3(1.15, -1.5, -1.2)
@export var ipad_visible_position: Vector3 = Vector3(1.15, -0.4, -1.2)
var TransitionTween: Tween
var TransitionZoomTween: Tween
var ipad_tween: Tween
var ipad_open: bool = false

func _ready() -> void:
	TransitionCamera.make_current()
	_change_camera($Camera3D)


func _process(_delta: float) -> void:
	if TransitionTween == null or not TransitionTween.is_running():
		TransitionCamera.global_transform = selected_camera.global_transform
		TransitionCamera.fov = selected_camera.fov
	IPadHolder.global_transform = TransitionCamera.global_transform

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("Next camera"):
		if selected_camera == $Camera3D:
			_change_camera($Camera3D2)
		elif selected_camera == $Camera3D2:
			_change_camera($Camera3D3)
		elif selected_camera == $Camera3D3:
			_change_camera($Camera3D4)
		else:
			_change_camera($Camera3D)

	if Input.is_action_just_pressed("Previous camera"):
		if selected_camera == $Camera3D4:
			_change_camera($Camera3D3)
		elif selected_camera == $Camera3D3:
			_change_camera($Camera3D2)
		elif selected_camera == $Camera3D2:
			_change_camera($Camera3D)
		else:
			_change_camera($Camera3D4)
	if Input.is_action_just_pressed("toggle_ipad"):
		toggle_ipad()


func _change_camera(desired_camera: Camera3D) -> void:
	if TransitionTween:
		TransitionTween.kill()

	if TransitionZoomTween:
		TransitionZoomTween.kill()

	TransitionTween = create_tween()
	TransitionZoomTween = create_tween()

	var target_transform: Transform3D = desired_camera.global_transform
	var target_fov: float = desired_camera.fov

	TransitionTween.tween_property(
		TransitionCamera,
		"global_transform",
		target_transform,
		0.5
	).set_trans(Tween.TRANS_SINE)

	TransitionZoomTween.tween_property(
		TransitionCamera,
		"fov",
		target_fov,
		0.5
	).set_trans(Tween.TRANS_SINE)

	selected_camera = desired_camera

func toggle_ipad() -> void:
	if ipad_tween:
		ipad_tween.kill()

	ipad_open = !ipad_open

	var target_position = ipad_visible_position if ipad_open else ipad_hidden_position

	ipad_tween = create_tween()
	ipad_tween.tween_property(
		$IPadHolder/IPad,
		"position",
		target_position,
		0.45
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_position = get_viewport().get_mouse_position()

		var ray_origin = TransitionCamera.project_ray_origin(mouse_position)
		var ray_direction = TransitionCamera.project_ray_normal(mouse_position)

		var query = PhysicsRayQueryParameters3D.create(
			ray_origin,
			ray_origin + ray_direction * 100.0
		)
		query.collide_with_areas = true
		query.collide_with_bodies = true

		var result = get_world_3d().direct_space_state.intersect_ray(query)
		print("Ray result: ", result)
		if result:
			print("Clicked object: ", result.collider.name)
			print("Expected object: ", screen_area.name)

		if result and result.collider == screen_area:
			screen_area.handle_screen_click(result.position)
