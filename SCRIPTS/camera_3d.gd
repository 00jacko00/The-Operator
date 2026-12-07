extends Camera3D

@export var follow_speed: float = 2.0
@export var follow_offset: float = 0.0

@onready var target: Node3D = get_node("../../Runner")


func _process(delta: float) -> void:
	if target == null:
		return

	global_position.x = lerp(
		global_position.x,
		target.global_position.x + follow_offset,
		1.0 - exp(-follow_speed * delta)
	)
