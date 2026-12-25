# Research Register

Initial baseline checked 2026-11-09; subsequent entries include their own check dates. Re-check sources when a design decision depends on an API or current implementation detail.

## Game-feel and player-control references

### Celeste — Maddy Thorson, developer-authored notes
- Source: https://www.maddymakesgames.com/articles/celeste_and_forgiveness/
- Scale: commercially released indie precision platformer.
- Observed design principles: coyote time, jump buffering, reduced gravity near the jump apex while jump is held, and corner correction are used to make platforming feel more forgiving and controllable.
- Potential LatchPoint application: evaluate input forgiveness only after the intended jump/interaction loop is defined. Measure whether it improves control without undermining challenge.
- Do not copy proprietary implementation or claim that every technique belongs in LatchPoint by default.

### Flick! — open-source Godot 4.x 2D platformer
- Source: https://github.com/codernunk/flick
- Scale: small independent/open-source game.
- Observed design principle: the game's identity is built around a distinct directional-launch ability. Its project also separates scenes and documents code/art licenses.
- Potential LatchPoint application: make one clear mechanic central to the player's decisions; keep reusable character/world elements modular.
- License note: the repository describes MIT-licensed source code and CC-BY-4.0 assets. Inspect the exact asset and attribution terms before reuse. No Flick code or assets are imported by this project.

### Joey's Slimeventure — open-source Godot 4.7 platformer
- Source: https://github.com/PondSec/JoeysSlimeventure
- Scale: actively developed independent game.
- Observed design principles: handcrafted pixel art is combined with procedural cave generation; public development separates stable `main` from an active development branch; the project emphasizes testable, documented PRs.
- Potential LatchPoint application: separate experimental development from stable releases and use procedural systems only when they improve replayability without making levels feel arbitrary.
- No code or assets are imported by this project.

### Out Of Reach — small game-jam puzzle platformer
- Source/devlog: https://bulldozerdev.itch.io/out-of-reach/devlog/1742901/out-of-reach-is-now-open-source
- Date noted by source: 2026-10-31.
- Scale: University of Waterloo Spring 2026 game-jam prototype.
- Observed design principle: a simple spatial rule (platforms moving away from the player) and gravity zones can carry a compact puzzle-platforming idea.
- Potential LatchPoint application: prototype one mechanic in a small playable level before expanding content. Verify license and project terms before reuse.
- This is a design reference only; no source or asset reuse is implied.

## Engine, physics and test references

### Godot 4.7 — CharacterBody2D movement and collision
- Source: https://docs.godotengine.org/en/4.7/tutorials/physics/using_character_body_2d.html
- Relevant points: `CharacterBody2D` is manually controlled; movement belongs in `_physics_process`; `move_and_slide()` is appropriate for many platformer situations; `move_and_collide()` returns collision information for custom responses; slide collisions can be inspected after movement.
- Project application: use physics APIs with a deliberate response model and test collision cases in the running project.

### Godot command-line validation
- Source: https://docs.godotengine.org/en/latest/tutorials/editor/command_line_tutorial.html
- Relevant points: headless import and command-line execution can be used in CI; `--import` performs project resource import; headless runs can execute scripts and projects without opening a game window.
- Project application: the initial GitHub Actions workflow imports the project and runs a deterministic smoke/physics test.

### GdUnit4
- Source: https://godot-gdunit-labs.github.io/gdUnit4/latest/
- Relevant points: supports Godot 4.x GDScript/C# unit and scene testing, test discovery, parameterized/fuzz testing, scene input simulation and CI reports.
- Project application: evaluate it when the test suite expands. A lightweight built-in harness is used first to avoid adding a framework before its value is proven.

### Godot setup action for CI
- Source: https://github.com/chickensoft-games/setup-godot
- Relevant points: installs Godot 4.x on GitHub Actions Linux/macOS/Windows runners and supports standard builds without .NET.
- Project application: install Godot 4.7.2 in the repository validation workflow.

## Decision rule

The references are inspiration and technical evidence, not a feature checklist. Each adopted pattern must be tied to the LatchPoint design pillars, implemented originally, tested and recorded in the improvement log. No external code, art, sound, level or character is copied by this register.

## 2026-11-13 — Core-loop reference comparison (decision support only)

**Scope:** LP-DES-001 asks for a comparison of larger/commercial and smaller/independent games before the product owner chooses LatchPoint's player promise. This entry compares three distinct 2D/traversal design patterns. It does not select a genre or authorize a mechanic.

### Super Mario Bros. Wonder — Nintendo, large commercial 2D platformer
- Sources: Nintendo's official developer interview (Japanese, published 2023-10-18): https://www.nintendo.com/jp/interview/aqmxa/index.html
- Scale/context: a major, long-running commercial side-scrolling platform series. The official interview is in Japanese; the findings below are an English paraphrase. It identifies Wonder Flower as a trigger for substantial changes to the play of an individual course.
- Observed design principle: the developers describe wanting each course to contain at least one moment that surprises or delights players, and describe cross-discipline ideation followed by prototyping. They also discuss keeping familiar world rules trustworthy while presenting unusual changes as a distinct "Wonder" event.
- Potential LatchPoint application: if the owner chooses authored course-based play, a small first slice could center on one readable course-specific twist while keeping basic movement and collision rules consistent.
- Trade-offs: course-by-course novelty requires a steady supply of original ideas and authored content; Nintendo's team size and production budget are not a realistic scope template for this prototype.
- License/IP note: the game, interview text, characters, visuals, audio and level designs are proprietary. The interview was used as design research only. No text, code, characters, assets or level layouts were copied.

### Celeste — Maddy Thorson / Extremely OK Games, commercial precision platformer
- Source: developer-authored technical/design notes: https://www.maddymakesgames.com/articles/celeste_and_forgiveness/
- Scale/context: commercially released precision platformer; the source is written by a developer and documents moment-to-moment movement affordances.
- Observed design principle: coyote time, jump buffering, jump-apex gravity adjustment, corner correction and other small timing/position allowances widen the window for successful player input. The author summarizes these as small favors that make a demanding game feel more forgiving.
- Potential LatchPoint application: if the owner chooses precision traversal, assess input forgiveness as a control-quality tool after a baseline challenge exists; do not add every technique automatically.
- Trade-offs: these techniques tune an already-defined jump/dash loop; they do not themselves define a game's player promise, progression or level structure.
- License/IP note: the article and game are copyrighted. The notes are descriptive research only; no proprietary implementation or assets are reused.

### A Short Hike — Adam Robinson-Yu, small independent exploration game
- Sources: official game site https://ashorthike.com/ ; Steam feature description https://store.steampowered.com/app/1055540/A_Short_Hike/ ; GDC 2020 postmortem https://www.gdcvault.com/play/1028679/Independent-Games-Summit-Crafting-A
- Scale/context: independent game by Adam Robinson-Yu; the GDC session describes a deliberately small project and an initial release developed within a four-month deadline.
- Observed design principle: the public game description frames a summit as the broad goal while allowing players to choose paths, explore at their own pace, discover hidden treasures, meet other hikers and take optional activities. Collectibles can support reaching new heights, so exploration rewards also extend traversal.
- Potential LatchPoint application: if the owner chooses exploration, a compact connected space with a visible destination, optional detours and a small number of traversal rewards can create meaningful route choice without requiring a large world.
- Trade-offs: the game is a 3D/isometric exploration experience, not a direct 2D platformer template. Its appeal depends on landmark placement, world readability and optional content; those costs should be considered before choosing an exploration loop.
- License/IP note: the game, art, writing, characters, soundtrack and world are proprietary. The official site, store description and GDC session were used as research only; no assets, code, text or map layouts are reused.

### Godot Engine demo projects — open-source technical comparison
- Sources: repository https://github.com/godotengine/godot-demo-projects ; 2D platformer player script https://github.com/godotengine/godot-demo-projects/blob/master/2d/platformer/player/player.gd
- Scale/context: official Godot demonstration/template projects; the repository states that its demos are distributed under the MIT license.
- Observed technical pattern: the 2D platformer example uses `CharacterBody2D` and separates player, level and collectible responsibilities into distinct scripts/scenes. It is a more complete technical sample than LatchPoint's current single test environment.
- Potential LatchPoint application: use it as a reference when a concrete scene or interaction needs comparison; prefer the smallest subset that solves an identified project need.
- License note: MIT applies to the demo repository as stated in its LICENSE.md. No code, art, music or scenes are copied or imported.

### Godot 4.7 — CharacterBody2D official guide
- Source: https://docs.godotengine.org/en/4.7/tutorials/physics/using_character_body_2d.html
- Relevant behavior: CharacterBody2D is controlled by project code, movement should run in `_physics_process()`, and `move_and_slide()` supplies a common slide response suitable for many platformers.
- Project application: the current player controller can support a small movement prototype, but the API choice does not decide the intended game loop.

### Comparison and design implications

| Pattern | Repeated player activity | Main reward/feedback | Content/engineering pressure |
|---|---|---|---|
| Course-based surprise (Super Mario Bros. Wonder) | Traverse a designed course and encounter a focused course-specific change | Immediate novelty and course completion | Many authored courses or reusable variations; strong need for predictable baseline rules |
| Precision challenge (Celeste) | Execute demanding movement sequences and refine timing/position | Responsive movement and mastery of difficult traversal | High control/collision polish; careful difficulty and retry tuning |
| Open exploration (A Short Hike) | Choose routes, explore landmarks and work toward a broad destination | Discovery, optional activities and traversal expansion | World readability, route design and optional content; more navigation/landmark work |

These are alternative patterns, not a feature checklist. The current LatchPoint repository confirms a 2D CharacterBody2D prototype with static platform geometry and basic left/right/jump controls; it does not yet contain a defined goal, fail state, reward loop, collectible system, level progression or approved signature mechanic. Therefore the current evidence is insufficient to select one of these patterns on the owner's behalf.

### Recommendation and next decision

- Keep LP-DES-001 blocked on the product-owner decision; do not infer a tether/grapple/latch mechanic from the title.
- Present the three patterns as neutral choices: authored course challenge, precision movement challenge, or compact exploration. The owner may also specify a different direction.
- After a direction is chosen, build one short greybox slice around a single repeated player action, immediate feedback, a clear goal/reward and the next decision. Include a fail/retry loop only if the chosen concept needs one.
- Compare prototypes with a small, consistent playtest: can a new player explain the goal and primary action; do intended inputs produce predictable results; are there meaningful decisions; can the player identify success/failure; and do players understand why they would continue or retry? These are proposed questions, not measured results.
- Do not implement collectibles, dash/corner correction, Wonder-style transformations, open-world systems or other reference mechanics until the owner approves a direction and the prototype demonstrates their value.

**Decision status:** research comparison prepared on 2026-11-13; no game direction, mechanic, design pillar or first-playable scope has been approved. No gameplay code or assets changed.


## 2026-11-16 — Classifying copied Git metadata on a historical branch

### Official Git references
- Repository layout: https://git-scm.com/docs/gitrepository-layout
  - Git documents `HEAD`, `config` and `index` as repository metadata under `$GIT_DIR`; in a standard working tree this is the `.git/` directory.
- Fetch behavior: https://git-scm.com/docs/git-fetch
  - Git writes fetched ref/object information to `.git/FETCH_HEAD`.
- Commit behavior: https://git-scm.com/docs/git-commit
  - Git documents `$GIT_DIR/COMMIT_EDITMSG` as the message file for a commit in progress.
- General repository model: https://git-scm.com/docs/git
  - A normal working tree's `.git` directory contains the object database, index and refs; root-level files with similar names are not automatically the active metadata directory.

### Repository observations
- `automation/playability-baseline` is at `f7bb59d9ef9385a9f62c12c68b32d4ca11328f74`; comparison with `main` reports zero commits ahead and nine behind. It is the merge base of PR #1 and has no unique commits relative to main.
- No current PR uses the automation branch as its base or head.
- Six similarly named files are tracked at the project root on that branch. Text inspection found an old commit message, a former remote URL, a local branch pointer and a generic description. The root `config` contains no credential in the inspected text. The binary `index` was not decoded.
- Main's previous cleanup commit [9ce61c5](https://github.com/Legioniz/LatchPoint/commit/9ce61c5e014927aa3c90a14a0ea941e98823d42b) removed three of these files from main; PR #1 already proposes removal of the remaining root-level `config`, `description` and `index` copies.

### Design decision and safety
- Treat the root-level copies as ordinary tracked project files, not active GitHub-hosted repository configuration. Do not execute or use them as a local Git repository.
- Retain `automation/playability-baseline` unchanged as a historical baseline and PR #1 comparison point. Do not delete the branch, rewrite history, or duplicate the cleanup already proposed in PR #1 without explicit owner direction.
- No Git commands, code, assets or dependencies were copied into the project. The official documentation was referenced for classification only; no source text or implementation was reused.
- The binary index remains uninspected beyond confirming its presence and encoded size; no statement is made about its internal paths or entries.


## 2026-11-17 — Audio asset provenance audit (research-lite)

**Objective:** establish what can be verified about the four retained MP3 files without deleting, relabeling or redistributing material whose rights are unknown.

### Technical reference
- Godot 4.7 Import Process: https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/import_process.html
- Godot documents that each imported source asset has a companion `.import` file containing important import configuration and that these sidecars should be committed. The generated `.godot/imported/` cache is separate and should not be committed. This supports preserving the source files and sidecars while correcting their paths; it does not establish copyright or permission.

### Repository evidence (checked 2026-11-17)
- The default-branch tree contains `Project_bullshit.mp3`, `Tung.mp3`, `maj.mp3` and `yi.mp3` at the repository root, each with a companion `.import` file.
- Default-branch GitHub code search found `Project_bullshit.mp3` in `AUDIO.gd`. Searches for the other three names returned only their own `.import` sidecars. This search covers the default branch only and is not a complete audit of every branch, dynamic path construction or runtime-generated resource path.
- All four MP3s were introduced together in commit https://github.com/Legioniz/LatchPoint/commit/8e586c1eb3c52f11b5c5167355e663587363d245 (2026-08-23, author account `Codfyyy`, message “Add files via upload”). The commit metadata contains no source URL, license, attribution or intended-use statement.
- The current root `LICENSE` and `COPYRIGHT.md` distinguish owner-controlled materials from third-party audio and state that third-party materials retain their own terms. Repository presence and commit authorship do not prove the project owner owns or may redistribute these MP3s.
- On `main`, all four sidecars use `res://MUSIC/<filename>.mp3` even though the source files are at the project root. PR #1 corrects the Project track sidecar; PR #12 corrects the other three. Those path changes are technical import repairs only and do not settle provenance.

### Decision and limits
- Keep all four binaries and their UIDs/import metadata unchanged. Do not delete the three currently unreferenced-by-default-code-search tracks, because the search is not exhaustive and ownership is unknown.
- Do not treat the current proprietary notice as a license for third-party audio. Obtain source, rights-holder, permission/license and intended-use confirmation from the asset owner before release or redistribution.
- This is research-lite: the task is repository provenance, not a gameplay feature. No commercial/indie game mechanic comparison was relevant; no external audio, code or assets were copied or reused. The binary audio contents were not downloaded, played or identified.


## 2026-11-18 — High-speed CharacterBody2D regression review (research-lite)

### Technical references
- Godot 4.7 CharacterBody2D movement and collision: https://docs.godotengine.org/en/4.7/tutorials/physics/using_character_body_2d.html
  - The official guide describes code-driven CharacterBody2D movement in the physics callback and collision resolution through move_and_slide().
- Godot Demo Projects — Kinematic Character 2D: https://github.com/godotengine/godot-demo-projects/tree/master/2d/kinematic_character
  - The repository README states that its demos are distributed under the MIT license and points to LICENSE.md: https://github.com/godotengine/godot-demo-projects/blob/master/LICENSE.md. The Godot Asset Library listing for Kinematic Character 2D also labels the Godot Foundation sample MIT, lists Godot 4.7 as its minimum version, and records a 2026-07-08 update: https://store.godotengine.org/asset/godot-foundation/kinematic-character-2d-demo/. It was reviewed as a technical implementation comparison only; no code, scenes or assets were copied.

### Test interpretation and decision
- PR #13 adds test-only floor, wall and ceiling probes with a 20×20 CharacterBody2D shape and 20-pixel-thick fixtures. The commanded speed is derived from the configured physics tick rate to produce 100 pixels of requested displacement per tick (6,000 pixels/second at the 60 Hz default).
- The test asserts the expected floor/wall/ceiling classification and that the body did not pass through the fixture. The passing Godot 4.7.2 run [44035218467](https://github.com/Legioniz/LatchPoint/actions/runs/44035218467) verifies this specific headless fixture/configuration; it does not establish a universal collision guarantee or test high-speed movement of the shipping player.
- This is an engine-level regression test, not a gameplay mechanic. A commercial/indie game comparison is not relevant to this narrow objective; the existing 2026-11-13 game-design comparison remains the decision-support reference for LP-DES-001.
- No third-party code, art, audio, levels or other assets were reused. No new dependency or license obligation was introduced by this review.


## 2026-11-19 — Shared audio shutdown verifier (research-lite)

**Objective:** review the test-only helper introduced in PR #14 and verify that its asynchronous wait/cleanup sequence uses documented Godot 4.7 APIs.

### Official Godot 4.7 references (checked 2026-11-19)
- AudioServer class: https://docs.godotengine.org/en/4.7/classes/class_audioserver.html
  - Documents get_time_since_last_mix() and get_time_to_next_mix() as AudioServer timing queries. The helper uses the former to observe a reset after shutdown; its returned frame count is a process-frame observation, not an audio-server frame count.
- SceneTree class: https://docs.godotengine.org/en/4.7/classes/class_scenetree.html
  - Documents process_frame as emitted immediately before Node _process() callbacks. Awaiting it advances the helper through a process-frame boundary.
- GDScript reference: https://docs.godotengine.org/en/4.7/tutorials/scripting/gdscript/gdscript_basics.html
  - Documents await for suspending on signals or coroutines. The helper returns its diagnostic dictionary to each independent SceneTree smoke-test script.

### Project-specific decision and limitations
- Keep the shared helper test-only and pass the current SceneTree and Audio autoload explicitly; do not add an autoload or change production audio ownership.
- Retain the bounded 120-process-frame mix-reset wait and two additional process frames for deferred cleanup. Preserve the different preconditions: physics requires active playback, while boot verifies shutdown without requiring that music started.
- A mix-age reset is a timing observation, not a direct reference-count assertion. Inspect complete process logs for ObjectDB/resource/MP3/StringName warnings as a separate acceptance check; do not infer clean shutdown from exit code alone.
- PR #14 changes no production audio script, scene, asset, audio bus, project setting or third-party dependency. No code or assets were copied.
- Research-lite is appropriate: this is a test-helper refactor, not a gameplay mechanic. A commercial/indie game comparison would not inform the helper API/lifecycle design. The existing 2026-11-13 game-design comparison remains the decision-support reference for LP-DES-001.

## 2026-11-20 — Audio shutdown mix-cycle synchronization (research-lite)

### Official Godot 4.7 API references
- AudioServer: https://docs.godotengine.org/en/4.7/classes/class_audioserver.html
  - Relevant APIs used by the existing test helper: `get_time_since_last_mix()`, `get_time_to_next_mix()`, `get_mix_rate()` and `get_driver_name()`.
  - Decision: use an observable mix-age reset as a bounded synchronization condition instead of assuming that a fixed number of SceneTree process frames always covers audio-server cleanup.
- SceneTree: https://docs.godotengine.org/en/4.7/classes/class_scenetree.html
  - `process_frame` is a process-frame boundary; awaiting two such signals is not equivalent to observing an audio mix cycle.
- AudioStreamPlayer: https://docs.godotengine.org/en/4.7/classes/class_audiostreamplayer.html
  - The project shutdown method stops the player and clears its stream. The test must still allow asynchronous audio-server work to advance before process exit.

### Project-specific comparison and decision
- Compared PR #14's shared `tests/audio_shutdown_verifier.gd` with PR #15's physics-test shutdown path. The production `AUDIO.gd` blob is identical on both heads (`bbfc914556569a979a71c3a313cb4fbb97829509`).
- PR #14 observes a mix-age reset after 12 process frames in Godot 4.7.2 CI run [44255399262](https://github.com/Legioniz/LatchPoint/actions/runs/44255399262); both smoke-process logs are free of matching retained-resource diagnostics.
- PR #15's physics test waits only two process frames after stopping audio. CI run [44478777582](https://github.com/Legioniz/LatchPoint/actions/runs/44478777582) reproduces ObjectDB, AudioStreamPlaybackMP3, AudioStreamMP3 and StringName diagnostics after that physics process. Its boot test waits 120 frames before shutdown and has no matching diagnostics.
- Interpretation: test-harness synchronization is the strongest current explanation for the immediate difference. This is a branch comparison, not a minimal engine reproduction; the exact engine-internal cleanup mechanism remains unproven.
- Keep the shared verifier test-only. Do not change production audio ownership, suppress warnings, or claim an engine bug. Integrate the verifier with the settings-lifecycle test and re-run before closing issue #3.

### Scope and licensing
- Research-lite is appropriate: this is a focused lifecycle/debugging investigation, not a new gameplay feature. Commercial/indie game comparisons do not inform AudioServer synchronization.
- Official Godot documentation is API reference only. No third-party code, assets, audio or other material was copied; no new dependency or attribution obligation was introduced.


## 2026-11-21 — Combined settings/audio lifecycle integration review (research-lite)

### Official Godot 4.7 references
- AudioServer: https://docs.godotengine.org/en/4.7/classes/class_audioserver.html
  - `get_time_since_last_mix()` provides an observable mix-age signal. A bounded wait for a reset is more robust than assuming a fixed number of process frames, but the timing observation alone does not prove every resource reference has been released.
- SceneTree: https://docs.godotengine.org/en/4.7/classes/class_scenetree.html
  - The `process_frame` signal provides a process-frame synchronization point. Each independent Godot smoke-test process owns a separate SceneTree and AudioServer lifecycle.
- Node: https://docs.godotengine.org/en/4.7/classes/class_node.html
  - The exit-tree lifecycle is the relevant hook for flushing pending settings when an in-tree Settings fixture is removed.
- Timer: https://docs.godotengine.org/en/4.7/classes/class_timer.html
  - The debounce Timer must be started by a node in the active SceneTree before the test can assert that a save is pending.
- ConfigFile: https://docs.godotengine.org/en/4.7/classes/class_configfile.html
  - Reloading the isolated file after fixture teardown verifies that the exit-tree flush wrote the latest value.

### Findings and decisions
- PR #16 combines PR #15's real Timer-backed Settings lifecycle assertion with PR #14's shared audio shutdown verifier while keeping physics and boot as independent processes.
- The final Godot 4.7.2 run [44689799965](https://github.com/Legioniz/LatchPoint/actions/runs/44689799965) observed the Dummy-driver mix reset after 9 physics frames and 12 boot frames at 44,100 Hz. The complete job log contains no matching retained ObjectDB/MP3/StringName diagnostics or Godot errors/warnings after either process.
- A clean mix-cycle observation plus clean process logs is the current acceptance evidence. It supports the test-harness synchronization approach; it does not prove every internal Godot resource-ownership detail or establish native desktop audio behavior.
- Keep issue #3 open until the dependent stack reaches main and a main-based workflow run is clean. The current main AUDIO.gd blob differs from the integration branch.

### Research scope and licensing
- This is a small test-lifecycle integration review. A commercial/indie game comparison or gameplay postmortem would not inform the AudioServer/SceneTree/ConfigFile behavior, so no such comparison was repeated.
- Official Godot documentation was used as API reference only. No external code, music, art, scenes, characters or levels were copied; no third-party license or attribution obligation was introduced.


## 2026-12-25 — GitHub Actions trigger coverage and Node 24 compatibility

### Official GitHub Actions references
- Workflow trigger and branch-filter semantics: https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/trigger-a-workflow
  - `push.branches` filters apply to pushed branch refs; `pull_request.branches` filters apply to the pull request's target/base branch. The catch-all `**` avoids excluding nested branch names and stacked PR bases.
- Secure action usage: https://docs.github.com/en/actions/reference/security/secure-use
  - GitHub recommends pinning third-party actions to full-length commit SHAs.
- Node.js 20 deprecation/removal notice: https://github.blog/changelog/2025-09-19-deprecation-of-node-20-on-github-actions-runners/
  - The repository's old `actions/checkout@v4` runs emitted a Node.js 20 deprecation notice in December 2026 workflows.

### Action release verification and licenses
- `actions/checkout` v7.0.1: https://github.com/actions/checkout/releases/tag/v7.0.1
  - Pinned commit: `3d3c42e5aac5ba805825da76410c181273ba90b1`; action manifest declares Node 24; upstream license is MIT.
- `chickensoft-games/setup-godot` v2.4.3: https://github.com/chickensoft-games/setup-godot/releases/tag/v2.4.3
  - Pinned commit: `ac93246ea68518a384c1c280a496e5989341f2f6`; action manifest declares Node 24; upstream license is MIT.

### Project decision
- Use catch-all branch triggers for pushes and pull-request target branches.
- Pin external actions to immutable full commit SHAs with release labels.
- Preserve minimal `contents: read` permissions and the existing Godot 4.7.2 import/parse/physics/boot checks.
- Add future smoke-test steps to this single canonical workflow rather than create overlapping workflows.


## 2026-12-25 — Settings persistence and user-data storage

- Godot 4.7 ConfigFile: https://docs.godotengine.org/en/4.7/classes/class_configfile.html. ConfigFile stores Variant values by section/key and requires an explicit save; missing values can use safe defaults.
- Godot 4.7 data paths: https://docs.godotengine.org/en/4.7/tutorials/io/data_paths.html. `user://` is writable in exported projects; `res://` is a project resource path and may be read-only.
- Store per-install preferences in `user://settings.cfg`, validate loaded types and numeric ranges, and keep them separate from future gameplay save slots.
- The 0.5-second write debounce avoids disk writes on every slider event; pending settings are flushed when the Settings autoload exits.
- Settings Menu Lite (https://github.com/godot-forge/settings-menu-lite-godot) was reviewed as an MIT-licensed architecture reference only; no code, scenes, UI or assets were copied. A ConfigFile settings tutorial was also reviewed; no article code was copied.


## 2026-12-25 — Collision-layer contract and shared audio shutdown verification

### Collision layer/mask contract
- Godot 4.7 CollisionObject2D: https://docs.godotengine.org/en/4.7/classes/class_collisionobject2d.html
- A collision layer describes where an object exists; a collision mask describes what it scans. The real gameplay scene is tested so each enabled StaticBody2D platform has a non-zero layer and overlaps the player's collision mask.
- The player controller, collision geometry and project settings are unchanged by this assertion. It covers current static platforms only.

### Audio shutdown lifecycle
- Godot 4.7 AudioServer: https://docs.godotengine.org/en/4.7/classes/class_audioserver.html
- The shared test-only helper observes a reset in `AudioServer.get_time_since_last_mix()` after AudioStreamPlayer shutdown, with a bounded frame wait and two additional process frames for deferred cleanup.
- The helper is run independently in physics and boot smoke-test processes. It checks playback/stream state, but a mix-age reset is a synchronization observation rather than a direct reference-count assertion. Full process logs must still be inspected for ObjectDB/resource/MP3/StringName diagnostics.
- This combined integration uses headless Godot 4.7.2's Dummy audio driver; native desktop playback remains unverified.


## 2026-12-25 — Keyboard/controller focus and menu navigation

### Official Godot 4.7 — Keyboard/Controller Navigation and Focus
- Source: https://docs.godotengine.org/en/4.7/tutorials/ui/gui_navigation.html
- Built-in `ui_up`, `ui_down` and focus-navigation actions drive Control navigation. Initial focus can be assigned with `Control.grab_focus()`; defer it until the control is in the SceneTree. Explicit focus neighbors make directional order deterministic.
- Project decision: assign deferred initial focus to Play, New Game and the Music slider; use explicit vertical paths for visible control sequences; keep disabled Load Game non-focusable. The pause overlay focuses Resume and releases focus on close.

### Official Godot 4.7 — Control
- Source: https://docs.godotengine.org/en/4.7/classes/class_control.html
- A Control can receive keyboard/controller focus only when its focus mode allows it. `FOCUS_ALL` enables keyboard/controller focus; `FOCUS_NONE` excludes the control.
- Project decision: pause menu controls use `FOCUS_ALL`; the unavailable Load Game control remains `FOCUS_NONE`.

### Open-source reference — Godot Demo Projects UI Accessibility
- Source: https://github.com/godotengine/godot-demo-projects/tree/master/gui/accessibility
- The repository's `LICENSE.md` declares MIT. This sample was inspected as an architectural reference only; no source code, scenes, text, icons, fonts or assets were copied.

### Verification boundary
- Deterministic headless tests dispatch keyboard events through the viewport and verify focus ownership, navigation, pause entry and resume activation.
- Headless event simulation does not verify physical gamepad hardware, mouse usability, visible focus styling or native desktop presentation. Those checks remain pending.


## 2026-12-25 — Default gamepad confirm/cancel actions

### Official Godot 4.7 — InputEventJoypadButton
- Source: https://docs.godotengine.org/en/4.7/classes/class_inputeventjoypadbutton.html
- Use standardized JoyButton identifiers for controller input rather than platform-specific raw button numbers.

### Official Godot 4.7 — Controllers, gamepads and joysticks
- Source: https://docs.godotengine.org/en/4.7/tutorials/inputs/controllers_gamepads_joysticks.html
- Keep directional navigation on the built-in `ui_up`/`ui_down` actions. D-pad and left-stick navigation already work through those actions; add only the missing confirm/cancel bindings.

### Godot 4.7-stable InputMap defaults
- Source: https://github.com/godotengine/godot/blob/4.7-stable/core/input/input_map.cpp
- The built-in `ui_accept` defaults include Enter, keypad Enter and Space; `ui_cancel` defaults to Escape. The built-in directional actions include keyboard arrows, D-pad and left-stick events.
- Project decision: declare Joypad A on `ui_accept` and Joypad B on `ui_cancel` in the project-level `[input]` section, preserving Enter/KP Enter/Space and Escape. Loading these defaults at project initialization avoids runtime InputMap mutation that was observed to clear Control focus in the headless boot test. No engine code is copied.

### Verification boundary
- Synthetic Joypad events verify InputMap and focused-Control behavior. They do not verify physical controller hardware, SDL mappings, analog dead zones or platform-specific button labels.


## 2026-12-25 — Route gamepad confirm/cancel without mutating built-in InputMap

- Godot 4.7 InputEvent: https://docs.godotengine.org/en/4.7/tutorials/inputs/inputevent.html
- Godot's Input singleton can feed an InputEventAction back into the input queue with `Input.parse_input_event()`.
- Project decision: keep the engine-provided `ui_accept` and `ui_cancel` mappings unchanged. A small autoload translates Joypad A and B button events into the corresponding existing action events, preserving keyboard bindings and avoiding runtime changes to Control focus state.
- The handler is active while the SceneTree is paused so Joypad B can resume or cancel from pause UI.
- The boot smoke test verifies that Joypad A/B are not registered as duplicate built-in InputMap entries, D-pad navigation remains on built-in actions, and the synthetic Joypad A/B input activates the intended focused controls.
- This is controller-input plumbing; no third-party source/assets are copied.


## 2026-12-25 — Scene-local gamepad UI action routing

- Godot 4.7 InputEvent: https://docs.godotengine.org/en/4.7/tutorials/inputs/inputevent.html
- Godot supports dispatching a programmatically constructed `InputEventAction` with `Input.parse_input_event()`.
- Project decision: each interactive scene root (main menu, new/load, options and gameplay) owns a `UIInputRouter` child. It maps Joypad A/B to existing `ui_accept`/`ui_cancel` action events; it does not modify the built-in InputMap.
- The router is always-process so Joypad B can resume/cancel while the gameplay tree is paused. This avoids runtime built-in InputMap mutation, which the initial main-based experiment showed could clear focus in the boot test.
- No third-party code/assets are reused.


## 2026-12-25 — Script-level gamepad UI action routing

- Godot 4.7 InputEvent: https://docs.godotengine.org/en/4.7/tutorials/inputs/inputevent.html
- Godot supports dispatching a programmatically constructed `InputEventAction` with `Input.parse_input_event()`.
- Project decision: use a shared static helper from each existing scene-root script (main menu, new/load, options and gameplay) to route Joypad A/B to `ui_accept`/`ui_cancel`. Avoid autoloads, additional Control/Node children and mutation of built-in InputMap entries because those earlier approaches regressed automatic GUI focus in the actual headless test.
- The gameplay root remains input-active while paused so Joypad B can resume/cancel.
- No third-party code/assets are reused.
