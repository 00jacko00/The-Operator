
extends Control

@onready var category_page: VBoxContainer = $MarginContainer/VBoxContainer/PageContainer/CategoryPage
@onready var trap_page: VBoxContainer = $MarginContainer/VBoxContainer/PageContainer/TrapPage
@onready var details_page: VBoxContainer = $MarginContainer/VBoxContainer/PageContainer/DetailsPage

@onready var trap_list: VBoxContainer = $MarginContainer/VBoxContainer/PageContainer/TrapPage/TrapList

@onready var trap_name: Label = $MarginContainer/VBoxContainer/PageContainer/DetailsPage/TrapName
@onready var description: Label = $MarginContainer/VBoxContainer/PageContainer/DetailsPage/Description
@onready var damage: Label = $MarginContainer/VBoxContainer/PageContainer/DetailsPage/Damage
@onready var cooldown: Label = $MarginContainer/VBoxContainer/PageContainer/DetailsPage/Cooldown
@onready var trap_range: Label = $MarginContainer/VBoxContainer/PageContainer/DetailsPage/Range

var selected_category: String = ""
var selected_trap: Dictionary = {}

var traps = {
	"LIQUIDS": [
		{"name": "Lava", "description": "A pool of extremely hot liquid.", "damage": 25, "cooldown": 12, "range": 5},
		{"name": "Acid", "description": "A corrosive pool that damages the runner.", "damage": 20, "cooldown": 10, "range": 5},
		{"name": "Bleach", "description": "A hazardous liquid spill.", "damage": 10, "cooldown": 8, "range": 4},
		{"name": "Slime", "description": "A sticky patch that slows the runner.", "damage": 0, "cooldown": 8, "range": 5},
		{"name": "Oil", "description": "A slippery patch that affects movement.", "damage": 0, "cooldown": 8, "range": 5}
	],
	"EXPLOSIVES": [
		{"name": "Landmine", "description": "An explosive trap triggered by contact.", "damage": 40, "cooldown": 15, "range": 4},
		{"name": "Dynamite", "description": "An explosive charge with a delay.", "damage": 50, "cooldown": 18, "range": 5},
		{"name": "Gas Canister", "description": "A canister that creates a dangerous blast.", "damage": 35, "cooldown": 15, "range": 5},
		{"name": "Explosive Barrel", "description": "A barrel that explodes when triggered.", "damage": 45, "cooldown": 20, "range": 6},
		{"name": "Chain Reaction", "description": "Triggers nearby explosive objects.", "damage": 50, "cooldown": 25, "range": 7}
	],
	"FALLING OBJECTS": [
		{"name": "Anvil", "description": "A heavy object dropped from above.", "damage": 35, "cooldown": 12, "range": 4},
		{"name": "Falling Safe", "description": "A heavy safe drops onto the target.", "damage": 45, "cooldown": 18, "range": 4},
		{"name": "Chandelier", "description": "A chandelier falls from the ceiling.", "damage": 30, "cooldown": 15, "range": 5},
		{"name": "Concrete Block", "description": "A large concrete block falls from above.", "damage": 40, "cooldown": 15, "range": 4},
		{"name": "Piano Drop", "description": "A piano drops from above.", "damage": 50, "cooldown": 20, "range": 5}
	],
	"MECHANICAL": [
		{"name": "Swinging Wrecking Ball", "description": "A heavy ball swings across the path.", "damage": 30, "cooldown": 12, "range": 6},
		{"name": "Swinging Hammer", "description": "A large hammer swings into the runner.", "damage": 25, "cooldown": 10, "range": 5},
		{"name": "Conveyor Belt", "description": "A moving belt pushes the runner.", "damage": 0, "cooldown": 8, "range": 6},
		{"name": "Circular Saw", "description": "A rotating blade blocks the path.", "damage": 30, "cooldown": 12, "range": 4},
		{"name": "Hydraulic Press", "description": "A heavy press comes down onto the path.", "damage": 50, "cooldown": 20, "range": 4}
	],
	"BLOCKING & BARRIERS": [
		{"name": "Bear Trap", "description": "A trap that catches and slows the runner.", "damage": 15, "cooldown": 10, "range": 3},
		{"name": "Closing Walls", "description": "Walls close together across the path.", "damage": 20, "cooldown": 15, "range": 5},
		{"name": "One-Way Gate", "description": "A gate that blocks movement in one direction.", "damage": 0, "cooldown": 10, "range": 5},
		{"name": "Rising Spikes", "description": "Spikes rise from the floor.", "damage": 35, "cooldown": 15, "range": 4},
		{"name": "Retractable Bridge", "description": "A bridge retracts beneath the runner.", "damage": 25, "cooldown": 18, "range": 6}
	]
}


func _ready() -> void:
	category_page.show()
	trap_page.hide()
	details_page.hide()
	for button in $MarginContainer/VBoxContainer/PageContainer/CategoryPage.get_children():
		if button is Button:
			print(button.name, " position: ", button.position, " size: ", button.size)
	_connect_category_buttons()

	$MarginContainer/VBoxContainer/PageContainer/TrapPage/BackButton.pressed.connect(show_categories)
	$MarginContainer/VBoxContainer/PageContainer/DetailsPage/BackButton.pressed.connect(show_traps)


func _connect_category_buttons() -> void:
	var buttons = {
		"LiquidsButton": "LIQUIDS",
		"ExplosivesButton": "EXPLOSIVES",
		"FallingObjectsButton": "FALLING OBJECTS",
		"MechanicalButton": "MECHANICAL",
		"BarriersButton": "BLOCKING & BARRIERS"
	}
	print("CategoryPage size: ", category_page.size)
	print("CategoryPage child count: ", category_page.get_child_count())
	for button_name in buttons:
		var button = category_page.get_node(button_name)
		button.pressed.connect(open_category.bind(buttons[button_name]))


func open_category(category: String) -> void:
	selected_category = category

	for child in trap_list.get_children():
		child.queue_free()

	for trap in traps[category]:
		var button = Button.new()
		button.text = trap["name"]
		button.pressed.connect(open_details.bind(trap))
		trap_list.add_child(button)

	category_page.hide()
	trap_page.show()
	details_page.hide()


func open_details(trap: Dictionary) -> void:
	selected_trap = trap

	trap_name.text = trap["name"]
	description.text = trap["description"]
	damage.text = "Damage: %s" % trap["damage"]
	cooldown.text = "Cooldown: %s seconds" % trap["cooldown"]
	trap_range.text = "Range: %s" % trap["range"]

	trap_page.hide()
	details_page.show()


func show_categories() -> void:
	details_page.hide()
	trap_page.hide()
	category_page.show()


func show_traps() -> void:
	details_page.hide()
	category_page.hide()
	trap_page.show()
