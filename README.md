# PROJECT: AETHER

A mobile-first 3D open-world city prototype built with **Godot 4.4.1**.

## Current prototype

- Procedurally generated city blocks, roads, sidewalks, buildings and rooftop details.
- Directional sunlight, a procedural sky, ambient lighting and real-time shadows.
- Third-person character controller with keyboard and touch movement.
- Sprint control and an on-screen mobile HUD.
- Android ARM64 debug APK export.

## Build the APK

The repository includes a GitHub Actions workflow at `.github/workflows/android-apk.yml`.

1. Open the **Actions** tab.
2. Select **Build Android APK**.
3. Select **Run workflow** (or push a commit to `main`).
4. Open the completed workflow run.
5. Download the `PROJECT-AETHER-Android-APK` artifact.

The workflow installs Godot 4.4.1, its export templates, Java 17 and the Android SDK/NDK, validates/imports the project, exports a debug APK and uploads it as an artifact.

## Local development

Open the repository folder in Godot 4.4.1. The main scene is `scenes/main.tscn`.

Desktop controls: **WASD** to move, **Shift** to sprint and **Space** to jump. Android uses the on-screen controls.

## Scope

This is the first playable foundation, not a finished AAA game. The city is generated from primitive meshes; production character/vehicle assets, audio, missions, traffic simulation and optimization passes remain future work.
