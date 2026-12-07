extends CanvasLayer

const PIANO_SCENE = preload("res://SCENES/piano.tscn")

@onready var title: Label = $TrapPanel/HBoxContainer/VBoxContainer/Title
@onready var trap_list: VBoxContainer = $TrapPanel/HBoxContainer/TrapList
@onready var trap_panel: Control = $TrapPanel

@onready var liquids_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/LiquidsButton
@onready var explosives_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/ExplosivesButton
@onready var falling_objects_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/FallingObjectsButton
@onready var mechanical_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/MechanicalButton
@onready var barriers_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/BarriersButton

var is_minimised: bool = false
var selected_trap: String = ""

var minimise_button: Button
var placement_label: Label


var trap_data = {
	"LIQUIDS": [
		{"name": "Lava", "description": "Damages the Runner while they stand in it.", "damage": 10, "cooldown": 20, "range": 3.0},
		{"name": "Acid", "description": "Deals damage to the Runner over time.", "damage": 5, "cooldown": 15, "range": 3.0},
		{"name": "Bleach", "description": "Deals a single burst of damage.", "damage": 25, "cooldown": 18, "range": 3.0},
		{"name": "Slime", "description": "Slows down the Runner.", "damage": 0, "cooldown": 12, "range": 3.0},
		{"name": "Oil", "description": "Creates a slippery patch on the floor.", "damage": 0, "cooldown": 12, "range": 3.0}
	],

	"EXPLOSIVES": [
		{"name": "Landmine", "description": "Activates when the Runner steps on it.", "damage": 35, "cooldown": 25, "range": 2.0},
		{"name": "Dynamite", "description": "Explodes after a short countdown.", "damage": 40, "cooldown": 30, "range": 4.0},
		{"name": "Gas Canister", "description": "Releases a blast when triggered.", "damage": 25, "cooldown": 25, "range": 4.0},
		{"name": "Explosive Barrel", "description": "Affects a large area when activated.", "damage": 45, "cooldown": 35, "range": 5.0},
		{"name": "Chain Reaction", "description": "Triggers nearby explosive traps.", "damage": 30, "cooldown": 45, "range": 6.0}
	],

	"FALLING OBJECTS": [
		{"name": "Anvil", "description": "Drops a heavy object onto the pathway.", "damage": 30, "cooldown": 20, "range": 2.0},
		{"name": "Falling Safe", "description": "Drops a large safe onto the path.", "damage": 35, "cooldown": 25, "range": 2.0},
		{"name": "Chandelier", "description": "Falls from the ceiling.", "damage": 25, "cooldown": 20, "range": 3.0},
		{"name": "Concrete Block", "description": "Drops a large block from above.", "damage": 30, "cooldown": 25, "range": 2.5},
		{"name": "Piano Drop", "description": "Drops a piano onto the pathway.", "damage": 45, "cooldown": 40, "range": 3.0}
	],

	"MECHANICAL": [
		{"name": "Swinging Wrecking Ball", "description": "Swings back and forth across the pathway.", "damage": 30, "cooldown": 25, "range": 3.0},
		{"name": "Swinging Hammer", "description": "Swings across the path and knocks the Runner back.", "damage": 20, "cooldown": 18, "range": 2.5},
		{"name": "Conveyor Belt", "description": "Moves the Runner along the pathway.", "damage": 0, "cooldown": 15, "range": 5.0},
		{"name": "Circular Saw", "description": "Rotates continuously as a moving obstacle.", "damage": 20, "cooldown": 20, "range": 2.0},
		{"name": "Hydraulic Press", "description": "Slams down onto the pathway.", "damage": 40, "cooldown": 35, "range": 2.0}
	],

	"BLOCKING & BARRIERS": [
		{"name": "Bear Trap", "description": "Closes and briefly stops the Runner.", "damage": 10, "cooldown": 20, "range": 2.0},
		{"name": "Closing Walls", "description": "Walls move inward and block the path.", "damage": 0, "cooldown": 30, "range": 5.0},
		{"name": "One-Way Gate", "description": "Locks behind the Runner after they pass.", "damage": 0, "cooldown": 25, "range": 4.0},
		{"name": "Rising Spikes", "description": "Emerges from the floor after a warning.", "damage": 25, "cooldown": 25, "range": 2.5},
		{"name": "Retractable Bridge", "description": "Temporarily removes part of the pathway.", "damage": 0, "cooldown": 35, "range": 4.0}
	]
}


func _ready() -> void:
	liquids_button.pressed.connect(_on_category_pressed.bind("LIQUIDS"))
	explosives_button.pressed.connect(_on_category_pressed.bind("EXPLOSIVES"))
	falling_objects_button.pressed.connect(_on_category_pressed.bind("FALLING OBJECTS"))
	mechanical_button.pressed.connect(_on_category_pressed.bind("MECHANICAL"))
	barriers_button.pressed.connect(_on_category_pressed.bind("BLOCKING & BARRIERS"))

	minimise_button = Button.new()
	minimise_button.text = "F - TRAPS"
	minimise_button.position = Vector2(20, 20)
	minimise_button.visible = false
	add_child(minimise_button)
	minimise_button.pressed.connect(toggle_trap_menu)

	placement_label = Label.new()
	placement_label.text = "CLICK TO PLACE"
	placement_label.position = Vector2(20, 80)
	placement_label.visible = false
	add_child(placement_label)

	_on_category_pressed("LIQUIDS")


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			toggle_trap_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if selected_trap == "Piano Drop":
				_place_piano()


func toggle_trap_menu() -> void:
	is_minimised = !is_minimised

	trap_panel.visible = !is_minimised
	minimise_button.visible = is_minimised


func _on_category_pressed(category: String) -> void:
	title.text = category

	for child in trap_list.get_children():
		child.queue_free()

	for trap in trap_data[category]:
		add_trap(trap)


func add_trap(trap: Dictionary) -> void:
	var trap_container := HBoxContainer.new()
	trap_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var name_button := Button.new()
	name_button.text = trap["name"]
	name_button.custom_minimum_size.x = 170
	name_button.pressed.connect(_select_trap.bind(trap["name"]))

	var description_label := Label.new()
	description_label.text = trap["description"]
	description_label.custom_minimum_size.x = 300
	description_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var stats_label := Label.new()
	stats_label.text = "DMG: %s | CD: %ss | Range: %sm" % [
		trap["damage"],
		trap["cooldown"],
		trap["range"]
	]
	stats_label.custom_minimum_size.x = 200

	trap_container.add_child(name_button)
	trap_container.add_child(description_label)
	trap_container.add_child(stats_label)

	trap_list.add_child(trap_container)


func _select_trap(trap_name: String) -> void:
	selected_trap = trap_name
	placement_label.text = "CLICK TO PLACE: " + trap_name
	placement_label.visible = true


func _place_piano() -> void:
	var camera := get_viewport().get_camera_3d()

	if camera == null:
		return

	var mouse_position := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_position)
	var ray_end := ray_origin + camera.project_ray_normal(mouse_position) * 1000.0

	var world := get_viewport().world_3d
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	var result := world.direct_space_state.intersect_ray(query)

	if result.is_empty():
		return

	var piano := PIANO_SCENE.instantiate() as RigidBody3D

	if piano == null:
		push_error("Piano scene root must be RigidBody3D.")
		return

	get_tree().current_scene.add_child(piano)
	piano.global_position = result.position + Vector3.UP * 8.0

	selected_trap = ""
	placement_label.visible = false
