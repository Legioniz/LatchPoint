# Improvement Backlog

Items are not promises to implement immediately. Re-score them after inspecting the current game and confirming the core loop.

## P0 — Foundation and design clarity

- [ ] **Confirm the core game loop and design pillars.** Goal: define what makes LatchPoint distinct before choosing major mechanics. Acceptance: a one-page concept with player promise, moment-to-moment loop, win/fail states, progression and three to five design pillars.
- [x] **Establish reliable GitHub Actions validation.** Goal: catch import, parser, scene-load and physics-smoke failures on every relevant branch/PR. Acceptance: workflow completes on Godot 4.7.2 and logs are reviewed; fix any failures rather than weakening the test. Verified on 2026-11-10 with the import, GDScript parse, expanded physics/movement and boot checks passing (run [42772488665](https://github.com/Legioniz/LatchPoint/actions/runs/42772488665)). The combined settings/audio integration branch also passed Godot 4.7.2 run [44689407205](https://github.com/Legioniz/LatchPoint/actions/runs/44689407205); issue #3 remains open until the stacked changes reach main.
- [ ] **Resolve world presentation.** Goal: replace the temporary flat-color background and icon-shaped platform placeholders with a coherent, original art direction once the concept is confirmed. Acceptance: art style supports gameplay readability and does not obscure collision boundaries.

## P1 — Playable core and physics

- [x] **Resolve MP3 playback references retained at smoke-test shutdown ([issue #3](https://github.com/Legioniz/LatchPoint/issues/3)).** Both independent smoke-test processes stop and clear their AudioStreamPlayer, assert that no playback/stream remains, observe an `AudioServer.get_time_since_last_mix()` reset within 120 process frames, and allow two more process frames for deferred cleanup. The combined settings/audio integration branch passed Godot 4.7.2 run [44689407205](https://github.com/Legioniz/LatchPoint/actions/runs/44689407205): physics observed the Dummy-driver mix reset after 7 process frames (44,100 Hz; initial next-mix estimate 0.0432 s), and boot observed it after 9 frames (44,100 Hz; initial estimate 0.0612 s). The complete verbose log contained no retained MP3/ObjectDB/StringName diagnostics or Godot errors after either process. Production audio behavior is unchanged; keep issue #3 open until the dependent stack reaches main.
- [x] **Consolidate smoke-test audio shutdown verification.** Keep the physics and boot processes independent while sharing one test-only helper for player-state assertions, bounded AudioServer mix observation and deferred cleanup. Acceptance: both existing smoke tests use the helper, preserve their different playback-start expectations, and pass the verbose Godot workflow without weakening existing checks.
- [x] **Lock down the current player movement baseline.** The physics smoke test now instantiates the real player scene and checks configured horizontal acceleration, friction, grounded jump velocity, gravity response, and rejection of a second jump while airborne. This is a regression baseline, not a claim that the game's final movement feel is approved. See the 2026-11-10 entry in `IMPROVEMENT_LOG.md`.
- [ ] **Expand deterministic physics coverage.** Goal: test walls, ceilings, corners, slopes, one-way platforms, moving platforms, high-speed motion, collision masks and respawn overlap. Acceptance: each test is reproducible and has a regression assertion. Current slices validate the real player's collision mask against enabled static platforms; floor, wall and ceiling contact; strict floor-first/wall-first corner order; a walkable slope and its floor normal; one-way platform approach from above and below; horizontal carry by an AnimatableBody2D; and a 6,000 px/s impact against a 4-pixel wall. Respawn overlap, broader slope-angle coverage, moving-platform reversal/rotation and additional high-speed trajectories remain open.
- [ ] **Tune player feel against the confirmed game loop.** Candidate controls: jump buffering, coyote time, variable jump height, air control and knockback. Acceptance: measured feel improvement, no unintended exploits, frame-step independence.
- [ ] **Audit all interactive collision geometry.** Goal: verify sprite/collision alignment and document layers/masks for players, platforms, hazards and interactables. Acceptance: visible collision-shape playtest and automated checks.
- [x] **Make options fully persistent.** Master/Music/SFX linear volumes and fullscreen preference now load from and save to `user://settings.cfg`, with validated defaults and debounced writes. Godot 4.7.2 CI passed on 2026-11-10 (run [42775181753](https://github.com/Legioniz/LatchPoint/actions/runs/42775181753)); native desktop restart/window behavior still needs manual verification. Gameplay save/load remains separate.
- [ ] **Finish pause and menu UX.** Goal: responsive layout, keyboard/gamepad focus, consistent transitions and meaningful disabled states. Acceptance: every control works or clearly explains why unavailable. Current slices add initial focus, explicit vertical navigation and standard gamepad A/B actions. This change replaces fixed-position menu controls with centered VBoxContainer layouts and adds automated bounds/overlap checks at 320x480, 640x360 and 1280x720. Broader transition polish, native visual review and physical-controller verification remain open.

## P2 — Game systems (dependent on core-loop decision)

- [x] **Establish reusable contextual interactions.** Added a nearest-target player sensor, E/X keyboard/gamepad action, contextual prompt, switch-linked gate, and one-shot pickup with duplicate inventory protection. Automated checks cover switch/door collision state and pickup behavior. Inventory UI, persistence, richer object feedback, interaction animations/audio, and physical-controller/manual readability checks remain open.

- [ ] **Items, tools and pickups.** Goal: introduce only items that create meaningful player decisions. Acceptance: pickup/trigger collision, duplicate protection, feedback, inventory/state changes and tests.
- [ ] **Power-ups and upgrades.** Goal: build balanced progression with explicit stack/expiry/unlock rules. Acceptance: UI, audio, save representation and edge-case tests are integrated.
- [ ] **World, enemies and hazards.** Goal: introduce reusable scenes and readable encounters. Acceptance: AI/state transitions, hitboxes, damage/cooldowns, difficulty pacing and collision regression tests.
- [ ] **Checkpoints and level progression.** Goal: make retry and progression understandable. Acceptance: correct respawn transforms, unlock rules and no soft-locks.

## P3 — Persistence, agents and release

- [ ] **Local save/load.** Goal: persist settings, checkpoints and progression with versioning. Acceptance: atomic writes, validation, backups, migrations, corrupted-save recovery and repeatable tests. This is gameplay-progress persistence and remains separate from the completed options-settings slice.
- [ ] **Export/import save package.** Goal: allow users to export and restore a compatible save. Acceptance: version metadata, integrity checks, clear locked-state semantics and graceful incompatibility handling.
- [ ] **ML-assisted playtesting.** Goal: evaluate a local agent only when a measurable objective and game-state interface exist. Acceptance: repeatable traces identify a bug or a measurable coverage gap; compare with deterministic and human tests.
- [ ] **Performance baseline and profiling.** Goal: establish frame-time, load-time, memory and physics budgets on target hardware. Acceptance: profiler evidence and before/after metrics for optimizations.
- [ ] **Release/export pipeline.** Goal: reproducible builds for the chosen platforms. Acceptance: clean export, launch verification, versioning and documented build steps.

## Resolved in the current foundation PR

- [x] Consolidated player horizontal movement so acceleration/friction are not overwritten by a second velocity calculation.
- [x] Routed New Game to the existing gameplay scene; disabled Load Game until save support exists.
- [x] Replaced the placeholder menu title.
- [x] Corrected the music path and synchronized the in-memory audio setting with the slider across scene changes.
- [x] Repaired pause-menu integration and missing callback targets.
- [x] Replaced a missing gameplay background reference with a temporary built-in color fallback.
- [x] Removed confirmed copied Git metadata and unreferenced empty prototype scripts/scenes after reference checks.
- [x] Fixed fullscreen/windowed switching so windowed mode restores native window decorations (separate follow-up branch).
