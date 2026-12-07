extends Camera3D

@export var follow_speed: float = 10.0
@export var camera_offset: Vector3 = Vector3(0, 4, 7)

@onready var target: Node3D = get_node("../../Runner")


func _process(delta):
	print("Runner: ", target.global_position)
	print("Camera: ", global_position)

	global_position = global_position.lerp(
		target.global_position + camera_offset,
		1.0 - exp(-follow_speed * delta)
	)

	look_at(target.global_position + Vector3(0, 1, 0))
