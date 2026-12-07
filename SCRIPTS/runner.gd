
extends CharacterBody3D

@export var speed: float = 2.5
@export var gravity: float = 9.8
@export var round_duration: float = 60.0
@export var waypoint_distance: float = 7.0

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D

var escape_target: Node3D

var time_remaining: float
var round_active: bool = true
var waypoint_generation_pending: bool = false
var current_pattern: String = ""

var patterns: Array[String] = [
	"zigzag",
	"circle",
	"s_curve",
	"erratic",
	"direct"
]


func _ready():
	time_remaining = round_duration
	add_to_group("runner")
	navigation_agent.path_desired_distance = 1.0
	navigation_agent.target_desired_distance = 1.5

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
		print("TIME UP!")
		return

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	if global_position.distance_to(escape_target.global_position) < 2.0:
		round_active = false
		print("RUNNER ESCAPED!")
		return

	if navigation_agent.is_navigation_finished():
		if not waypoint_generation_pending:
			generate_next_waypoint()

	if not navigation_agent.is_navigation_finished():
		var next_position = navigation_agent.get_next_path_position()

		var direction = next_position - global_position
		direction.y = 0.0
		direction = direction.normalized()

		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	move_and_slide()


func generate_next_waypoint():
	if escape_target == null or waypoint_generation_pending:
		return

	waypoint_generation_pending = true

	var navigation_map = navigation_agent.get_navigation_map()

	if NavigationServer3D.map_get_iteration_id(navigation_map) == 0:
		waypoint_generation_pending = false
		return

	current_pattern = patterns.pick_random()

	var start = global_position
	var finish = escape_target.global_position

	var forward = Vector3(
		finish.x - start.x,
		0.0,
		finish.z - start.z
	).normalized()

	var sideways = Vector3(-forward.z, 0.0, forward.x)

	var progress = randf_range(0.2, 0.4)
	var offset = Vector3.ZERO

	match current_pattern:
		"zigzag":
			offset = sideways * randf_range(-waypoint_distance, waypoint_distance)

		"circle":
			var angle = randf_range(0.0, TAU)
			offset = Vector3(cos(angle), 0.0, sin(angle)) * waypoint_distance

		"s_curve":
			var side = sin(Time.get_ticks_msec() / 1000.0 * 2.0)
			offset = sideways * side * waypoint_distance

		"erratic":
			offset = Vector3(
				randf_range(-waypoint_distance, waypoint_distance),
				0.0,
				randf_range(-waypoint_distance, waypoint_distance)
			)

		"direct":
			offset = Vector3.ZERO

	var candidate = start + forward * start.distance_to(finish) * progress + offset

	var valid_position = NavigationServer3D.map_get_closest_point(
		navigation_map,
		candidate
	)

	navigation_agent.target_position = valid_position

	print("New pattern: ", current_pattern)
	print("Time remaining: ", snappedf(time_remaining, 0.1))

	waypoint_generation_pending = false
