# LatchPoint

**LatchPoint** is an early 2D platform-game prototype built with Godot Engine 4.7. The repository contains a player scene and movement controller, platform test environment, menu/pause/options scenes, audio controls, and imported visual/audio assets. The definitive gameplay loop is still being established; major mechanics should remain evidence-led and scoped to a clear player experience.

## Open the project

1. Install Godot **4.7** (standard build; the project uses GDScript).
2. Clone or download this repository.
3. Open the repository's `project.godot` file in the Godot Project Manager.
4. Let Godot import the resources, then run the configured main scene.

The project currently uses the Godot Forward+ renderer and built-in input actions.

## Current controls

| Action | Input |
|---|---|
| Move left / right | `ui_left` / `ui_right` |
| Jump | `ui_accept` (typically Space or Enter) |
| Pause / resume | `ui_cancel` (Escape by default) |
| Menu navigation | `ui_up` / `ui_down`, then `ui_accept` / `ui_cancel` |

Review **Project Settings → Input Map** for the active bindings.

## Included systems

- Main menu, New Game / Load Game screen, options screen and pause menu.
- Player `CharacterBody2D` controller with configurable horizontal acceleration, friction, gravity and jump velocity.
- Follow camera with smoothing and static platform collision geometry.
- Audio autoload, music controls and fullscreen/windowed display handling.
- Persisted Master, Music and SFX levels plus fullscreen preference in validated `user://settings.cfg`.
- Headless scene, movement, physics, settings-persistence, menu-focus and boot regression tests.
- Menus establish deferred initial keyboard focus and explicit up/down navigation; disabled Load Game stays out of the focus order.
- Fullscreen/windowed switching restores native window decorations in windowed mode.

Load Game remains disabled until a real save/load flow exists. The project is a prototype, not a finished or release-ready game.

## Project direction and contributor guidance

Start with [AGENTS.md](AGENTS.md) for contributor rules and required reading.

- [PROJECT_CHARTER.md](PROJECT_CHARTER.md) — confirmed scope and unresolved design decisions.
- [BOT_TASK_BOARD.md](BOT_TASK_BOARD.md) — prioritized tasks, dependencies and acceptance criteria.
- [ARCHITECTURE.md](ARCHITECTURE.md) — scene and system relationships.
- [FILE_STRUCTURE.md](FILE_STRUCTURE.md) — file placement and safe relocation rules.
- [ISSUE_REGISTER.md](ISSUE_REGISTER.md) — evidence-based defects and investigations.
- [DAILY_QA_LOG.md](DAILY_QA_LOG.md) — repository health and audit history.

## Development and validation

Read [DEVELOPMENT_PLAYBOOK.md](DEVELOPMENT_PLAYBOOK.md) before substantial changes. Use [IMPROVEMENT_BACKLOG.md](IMPROVEMENT_BACKLOG.md) for priorities, [IMPROVEMENT_LOG.md](IMPROVEMENT_LOG.md) for completed work, [RESEARCH_REGISTER.md](RESEARCH_REGISTER.md) for technical/design references, and [TESTING_GUIDE.md](TESTING_GUIDE.md) for repeatable checks.

The repository includes a headless physics smoke test at `tests/physics_smoke_test.gd` and a GitHub Actions workflow at `.github/workflows/godot-validation.yml`. A successful test exit is necessary but does not replace manual playtesting, visual review or target-hardware verification.

Run the baseline checks from the project root:

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/physics_smoke_test.gd
godot --headless --path . --script res://tests/boot_smoke_test.gd
```

## Repository hygiene

Godot's generated `.godot/` cache and Android export output are ignored. Keep editor caches, local logs and operating-system metadata out of commits. Preserve the `.uid` and `.import` files that belong to project assets.
