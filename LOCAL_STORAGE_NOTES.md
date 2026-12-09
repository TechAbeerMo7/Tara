# TARA — Local Storage

All data stays on the device. Removing the app deletes it. No cloud sync.

## Where data lives
- `TaraStore` (UserDefaults, key `tara.user-state.v1`): favorites, current activity, streak, last completion date, completed activities, search preferences.
- SwiftData (`MemoryEntry`): memories. Photos are downscaled JPEGs (max 2048 px) in external storage.
- Memories saved by older builds (JSON in Application Support/TaraMemories) are imported once on launch, then the old folder is removed.

## Daily streak
- One or more activities on the same calendar day = one streak day.
- Finishing on the next calendar day adds one day; missing a full day resets to 0.
- Refreshed on launch, when returning to the foreground, and at midnight.

## Progress («تقدمك»)
- Per category: completed activities in that category ÷ activities in that category.
- Counts finished activities, even if the memory was not documented or was deleted later.

## Manual checks on a real iPhone
1. Fresh install: streak 0, empty favorites and library, all bars 0%.
2. Favorite an activity, start it, finish it, document with the camera.
3. Force quit and reopen: favorite, streak, memory and photo are still there.
4. Edit a caption and delete a memory; reopen to confirm both persist.
5. Finish a second activity the same day: streak stays the same.
