# Changelog

All notable changes to **rps_prompt_exstras** are documented here.

## [1.0.1] - 2026-12-14

### Added
- **Update check.** On start the server console tells you when a newer version is out (`rps_version.lua`, compares the fxmanifest `version`). It stays quiet when the check service can't be reached. Delete the file to turn it off.
- `setup/items/tgiann.md` and ready-made `setup/items/tgiann/items.json` + `metadata.json` for current tgiann-inventory versions (`mri_scan`, `mugshot_photo`, with hover info: patient and scan ID, suspect).

### Performance
- Lockers and mugshot: player data is cached for 1 second instead of being fetched from rps_lib every frame by the 3D text and `canInteract` checks.
- MRI: a player's anti-spam entry is cleared when they disconnect, so the table no longer grows over time.

## [1.0.0]

Release the changelog starts from. What it does:

- Add-ons for Prompt Studio maps on rps_lib (3.4.0+); each module can be turned off in `Config.Modules`.
- **Lockers:** a personal stash per player per locker group (the 10 MRPD change lockers), in `mrpd`, `standalone` or `mrpd_hooks` mode.
- **Armory:** two shared gun-locker stashes and a quartermaster loadout ped.
- **Evidence:** each of the 26 MRPD shelves is its own stash, with a rank-locked master menu.
- **Tech:** body-cam shelves and the drone wall give `bodycam`, `dash_cam` and `drone`.
- **Mugshot:** MRPD mug cart with screencapture, saved to `rps_mugshots`, optional Discord log and a `mugshot_photo` item.
- **MRI:** Prompt Pillbox MRI report sheet, saved to `rps_mri_scans`, optional Discord post and a usable `mri_scan` film.
