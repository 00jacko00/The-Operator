extends Area3D

@export var sub_viewport: SubViewport

func handle_screen_click(world_position: Vector3) -> void:
	var local_position = to_local(world_position)

	var viewport_position = Vector2(
		(0.5 - local_position.z / 2.0) * sub_viewport.size.x,
	(0.5 - local_position.x / 2.0) * sub_viewport.size.y - 241.0
	)
	print("Mapped position: ", viewport_position)
	print("Local position: ", local_position)
	print("Screen click: ", viewport_position)
	var event = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = viewport_position
	print("Viewport click position: ", viewport_position)
	event.pressed = true
	sub_viewport.push_input(event)

	event = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = viewport_position
	event.pressed = false
	sub_viewport.push_input(event)
