
extends Node3D

const RUNNER_SCENE = preload("res://SCENES/runner.tscn")

@onready var runner_spawn: Marker3D = $RunnerSpawn

var runner: CharacterBody3D

func _ready():
	spawn_runner()

func spawn_runner():
	runner = RUNNER_SCENE.instantiate()
	add_child(runner)
	runner.global_position = runner_spawn.global_position
	print("Runner spawned!")
