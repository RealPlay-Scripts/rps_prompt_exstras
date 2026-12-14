# tgiann-inventory: item install (rps_prompt_exstras)

## Quick install (ready-made files)

For current tgiann-inventory versions (items in `data/items.json`, edited in `/invadmin`), the files are ready in [`tgiann/`](tgiann/):

| File | Goes into | What it adds |
|---|---|---|
| [`tgiann/items.json`](tgiann/items.json) | `tgiann-inventory/data/items.json` | `mri_scan`, `mugshot_photo` (usable, one per slot) |
| [`tgiann/metadata.json`](tgiann/metadata.json) | `tgiann-inventory/data/metadata.json` | Hover info: MRI film shows patient + scan ID, mugshot shows the suspect |

- **Your files already have items?** Don't replace them. Copy only these entries from inside `"records": { ... }` into the same block of your file. Watch the commas between entries.
- `bodycam`, `dash_cam` and `drone` are already in tgiann's default list, so they aren't in this file.
- No `configItemCode.lua` needed: using a film or photo goes through rps_lib's usable-item callback.

## Images

Copy [`images/mri_scan.png`](images/mri_scan.png) and [`images/mugshot_photo.png`](images/mugshot_photo.png) into tgiann's item image folder.

## Older tgiann versions (`items/items.lua`)

Paste [`tgiann-inventory.lua`](tgiann-inventory.lua) inside `itemsData = { ... }`.

## Restart

Restart tgiann-inventory, then `rps_prompt_exstras`.
