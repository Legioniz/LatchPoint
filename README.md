# LatchPoint

LatchPoint is an early Godot 4.7 2D game prototype. The repository currently contains a player controller, platform collision geometry, a main menu, a new/load menu, options, audio and a pause menu. The definitive core gameplay loop is still being established; future features must support a deliberate design goal rather than being added randomly.

## Run the project

1. Install Godot 4.7.x (standard build; the project currently uses GDScript).
2. Open `project.godot` in Godot.
3. Let Godot import the project's resources.
4. Run the project with **F6/F5** or the Run Project button.

Current scene flow:

`menu.tscn` → `new_load.tscn` → `Scene/main.tscn`

## Current controls

The player uses Godot's built-in input actions:

- `ui_left` / `ui_right`: horizontal movement
- `ui_accept`: jump
- `ui_cancel`: pause / resume while in gameplay
- Menus: built-in `ui_up` / `ui_down` support D-pad and left-stick navigation; `ui_accept` / `ui_cancel` also map Joypad A / B.

Review **Project Settings → Input Map** for the active key bindings.

## Interaction controls

- Move: Left / Right arrows or mapped horizontal controls.
- Jump: Space / Enter (built-in `ui_accept`).
- Interact: **E** on keyboard or **X** on a gamepad.
- The nearest available object within interaction range displays a contextual prompt.
- The gameplay sample includes a switch-operated gate and a one-shot Memory Shard pickup. The switch toggles the gate; collected items are tracked in the player's runtime inventory. Inventory is not yet persisted.

## Current status

- Player movement uses configurable speed, acceleration, friction and jump velocity.
- The game scene contains static collision platforms and a player collision shape.
- The pause menu is attached to the gameplay scene.
- Music and display settings are connected to the options screen.
- Master, Music and SFX volumes plus the fullscreen preference persist in `user://settings.cfg`.
- The fullscreen toggle restores native window decorations when returning to windowed mode.
- Load Game is intentionally disabled until a real gameplay save/load system exists.
- The current dark gameplay background is a safe fallback; final environment art awaits a confirmed visual direction.

## Development and validation

Read [DEVELOPMENT_PLAYBOOK.md](DEVELOPMENT_PLAYBOOK.md) before making substantial changes. Use [IMPROVEMENT_BACKLOG.md](IMPROVEMENT_BACKLOG.md) for priorities, [IMPROVEMENT_LOG.md](IMPROVEMENT_LOG.md) for completed work, [RESEARCH_REGISTER.md](RESEARCH_REGISTER.md) for external game/design/engine references, and [TESTING_GUIDE.md](TESTING_GUIDE.md) for repeatable checks.

The repository includes a headless smoke/physics test at `tests/physics_smoke_test.gd` and a GitHub Actions workflow at `.github/workflows/godot-validation.yml`. The physics smoke test covers the current player's acceleration, friction, grounded jump and airborne jump rejection in addition to scene loading, landing, and floor/wall/ceiling collision probes. The boot smoke test checks settings persistence and Audio/Settings synchronization in addition to menu loading and window-decoration restoration.

Run locally from the project root:

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/physics_smoke_test.gd
godot --headless --path . --script res://tests/boot_smoke_test.gd
```

A test is considered passed only when its command actually completes successfully. Headless checks do not replace hands-on playtesting, visual review or testing on the target hardware.
