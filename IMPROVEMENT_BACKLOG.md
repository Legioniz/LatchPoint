# Improvement Backlog

Items are not promises to implement immediately. Re-score them after inspecting the current game and confirming the core loop.

## P0 — Foundation and design clarity

- [ ] **Confirm the core game loop and design pillars.** Goal: define what makes LatchPoint distinct before choosing major mechanics. Acceptance: a one-page concept with player promise, moment-to-moment loop, win/fail states, progression and three to five design pillars. A neutral comparison of course-based surprise, precision challenge and compact exploration patterns was added to `RESEARCH_REGISTER.md` on 2026-11-13; the owner decision remains pending.
- [ ] **Establish reliable GitHub Actions validation.** Goal: catch import, parser, scene-load and physics-smoke failures on every relevant branch/PR. Acceptance: workflow completes on Godot 4.7.2 and logs are reviewed; fix any failures rather than weakening the test. Workflow variants remain inconsistent: main has no validation workflow; the foundation/movement descendants retain narrower branch filters and actions/checkout@v4, while PR #11 proposes catch-all filters and pinned Node 24-compatible actions on a separate branch. PR #13's branch-head run [44035218467](https://github.com/Legioniz/LatchPoint/actions/runs/44035218467) passed import, parse, physics and boot steps but still reported MP3/ObjectDB/StringName shutdown warnings after the physics process. Newer PR #14 run [44255399262](https://github.com/Legioniz/LatchPoint/actions/runs/44255399262) on its shared-verifier head passed both smoke processes with no matching Godot resource-retention diagnostics; the inherited workflow still emits the Node.js 20 deprecation warning for actions/checkout@v4. PR #14 is stacked on PR #8 and is not an integrated main/PR #11/#12/#13 result. The workflow is not yet integrated into main.
- [ ] **Resolve world presentation.** Goal: replace the temporary flat-color background and icon-shaped platform placeholders with a coherent, original art direction once the concept is confirmed. Acceptance: art style supports gameplay readability and does not obscure collision boundaries.

## P1 — Playable core and physics

- [ ] **Expand deterministic physics coverage.** Goal: test the current player and applicable collision edge cases with reproducible assertions. PR #7 adds the current-scene static-platform layer/player-mask contract check; PR #13 adds test-only 100-pixel-per-physics-tick floor, wall and ceiling probes. Those probes validate the synthetic CharacterBody2D fixture, not high-speed movement of the shipping player. Corners, slopes, one-way/moving platforms, spawn/respawn overlap, frame-rate consistency and real-player high-speed behavior remain open; add hazard/pickup/projectile cases only when those systems exist.
- [ ] **Tune player feel against the confirmed game loop.** Candidate controls: jump buffering, coyote time, variable jump height, air control and knockback. Acceptance: measured feel improvement, no unintended exploits, frame-step independence.
- [ ] **Audit all interactive collision geometry.** Goal: verify sprite/collision alignment and document layers/masks for players, platforms, hazards and interactables. Acceptance: visible collision-shape playtest and automated checks.
- [x] **Make options fully persistent.** Implemented on PR #6 with validated settings storage and automated persistence/integration tests. Manual desktop restart and native display behavior remain pending; the PR is still open and not integrated.
- [ ] **Finish pause and menu UX.** Goal: responsive layout, keyboard/gamepad focus, consistent transitions and meaningful disabled states. Acceptance: every control works or clearly explains why unavailable.

## P2 — Game systems (dependent on core-loop decision)

- [ ] **Items, tools and pickups.** Goal: introduce only items that create meaningful player decisions. Acceptance: pickup/trigger collision, duplicate protection, feedback, inventory/state changes and tests.
- [ ] **Power-ups and upgrades.** Goal: build balanced progression with explicit stack/expiry/unlock rules. Acceptance: UI, audio, save representation and edge-case tests are integrated.
- [ ] **World, enemies and hazards.** Goal: introduce reusable scenes and readable encounters. Acceptance: AI/state transitions, hitboxes, damage/cooldowns, difficulty pacing and collision regression tests.
- [ ] **Checkpoints and level progression.** Goal: make retry and progression understandable. Acceptance: correct respawn transforms, unlock rules and no soft-locks.

## P3 — Persistence, agents and release

- [ ] **Local save/load.** Goal: persist settings, checkpoints and progression with versioning. Acceptance: atomic writes, validation, backups, migrations, corrupted-save recovery and repeatable tests.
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

## Verified on downstream PR branches — not yet integrated

- [x] **Verify clean MP3 playback shutdown in both smoke-test processes (PR #8).** Godot 4.7.2 workflow run [43175060644](https://github.com/Legioniz/LatchPoint/actions/runs/43175060644) completed successfully; the job log contains the physics and boot smoke-test success messages without matching ObjectDB/MP3 shutdown warnings. Keep issue [#3](https://github.com/Legioniz/LatchPoint/issues/3) open until the dependent PR stack is integrated.
- [x] **Persist audio and fullscreen settings (PR #6).** Automated settings round-trip, validation and integration tests pass in the cited branch runs; manual desktop restart/fullscreen verification remains pending.
- [x] **Validate current static platform collision layers against the player mask (PR #7).** Automated assertion is present; slopes, one-way/moving platforms, corners, high-speed gameplay motion and respawn overlap remain untested.
- [x] **Add high-speed floor, wall and ceiling collision probes (PR #13).** Godot 4.7.2 [run 44035218467](https://github.com/Legioniz/LatchPoint/actions/runs/44035218467) passed import, tracked-GDScript parsing, physics smoke and boot smoke. The probes move 100 pixels per physics tick against 20-pixel-thick fixtures. This is test-only engine coverage, not validation of high-speed movement by the shipping player. The physics process still logs the open issue #3 MP3/ObjectDB/StringName warnings; keep that issue open.
- [x] **Consolidate audio shutdown verification (PR #14).** Both smoke-test entrypoints now use tests/audio_shutdown_verifier.gd while retaining separate process lifecycles and their different active-playback preconditions. Godot 4.7.2 [run 44255399262](https://github.com/Legioniz/LatchPoint/actions/runs/44255399262) passed import, parse, physics and boot; the full 494-line log shows mix resets after 12 physics frames and 3 boot frames at 44,100 Hz, without matching ObjectDB/resource/MP3/StringName diagnostics or Godot errors/warnings after either process. The inherited actions/checkout@v4 Node.js 20 deprecation warning remains. PR #14 is open/draft and stacked on PR #8; issue #3 remains open until the dependent changes are verified on an integrated head.

These downstream items are implemented and tested on their respective open branches; they are not claims that the changes are already present on `main`.

## 2026-11-20 — Downstream verification addendum

- [x] **Test the debounced Settings save flush on SceneTree exit (PR #15).** The boot smoke test now verifies that the 0.5-second Timer is pending, the file is not written before the debounce timeout, freeing the in-tree fixture invokes the exit-tree flush, and the saved value survives reload. Godot 4.7.2 run [44478777582](https://github.com/Legioniz/LatchPoint/actions/runs/44478777582) passed all workflow steps. This test is on an open draft branch based on PR #6's settings branch, not main. Its physics smoke-test process still emits the open issue #3 MP3/ObjectDB/StringName shutdown diagnostics.
- **Issue #3 comparison:** PR #14's shared mix-cycle verifier run [44255399262](https://github.com/Legioniz/LatchPoint/actions/runs/44255399262) has clean physics and boot shutdown logs; PR #15's physics path still waits only two process frames and reproduces retained audio diagnostics. Both branches have the identical `AUDIO.gd` blob SHA `bbfc914556569a979a71c3a313cb4fbb97829509`. The immediate difference is consistent with test-harness shutdown timing, but the exact engine-internal cause is not proven. Keep issue #3 open until the settings regression and shared verifier run together on an integrated head.
- PR #14 and PR #15 are divergent stacks (PR #15 is 2 commits ahead and 9 behind PR #14 from merge base `43eee75ba3d912142b1eccbdd7629a8448f180c4`). Coordinate integration; do not retarget, rewrite or merge either branch as part of this audit.


## 2026-11-21 — Combined settings/audio integration verification addendum

- [x] **Combine the Settings exit-tree regression with shared audio shutdown verification on one downstream head (PR #16).** PR #16 combines PR #15's in-tree debounce/exit-tree flush test with PR #14's shared test-only audio verifier. Final Godot 4.7.2 run [44689799965](https://github.com/Legioniz/LatchPoint/actions/runs/44689799965) passed resource import, tracked-GDScript parsing, physics/scene smoke and boot/settings smoke on head `481f62d5d3bbc13c3324b110bc1510ab451e2136`. The full log records mix resets after 9 physics frames and 12 boot frames (Dummy driver, 44,100 Hz) and no matching retained ObjectDB/MP3/StringName diagnostics or Godot errors/warnings after either process.
- **Integration limitation:** PR #16 is still a draft stacked on PR #14; its head compares to main as 96 commits ahead and 9 behind. It does not include PR #11's pinned Node 24 workflow, PR #12's remaining sidecar corrections or PR #13's high-speed collision probes. The workflow still emits the Node.js 20 deprecation notice for `actions/checkout@v4`. Issue #3 remains open until the stack reaches main and a main-based validation run is clean.
- **Current repository access finding:** GitHub reports the repository as public and the branch listing explicitly reports `main.protected=false`. No repository settings were changed. Owner confirmation is still required for visibility and branch-protection policy.
- **P0 remains:** the player promise, definitive core loop, win/fail states and design pillars are not approved. Do not add unrelated gameplay systems.


## P2 — Asset provenance and import hygiene

- [ ] **Confirm source and license of retained audio assets.** Repository history does not identify the source or license of `Tung.mp3`, `maj.mp3` and `yi.mp3`. Preserve the files until the owner confirms intended use and permission.
- [x] Corrected the three remaining MP3 import sidecars so each `deps/source_file` points to its root-level MP3. A deterministic smoke-test assertion validates all four sidecar paths and source-file existence.
