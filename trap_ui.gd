extends CanvasLayer

@onready var title: Label = $TrapPanel/HBoxContainer/VBoxContainer/Title
@onready var trap_list: VBoxContainer = $TrapPanel/HBoxContainer/TrapList

@onready var liquids_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/LiquidsButton
@onready var explosives_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/ExplosivesButton
@onready var falling_objects_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/FallingObjectsButton
@onready var mechanical_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/MechanicalButton
@onready var barriers_button: Button = $TrapPanel/HBoxContainer/VBoxContainer/BarriersButton


var trap_data = {
	"LIQUIDS": [
		"Lava",
		"Acid",
		"Bleach",
		"Slime",
		"Oil"
	],

	"EXPLOSIVES": [
		"Landmine",
		"Dynamite",
		"Gas Canister",
		"Explosive Barrel",
		"Chain Reaction"
	],

	"FALLING OBJECTS": [
		"Anvil",
		"Falling Safe",
		"Chandelier",
		"Concrete Block",
		"Piano Drop"
	],

	"MECHANICAL": [
		"Swinging Wrecking Ball",
		"Swinging Hammer",
		"Conveyor Belt",
		"Circular Saw",
		"Hydraulic Press"
	],

	"BLOCKING & BARRIERS": [
		"Bear Trap",
		"Closing Walls",
		"One-Way Gate",
		"Rising Spikes",
		"Retractable Bridge"
	]
}


func _ready() -> void:
	liquids_button.pressed.connect(_on_category_pressed.bind("LIQUIDS"))
	explosives_button.pressed.connect(_on_category_pressed.bind("EXPLOSIVES"))
	falling_objects_button.pressed.connect(_on_category_pressed.bind("FALLING OBJECTS"))
	mechanical_button.pressed.connect(_on_category_pressed.bind("MECHANICAL"))
	barriers_button.pressed.connect(_on_category_pressed.bind("BLOCKING & BARRIERS"))

	_on_category_pressed("LIQUIDS")


func _on_category_pressed(category: String) -> void:
	title.text = category

	for child in trap_list.get_children():
		child.queue_free()

	for trap in trap_data[category]:
		add_trap(trap)


func add_trap(trap_name: String) -> void:
	var button := Button.new()
	button.text = trap_name
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	trap_list.add_child(button)
