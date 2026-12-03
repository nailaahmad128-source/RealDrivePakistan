# Real Drive Pakistan
**Developed by Mido Studio**

A Godot 4 Android-oriented driving simulator prototype.

## Current foundation
- Project and scene structure established
- Lightweight test road and placeholder roadside buildings
- Basic player vehicle controller
- Accelerate, brake, steering and reverse motion
- P / R / N / D gear selector
- Engine start/stop, fuel consumption and saved vehicle state
- Headlights
- Four camera modes (rear, cockpit-position, side, front)
- Touch controls and telemetry HUD
- Simulated day/night lighting

## Controls
- W / Up: accelerate
- S / Down: brake
- A / Left and D / Right: steer
- E: engine start/stop
- 1, 2, 3, 4: P, R, N, D
- L: headlights
- Space: handbrake
- HUD buttons: touch controls, camera, gears and save

## Open locally
1. Install Godot 4.3 or newer.
2. Open `project.godot`.
3. Press Play.

## Build status and honest limitations
This is the first source foundation, not a completed realistic game or Play Store release.
The vehicle is placeholder geometry with arcade-style CharacterBody3D movement. It is not yet a production vehicle physics simulation.
The cockpit camera is only a camera position; a detailed dashboard/interior is not yet modelled.
Collision damage, repair, indicators, horn, realistic audio, driver photo avatars, passenger system, real Islamabad map, political decals, screen recording, AdMob and final Android export signing are not implemented yet.
The project has not been run in the Godot editor or on a physical Android device in this environment. Validate and fix any engine-version issues before release.

## Development roadmap
1. Verify project opens and runs in Godot 4.
2. Tune vehicle movement and camera on Android.
3. Add wheel/suspension physics and detailed vehicle model.
4. Add damage, repair, indicators, horn and audio.
5. Add garage, custom plates and user-selected flag/decals.
6. Create a small accurately referenced Islamabad map area.
7. Add day/night, traffic, weather and rural areas.
8. Add driver/passenger customization and screen recording with Android consent.
9. Add ads only after gameplay and privacy review.
10. Configure Android export templates, signing and Play Store testing.


## Stage 2 environment block

The current prototype adds procedural Pakistan-inspired village houses, roadside trees, street-lamp poles, and distant low-poly mountain forms. These are greybox/prototype assets, not final photorealistic art. Street lights are currently visual fixtures; night-time light activation and optimized baked lighting are planned for a later pass.
