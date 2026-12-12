extends Node
## Applies the supplied PBR texture maps to matching imported enemy-soldier surfaces.
## Texture files live in res://assets/textures/enemy/.

const HEAD_COLOR := "res://assets/textures/enemy/Head-Color.jpg"
const HEAD_METALNESS := "res://assets/textures/enemy/Head-Metalness.jpg"
const EYE_NORMAL := "res://assets/textures/enemy/Eye_Normal.webp"
const PANTS_COLOR := "res://assets/textures/enemy/SpecialForce-Pant-Color.jpg"
const PANTS_NORMAL := "res://assets/textures/enemy/SpecialForce-Pant-Normal.jpg"
const MASK_ROUGHNESS := "res://assets/textures/enemy/SpecialForce-Mask-Roughness.jpg"
const MASK_NORMAL := "res://assets/textures/enemy/SpecialForce-Mask-Normal.webp"
const MASK_METALNESS := "res://assets/textures/enemy/SpecialForce-Mask-Metalness.webp"


func apply_to_model(model: Node3D) -> int:
	if not is_instance_valid(model):
		return 0

	var applied := 0
	for item in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue

		for surface in range(mesh_instance.mesh.get_surface_count()):
			var source := mesh_instance.get_active_material(surface)
			var surface_name := mesh_instance.name.to_lower()
			if source != null:
				surface_name += " " + source.resource_name.to_lower()

			if _contains_any(surface_name, ["eye", "eyeball", "cornea"]):
				var eye_material := _duplicate_or_new(source)
				_eye_normal(eye_material)
				mesh_instance.set_surface_override_material(surface, eye_material)
				applied += 1
			elif _contains_any(surface_name, ["pant", "trouser", "lowerbody", "legs", "leg_"]):
				var pants_material := _duplicate_or_new(source)
				_set_texture(pants_material, "albedo_texture", PANTS_COLOR)
				_set_texture(pants_material, "normal_texture", PANTS_NORMAL)
				pants_material.normal_enabled = _texture_exists(PANTS_NORMAL)
				pants_material.roughness = 0.92
				mesh_instance.set_surface_override_material(surface, pants_material)
				applied += 1
			elif _contains_any(surface_name, ["mask", "balaclava", "facecover"]):
				var mask_material := _duplicate_or_new(source)
				_set_texture(mask_material, "normal_texture", MASK_NORMAL)
				_set_texture(mask_material, "metallic_texture", MASK_METALNESS)
				_set_texture(mask_material, "roughness_texture", MASK_ROUGHNESS)
				mask_material.normal_enabled = _texture_exists(MASK_NORMAL)
				mask_material.metallic = 1.0
				mask_material.roughness = 0.88
				mesh_instance.set_surface_override_material(surface, mask_material)
				applied += 1
			elif _contains_any(surface_name, ["head", "face", "skin"]):
				var head_material := _duplicate_or_new(source)
				_set_texture(head_material, "albedo_texture", HEAD_COLOR)
				_set_texture(head_material, "metallic_texture", HEAD_METALNESS)
				head_material.metallic = 0.12
				head_material.roughness = 0.82
				mesh_instance.set_surface_override_material(surface, head_material)
				applied += 1

	return applied


func _contains_any(value: String, terms: Array[String]) -> bool:
	for term in terms:
		if value.contains(term):
			return true
	return false


func _duplicate_or_new(source: Material) -> StandardMaterial3D:
	if source is StandardMaterial3D:
		return source.duplicate() as StandardMaterial3D
	return StandardMaterial3D.new()


func _texture_exists(path: String) -> bool:
	return ResourceLoader.exists(path)


func _set_texture(material: StandardMaterial3D, property_name: String, path: String) -> void:
	if _texture_exists(path):
		var texture := load(path) as Texture2D
		if texture != null:
			material.set(property_name, texture)


func _eye_normal(material: StandardMaterial3D) -> void:
	_set_texture(material, "normal_texture", EYE_NORMAL)
	material.normal_enabled = _texture_exists(EYE_NORMAL)
