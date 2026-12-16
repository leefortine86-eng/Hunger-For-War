extends Node3D
class_name PlayerSoldierVisual
## Loads the supplied rigged soldier as the player's world-body model.
## The full body is placed on render layer 2 so the first-person camera does
## not clip through the head/torso. The existing camera weapon remains visible.

const SOLDIER_MODEL_PATH: String = "res://assets/characters/player/Militry.glb"

@export var target_character_height: float = 1.8
@export var idle_animation_name: StringName = &""

var soldier_instance: Node3D
var animation_player: AnimationPlayer

func _ready() -> void:
	_load_soldier()

func _load_soldier() -> void:
	if not ResourceLoader.exists(SOLDIER_MODEL_PATH):
		push_warning("PlayerSoldierVisual: soldier model not found at %s. Add Militry.glb to this path to enable the player body." % SOLDIER_MODEL_PATH)
		return

	var packed_model := load(SOLDIER_MODEL_PATH) as PackedScene
	if packed_model == null:
		push_error("PlayerSoldierVisual: could not load soldier GLB as a PackedScene.")
		return

	var instance := packed_model.instantiate()
	soldier_instance = instance as Node3D
	if soldier_instance == null:
		instance.queue_free()
		push_error("PlayerSoldierVisual: imported soldier root is not a Node3D.")
		return

	soldier_instance.name = "MilitrySoldier"
	add_child(soldier_instance)
	_fit_to_player_height()
	_set_first_person_visibility(soldier_instance)
	_find_animation_player(soldier_instance)

func _fit_to_player_height() -> void:
	if soldier_instance == null:
		return

	var combined_bounds := AABB()
	var found_mesh := false
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(soldier_instance, meshes)

	for mesh_instance in meshes:
		if mesh_instance.mesh == null:
			continue
		var mesh_bounds: AABB = mesh_instance.get_aabb() * mesh_instance.global_transform
		if not found_mesh:
			combined_bounds = mesh_bounds
			found_mesh = true
		else:
			combined_bounds = combined_bounds.merge(mesh_bounds)

	if not found_mesh or combined_bounds.size.y <= 0.001:
		push_warning("PlayerSoldierVisual: could not determine soldier height; keeping imported scale.")
		return

	var scale_factor := target_character_height / combined_bounds.size.y
	soldier_instance.scale *= Vector3.ONE * scale_factor
	var player_origin_y := global_position.y
	soldier_instance.position.y -= (combined_bounds.position.y - player_origin_y) * scale_factor

func _set_first_person_visibility(root: Node) -> void:
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(root, meshes)
	for mesh_instance in meshes:
		# Layer 2 is reserved for the full player body. Camera3D uses layer 1,
		# keeping the body out of the first-person view to prevent camera clipping.
		mesh_instance.layers = 2
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _collect_meshes(root: Node, output: Array[MeshInstance3D]) -> void:
	if root is MeshInstance3D:
		output.append(root as MeshInstance3D)
	for child in root.get_children():
		_collect_meshes(child, output)

func _find_animation_player(root: Node) -> void:
	if root is AnimationPlayer:
		animation_player = root as AnimationPlayer
		if idle_animation_name != &"" and animation_player.has_animation(idle_animation_name):
			animation_player.play(idle_animation_name)
		return
	for child in root.get_children():
		_find_animation_player(child)
		if animation_player != null:
			return

func play_animation(animation_name: StringName) -> void:
	if animation_player != null and animation_player.has_animation(animation_name):
		animation_player.play(animation_name)
