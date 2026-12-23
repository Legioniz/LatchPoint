# Testing Guide

## Requirements

- Godot 4.7.x standard build (CI pins 4.7.2).
- Open the repository root as a Godot project.
- Allow the editor to import resources before launching the game.

## Automated validation

Run from the repository root:

```sh
godot --headless --editor --path . --import
```

Parse every tracked GDScript file:

```sh
set -euo pipefail
while IFS= read -r script; do
  godot --headless --path . --check-only --script "res://$script"
done < <(git ls-files '*.gd' | sort)
```

Run the deterministic scene, physics and player-movement smoke test:

```sh
godot --headless --path . --verbose --script res://tests/physics_smoke_test.gd
```

Run the menu boot, settings-persistence and display regression test:

```sh
godot --headless --path . --verbose --script res://tests/boot_smoke_test.gd
```

The physics smoke test checks required scene loading, gameplay player landing, solid floor, wall, and ceiling probes, plus a concave floor-wall corner fixture. The test-only `physics_probe.gd` accumulates floor/wall/ceiling contact flags across physics ticks and records the first physics tick for each contact. The corner fixture tests diagonal approaches in both floor-first and wall-first order, asserts that the intended surface is contacted on an earlier tick, and checks that both surfaces are contacted without more than 1 pixel of penetration. It also instantiates the real `Scene/player.tscn` in an isolated floor fixture and checks:

- Horizontal acceleration against the configured movement rate.
- Horizontal friction after releasing right movement.
- Grounded jump velocity against the configured jump value.
- Gravity increasing vertical velocity after the jump.
- A second jump press does not reset vertical velocity while the player is airborne.

The real gameplay scene is also checked for a collision-layer contract: every enabled `StaticBody2D` platform must have a non-zero collision layer with at least one bit included in the player's `collision_mask`. The assertion uses bitwise overlap rather than assuming a specific layer number. This covers the current static platforms only; it does not claim coverage for hazards, one-way platforms, moving platforms, or future interactables.

These are regression checks for the current controller, not a final movement-feel approval. The corner assertions verify the expected order using the first physics tick on which each contact is observed. Both contacts must occur on distinct ticks in the expected order; simultaneous first contact fails the order-specific regression. Slopes, one-way platforms, moving platforms, hazards, high-speed gameplay movement, and respawn overlap remain untested.

## Settings persistence diagnostics

The boot smoke test uses an isolated `user://latchpoint_settings_smoke_test.cfg` file and removes it after the assertions. It checks:

- First-run defaults when no settings file exists.
- Music-volume and fullscreen save/reload round trips.
- Safe recovery when stored values have the wrong type.
- Clamping of out-of-range numeric audio values.
- Synchronization between the Audio and Settings autoloads.
- Windowed-mode restoration of the borderless flag.

The runtime settings file is `user://settings.cfg`; it is separate from gameplay-progress save data. Audio slider changes are applied immediately and disk writes are debounced. Pending settings are flushed when the Settings autoload exits.

## Audio shutdown diagnostics

- Run both smoke-test commands with `--verbose` and inspect the complete process output after each process, not just the exit code.
- Both processes must stop and clear their AudioStreamPlayer, assert that no playback or stream remains, observe a reset in `AudioServer.get_time_since_last_mix()` (maximum 120 process frames), and allow two more process frames for main-thread cleanup. Each process has an independent AudioServer lifecycle.
- Godot headless mode selects the Dummy audio driver. A missing mix-age reset is a test failure.
- In final Godot 4.7.2 run [43174879566](https://github.com/Legioniz/LatchPoint/actions/runs/43174879566), the physics process observed a mix reset after 10 frames and the boot process after 2 frames (Dummy driver, 44,100 Hz). The complete verbose job log contains no retained MP3/ObjectDB warnings, `ERROR` or `WARNING` lines after either process. Issue [#3](https://github.com/Legioniz/LatchPoint/issues/3) is resolved on this branch; leave it open until the stacked change is integrated.
- After consolidating the shared verifier, run [44255209541](https://github.com/Legioniz/LatchPoint/actions/runs/44255209541) passed both independent processes: physics observed the Dummy-driver mix reset after 9 frames and boot after 13 frames (44,100 Hz). The complete process output contains no retained MP3/ObjectDB/StringName diagnostics or Godot errors. The inherited checkout action still emits a Node.js 20 deprecation warning; see PR #11.


The shutdown contract is implemented once in `tests/audio_shutdown_verifier.gd`. Each smoke-test process invokes it independently: the physics test requires background playback to have started, while the boot test verifies cleanup without imposing that extra precondition. Keep the per-process calls; one process cannot clean up another process's AudioServer state.

## Manual display and audio-settings check

Headless checks cannot confirm how each operating system changes display modes or draws native window decorations. On each supported desktop platform:

1. Launch LatchPoint and confirm it starts in a normal window with a title bar and native decorations on first run.
2. Open Options and enable **Fullscreen**. Confirm the game covers the display.
3. Disable **Fullscreen**. Confirm the game returns to a normal decorated window.
4. Move and resize the window to confirm native window controls are available.
5. Change the Music volume, close the game normally, restart it, and confirm the chosen volume is restored.
6. Restart after selecting Fullscreen and confirm the selected preference is restored. Headless checks do not prove native window-mode behavior.

Record the operating system, display setup, Godot version, and observed result in the improvement log. Do not mark platform-specific manual verification complete based only on headless CI.

## Physics debugging

- Enable **Debug → Visible Collision Shapes** in the running editor/game.
- Compare the player sprite with its CollisionShape2D.
- Reproduce floor, wall, ceiling, and both floor-first/wall-first concave corner approaches using the existing smoke test before changing movement or collision geometry.
- Add a deterministic regression case whenever a physics defect is fixed.
- Record scenarios not exercised by automation as unverified.

## Agent and performance testing

No reinforcement-learning agent is currently part of the project. Use deterministic or seeded scripted input tests where a measurable objective exists; do not label those tests as machine learning.

Do not claim performance improvements without recording comparable before/after measurements on the same target hardware and project state.

## Settings persistence lifecycle regression

The boot smoke test covers both the settings data rules and the real debounce/teardown path:

- Missing file uses safe defaults.
- Valid audio/display values survive a ConfigFile save/reload round trip.
- Invalid value types and out-of-range audio values recover to validated defaults.
- Music bus changes synchronize with the Settings autoload.
- An in-tree Settings fixture starts its 0.5-second debounce Timer; the test verifies the file is still absent before the timer can process.
- Freeing that fixture invokes the exit-tree callback. The test reloads the isolated file and verifies the latest preference was flushed.

The temporary file is user://latchpoint_settings_smoke_test.cfg and is removed after the test. This is an in-process lifecycle test, not a separate-process application restart test. Keep manual desktop fullscreen/restart verification separate from headless CI.


## Combined settings/audio lifecycle integration

The integration branch combines the settings lifecycle regression with the shared audio shutdown verifier:

- The physics smoke test requires that background playback started before shutdown.
- The boot smoke test retains its settings debounce/exit-tree, audio-settings synchronization, and display-decoration checks.
- Both tests stop and clear the AudioStreamPlayer, verify no stream/playback remains, observe a mix-age reset within 120 process frames, and wait two additional process frames.
- Each smoke-test command is a separate Godot process. Inspect the complete verbose log after each process; a successful exit code alone is not sufficient evidence of clean shutdown.
- The settings test continues to use and remove only its isolated `user://latchpoint_settings_smoke_test.cfg` file.

Godot 4.7.2 run [44689407205](https://github.com/Legioniz/LatchPoint/actions/runs/44689407205) verified the combined branch: physics observed a Dummy-driver mix reset after 7 process frames and boot after 9 frames, both at 44,100 Hz. The full verbose log contained no retained ObjectDB/MP3/StringName diagnostics after either process. Issue [#3](https://github.com/Legioniz/LatchPoint/issues/3) remains open until the dependent stack reaches the default branch. Do not suppress retention diagnostics.


## Menu keyboard/controller focus regression

The boot smoke test now dispatches keyboard events through the viewport and checks the existing menu flow:

- Main menu starts on Play and follows Play → Settings → Quit with Up/Down.
- New/load menu starts on New Game; disabled Load Game remains disabled and cannot receive focus.
- Options starts on the Music slider and follows Music → Fullscreen → Return.
- Escape opens the pause menu and focuses Resume.
- Pause navigation follows Resume → Return To Menu → Quit.
- Space activates the focused Resume control, hides the pause menu and unpauses the SceneTree.

The test uses the built-in Godot UI actions mapped from arrow keys, Escape and Space. The corresponding built-in actions also support controller navigation when a gamepad is connected, but this CI test simulates keyboard events only.

Run with the existing boot smoke command:

```sh
godot --headless --path . --verbose --script res://tests/boot_smoke_test.gd
```

Godot 4.7.2 run [44880365084](https://github.com/Legioniz/LatchPoint/actions/runs/44880365084) passed the resource import, tracked-GDScript parse, physics and boot smoke-test workflow with these focus assertions enabled.

Headless CI verifies focus ownership and navigation logic, not the visible focus style, mouse usability, native desktop window behavior, or physical gamepad hardware. Perform those checks manually on supported targets before marking the full menu UX backlog item complete.


## Gamepad menu navigation regression

The boot smoke test also verifies the controller path using synthetic Joypad button events:

- Joypad A is present on the built-in `ui_accept` action for all devices.
- Joypad B is present on the built-in `ui_cancel` action for all devices.
- D-pad Up/Down follows the configured focus paths on the main, options and pause menus.
- D-pad navigation cannot focus the disabled Load Game button.
- Joypad B opens and closes the pause menu through `ui_cancel`.
- Joypad A activates the focused Resume button through `ui_accept`.

The test sends both press and release events for each synthetic button. Run it through the existing boot command:

```sh
godot --headless --path . --verbose --script res://tests/boot_smoke_test.gd
```

Synthetic events verify the project's InputMap and Control behavior. They do not verify physical controller hardware, SDL controller mappings, analog dead-zone behavior, platform-specific button labeling, or native desktop focus visuals. Perform those checks manually before declaring controller UX complete.


Godot 4.7.2 run [44997848266](https://github.com/Legioniz/LatchPoint/actions/runs/44997848266) passed resource import, every tracked GDScript parse check, physics/scene smoke tests and the boot smoke test with synthetic D-pad/A/B events enabled. The verbose log recorded Dummy-driver audio mix resets after 11 process frames in both test processes (44,100 Hz); no retained MP3/ObjectDB/StringName diagnostics or Godot errors followed. The only workflow warning was the existing `actions/checkout@v4` Node.js 20 deprecation notice (tracked by PR #11).


## Responsive menu layout regression

The dedicated layout test loads the main, new/load, options and pause menus in isolated SubViewports at three representative sizes:

- 320x480 — compact portrait.
- 640x360 — compact landscape.
- 1280x720 — desktop.

For each menu, it verifies that every primary content/interactive control has a non-zero rect, remains within the viewport bounds and does not overlap the other listed controls. The pause menu is explicitly shown after its normal _ready() hide behavior so its overlay content is checked too.

Run from the project root:

```sh
godot --headless --path . --verbose --script res://tests/menu_layout_test.gd
```

The test is also part of .github/workflows/godot-validation.yml. After freeing its temporary SubViewports, it invokes the shared tests/audio_shutdown_verifier.gd helper for the Audio autoload; inspect the full verbose process log for retained resources as well as the test result. It verifies Control geometry and container reflow; it does not verify fonts at every DPI, native desktop window resizing, safe areas on physical mobile devices, touch usability, or physical controller visuals. Those remain manual checks.


Godot 4.7.2 run [45344414253](https://github.com/Legioniz/LatchPoint/actions/runs/45344414253) passed the responsive layout test and all existing validation steps. The verbose log records the layout test's shared audio shutdown on the Dummy driver at 44,100 Hz (initial next-mix estimate 0.0127 s; observed reset after 2 process frames), with no retained MP3/ObjectDB/StringName diagnostics or Godot errors/warnings. The inherited actions/checkout@v4 Node.js 20 deprecation warning remains tracked by PR #11.


## Integrated floor-wall corner regression

The responsive-menu integration branch retains the existing menu, focus, gamepad, settings and audio checks while adding test-only floor-wall corner coverage:

- The physics probe records whether floor, wall and ceiling contacts occurred at any point during its run.
- A concave corner fixture uses two orthogonal rectangle shapes on one StaticBody2D.
- The test drives the probe diagonally from both floor-first and wall-first starting positions.
- The probe records the first physics tick for floor and wall contact; each case asserts that its named surface is contacted on an earlier tick than the other surface.
- Both contacts must be observed in each run, and the final probe bounds must remain outside both surfaces within a 1-pixel tolerance.
- Simultaneous first contact fails the order-specific regression because it cannot establish the intended approach order.

Godot 4.7.2 run [51217839764](https://github.com/Legioniz/LatchPoint/actions/runs/51217839764) passed resource import, all tracked-GDScript parsing, physics/scene smoke, boot/settings/gamepad smoke, and responsive-menu layout validation. All three smoke-test processes observed a Dummy-driver mix reset at 44,100 Hz: physics after 13 process frames, boot after 8, and menu layout after 4. The complete verbose log contained no retained ObjectDB/MP3/AudioStreamPlaybackMP3/StringName diagnostics and no Godot ERROR/WARNING lines after any process. The inherited actions/checkout@v4 Node.js 20 deprecation warning remains non-fatal and is tracked separately by PR #11.

Local Godot execution was unavailable in this environment. Native desktop resizing, physical controller behavior, touch interaction, visible collision-shape review and performance profiling were not performed.


### First-contact order assertion — final validation

The probe now records the first physics tick on which floor, wall and ceiling contacts are classified. The floor-first fixture requires the floor tick to be strictly earlier than the wall tick; the wall-first fixture requires the reverse. Equal first-contact ticks fail the test.

Godot 4.7.2 run [51218645713](https://github.com/Legioniz/LatchPoint/actions/runs/51218645713) passed resource import, all GDScript parsing, physics/scene smoke (including the strict first-contact-order assertions), boot/settings/gamepad smoke, and responsive-menu layout validation at 320x480, 640x360 and 1280x720. The physics, boot and menu-layout processes each completed audio shutdown verification; the full verbose log contained no retained ObjectDB/MP3/StringName diagnostics or Godot ERROR/WARNING lines. The existing non-fatal checkout action Node.js 20 deprecation warning remains.


## Extended deterministic physics regressions

The physics smoke test now includes isolated fixtures for:

- **Slope:** a convex polygon ramp must be classified as a floor, and the returned floor normal must be non-vertical while still pointing upward.
- **One-way platform:** a probe falling from above must land; a probe moving upward from below must pass through without floor, wall or ceiling contact.
- **Moving platform:** an AnimatableBody2D with physics synchronization must carry a grounded probe when translated horizontally.
- **High-speed wall impact:** a probe moving at 6,000 px/s must register contact with a 4-pixel-thick wall and remain outside its collision boundary.

Run the complete physics suite with:

```sh
godot --headless --path . --verbose --script res://tests/physics_smoke_test.gd
```

These are deterministic test fixtures, not production mechanics. They do not change the player controller, platform scenes or collision configuration. They do not cover every slope angle, moving-platform rotation, platform reversal, one-way edge cases, arbitrary frame rates, or all high-speed diagonal trajectories. Manual visible-collision-shape inspection remains necessary.


## Player interaction system

The player owns a dedicated Area2D sensor on collision mask 2. Reusable Interactable areas are monitorable on collision layer 2 and expose a prompt, availability check and interaction method. The player selects the nearest valid candidate within the configured radius, displays a contextual prompt, and accepts E (keyboard) or X (gamepad). The interaction sensor does not alter the player's physical collision mask.

The gameplay scene includes a ToggleSwitch linked by NodePath to an InteractableDoor and a one-shot InteractablePickup. The door's collision shape is disabled while open and restored while closed. Pickups call the actor's inventory contract and free themselves after successful collection; duplicate item IDs are rejected by the player inventory.

Run the interaction regression independently:

```sh
godot --headless --path . --verbose --script res://tests/interaction_smoke_test.gd
```

The test covers runtime input registration, required player nodes, switch/door state and deferred collision changes, pickup inventory updates, and duplicate collection rejection. It does not replace manual keyboard/gamepad playtesting, interaction-range visual review, prompt readability at different resolutions, or future inventory UI/save integration.
