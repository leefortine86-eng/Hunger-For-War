# Enemy Soldier PBR Texture Setup

The enemy GLB now has a material setup pass in `scripts/enemy_texture_materials.gd`.
It matches imported mesh/material names containing `head`, `face`, `skin`, `eye`, `pant`, `trouser`, `leg`, or `mask` and assigns the corresponding PBR maps.

## Required texture files

Copy the supplied texture pack into the project root so these exact paths exist:

- `assets/textures/enemy/Head-Color.jpg`
- `assets/textures/enemy/Head-Metalness.jpg`
- `assets/textures/enemy/Eye_Normal.webp`
- `assets/textures/enemy/SpecialForce-Pant-Color.jpg`
- `assets/textures/enemy/SpecialForce-Pant-Normal.jpg`
- `assets/textures/enemy/SpecialForce-Mask-Roughness.jpg`
- `assets/textures/enemy/SpecialForce-Mask-Normal.webp`
- `assets/textures/enemy/SpecialForce-Mask-Metalness.webp`

Open the project in Godot 4.7.2 and let the editor import the textures. The material pass is called from `scripts/enemy.gd` when the imported enemy soldier GLB is instantiated. If a particular imported surface uses a different name, its material is left unchanged rather than applying the wrong map.

## Map assignments

- Head/face: albedo + metalness
- Eyes: normal
- Pants/trousers/legs: albedo + normal
- Mask/face covering: normal + roughness + metalness
