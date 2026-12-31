# Worldline: Beyond Borders

Procedural 3D mobile open-world sandbox foundation for Godot 4.5.1.

## Automated Android build
Pushes to `main`, pull requests targeting `main`, and manual dispatch run `.github/workflows/build-android.yml`. The runner installs Blender, generates GLB assets, imports the Godot project headlessly, and exports a debug APK. Download the APK from the successful workflow's Artifacts section.

## Included
- Blender procedural GLB factory: humanoid rig hierarchies, modular cars, police cruiser, weapons and interior props.
- Game state, JSON save/load and synthesized radio autoloads.
- Five-district procedural island generator and reusable four-type interior factory.
- Mobile asphalt, ocean, facade and vehicle paint shaders.
- Runtime resolution, shadow and FPS settings UI.
- Android arm64 export configuration.

## Run the asset factory
```sh
blender --background --factory-startup --python tools/generate_models.py
```

## Current engineering scope
This is a procedural project foundation, not a finished commercial GTA-scale game. The Blender humanoids contain named armature bones and separate mesh parts, but do not yet have production-weighted animation clips. Interior factories create room geometry and emit interaction requests; complete store transactions, garage repair flow, and safehouse wardrobe UI still need game-specific handlers. Aircraft flight, advanced police escalation, traffic/pedestrian navigation, full mobile contextual HUD, missions, and validated device performance are not yet complete. A successful CI build verifies import/export, not gameplay quality or a guaranteed 60 FPS.
