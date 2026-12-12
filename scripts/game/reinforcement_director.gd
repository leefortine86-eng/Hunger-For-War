extends Node
class_name BattlefieldReinforcementDirector
## Adds one controlled reinforcement wave when Objective Alpha is secured.
## This component is intentionally separate from main.gd and existing enemy AI.

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")

@export_range(1, 12, 1) var reinforcement_count: int = 5
@export var reinforcement_delay: float = 3.0
@export var reinforcement_spawn_points: Array[Vector3] = [
	Vector3(-18.0, 0.0, -48.0),
	Vector3(-9.0, 0.0, -53.0),
	Vector3(0.0, 0.0, -55.0),
	Vector3(9.0, 0.0, -53.0),
	Vector3(18.0, 0.0, -48.0)
]

var _wave_spawned: bool = false
var _delay_remaining: float = -1.0
var _objective_bravo: Node3D


func _ready() -> void:
	set_process(true)


func _process(delta: float) -> void:
	if _wave_spawned:
		return

	if not is_instance_valid(_objective_bravo):
		_objective_bravo = get_parent().get_node_or_null("ObjectiveBravo") as Node3D

	if not is_instance_valid(_objective_bravo) or not _objective_bravo.visible:
		return

	if _delay_remaining < 0.0:
		_delay_remaining = maxf(reinforcement_delay, 0.0)
		return

	_delay_remaining = maxf(_delay_remaining - delta, 0.0)
	if _delay_remaining <= 0.0:
		_spawn_reinforcements()


func _spawn_reinforcements() -> void:
	if not is_instance_valid(get_tree().current_scene):
		return

	var world := get_tree().current_scene
	var spawn_count := mini(reinforcement_count, reinforcement_spawn_points.size())
	for index in range(spawn_count):
		var enemy := ENEMY_SCENE.instantiate() as CharacterBody3D
		if enemy == null:
			push_error("ReinforcementDirector: enemy scene root must be CharacterBody3D.")
			return
		enemy.position = reinforcement_spawn_points[index]
		enemy.add_to_group("enemies")
		world.add_child(enemy)

	_wave_spawned = true
	print("REINFORCEMENTS DEPLOYED: %d hostile soldiers entering the battlefield." % spawn_count)
