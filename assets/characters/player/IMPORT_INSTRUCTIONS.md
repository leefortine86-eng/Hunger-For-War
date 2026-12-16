# Player Soldier Asset

Place the supplied `Militry.glb` file in this folder:

`assets/characters/player/Militry.glb`

The player scene now includes `scripts/player_soldier_visual.gd`, which loads this GLB at runtime, fits its imported bounds to the player capsule height, and puts the full-body mesh on render layer 2 so the first-person camera does not clip through the soldier.

## Verified source package

- GLB file: `Male Military Soldier/Model/Militry.glb`
- One skinned mesh
- One 65-joint skin
- Three imported animation clips: `0_T-Pose`, `mixamo.com`, and `mixamo.com.001`
- Three embedded image textures in the GLB

The animation clip names are preserved exactly. Their gameplay roles have not been verified, so no walk/run/idle mapping is assumed yet.

## Import

1. Copy `Militry.glb` into this folder.
2. Open the Godot project and let the GLB import finish.
3. Run the main scene. The first-person camera and existing weapon/HUD controls remain unchanged.
4. Check the Output panel for import or rig warnings.
5. Preview the three clips in the imported scene before assigning them to locomotion states.

The full-body mesh is hidden from the first-person camera to prevent head/torso clipping. The current first-person weapon presentation remains the existing camera-mounted weapon. Dedicated first-person arms and authored movement/weapon animation blending are a follow-up task.
