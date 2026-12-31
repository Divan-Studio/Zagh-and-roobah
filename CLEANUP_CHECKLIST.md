# Game stability cleanup

- [x] Record the cleanup plan and identify priority risks.
- [x] Fix pause-sensitive timers and repeated death handling.
- [x] Repair health reset, saved progress, and level progression.
- [x] Make loading and menu navigation reliable.
- [x] Remove physics callbacks that await animations and make movement damping frame-rate based.
- [x] Move shared HUD and level-completion behavior into reusable scripts.
- [x] Move the loading screen logic into a reusable script and remove stale embedded script copies.
- [x] Replace player-name collision checks with a player group; make hawk spawning use an explicit spawn value.
- [x] Fix chunk 4 spawning and make chunk motion frame-rate based.
- [x] Add a shared game-over panel with retry and main-menu actions.
- [x] Run Godot editor parsing and inspect runtime output.
- [ ] Extract touch controls and pause UI into reusable scenes.
- [ ] Revisit viewport-based player bounds and tune movement/dash feel in a live run.

## Notes

- Keep the existing test scene as the development startup scene until the gameplay flow is stable.
- Preserve current art, scene layouts, and input bindings while fixing behavior.
- Editor parsing completed without script parse errors. Godot reports stale resource UIDs and falls back to the existing text paths; these warnings are separate from the code changes.
- Full interactive play testing remains necessary for dash feel, death presentation, and level transitions.
