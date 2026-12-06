
extends CharacterBody3D

@export var speed: float = 4.5
@export var gravity: float = 9.8
@export var round_duration: float = 60.0
@export var waypoint_distance: float = 5.0

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D

var escape_target: Node3D

var time_remaining: float = 60.0
var round_active: bool = true
var current_pattern: String = "zigzag"
var waypoint_count: int = 0

var patterns: Array[String] = [
	"zigzag",
	"circle",
	"s_curve",
	"erratic",
	"direct"
]


func _ready():
	time_remaining = round_duration

	escape_target = get_tree().get_first_node_in_group("escape_vehicle")

	if escape_target == null:
		push_error("Runner cannot find EscapeVehicle!")
		round_active = false
		return

	var navigation_map = navigation_agent.get_navigation_map()

	while NavigationServer3D.map_get_iteration_id(navigation_map) == 0:
		await get_tree().physics_frame

	generate_next_waypoint()


func _physics_process(delta):
	if not round_active:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	time_remaining -= delta

	if time_remaining <= 0.0:
		time_remaining = 0.0
		round_active = false
		print("TIME UP! Runner failed to escape.")
		return

	if not is_on_floor():
		velocity.y -= gravity * delta

	if navigation_agent.is_navigation_finished():
		if global_position.distance_to(escape_target.global_position) < 2.0:
			round_active = false
			print("RUNNER ESCAPED!")
			return

		generate_next_waypoint()

	if not navigation_agent.is_navigation_finished():
		var next_position = navigation_agent.get_next_path_position()
		var direction = global_position.direction_to(next_position)

		velocity.x = direction.x * speed
		velocity.z = direction.z * speed

	move_and_slide()


func generate_next_waypoint():
	if escape_target == null:
		return

	current_pattern = patterns.pick_random()

	var start = global_position
	var finish = escape_target.global_position

	var forward = Vector3(finish.x - start.x, 0.0, finish.z - start.z).normalized()
	var sideways = Vector3(-forward.z, 0.0, forward.x)

	var progress = randf_range(0.15, 0.35)
	var offset = Vector3.ZERO

	match current_pattern:
		"zigzag":
			offset = sideways * randf_range(-waypoint_distance, waypoint_distance)

		"circle":
			var angle = randf_range(0.0, TAU)
			offset = Vector3(cos(angle), 0.0, sin(angle)) * waypoint_distance

		"s_curve":
			offset = sideways * randf_range(-waypoint_distance, waypoint_distance)

		"erratic":
			offset = Vector3(
				randf_range(-waypoint_distance, waypoint_distance),
				0.0,
				randf_range(-waypoint_distance, waypoint_distance)
			)

		"direct":
			offset = Vector3.ZERO

	var candidate = start + forward * start.distance_to(finish) * progress + offset

	var navigation_map = navigation_agent.get_navigation_map()
	var valid_position = NavigationServer3D.map_get_closest_point(
		navigation_map,
		candidate
	)

	navigation_agent.target_position = valid_position

	waypoint_count += 1
	print("Runner pattern: ", current_pattern)
	print("Time remaining: ", snappedf(time_remaining, 0.1))
