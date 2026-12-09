# Tara (SwiftUI)

A complete Xcode project for the **Tara** app. It contains every screen of "Tara · Reimagining iOS — v2," built in the same style as the library pages.

The app is in **Arabic** and lays out **right-to-left** automatically (Arabic is the project's only language). Minimum deployment target is **iOS 18**.

## Running

1. Open `Tara.xcodeproj` with **Xcode 16 or newer**.
2. In **Signing & Capabilities**, select your Team.
3. Choose an **iPhone 16** simulator and press ▶︎.
4. For a real device: connect your iPhone, select it from the device list, and enable **Developer Mode** on the phone the first time.

> If the project won't open, create a new one: **iOS App** named `Tara`, SwiftUI interface. Then delete the generated `ContentView.swift` and `TaraApp.swift`, drag the whole `Tara` folder in, and add the Info keys `NSPhotoLibraryAddUsageDescription` and `NSCameraUsageDescription`.

## Screens

| Screen | File |
|---|---|
| Splash (Tara winks and becomes the dot of the "ت", the small star, and "تارا" typed letter by letter) | `Features/Splash/TaraSplashView.swift` |
| Home (normal, new user, activity in progress, finished) | `Features/Discover/HomeView.swift` |
| Suggest me an activity | `Features/Discover/PreferencesSheet.swift` |
| Tara searching for an activity (inside "Activities for you" before results) | `Features/Discover/SearchingView.swift` |
| Activities for you + nothing found + offline | `Features/Discover/ResultsView.swift` |
| Activity details | `Features/Activity/ActivityDetailView.swift` |
| Activity in progress (alert on "Start" and on "Suggest me an activity," then "Well done!" with a "Don't document" button) | `App/RootTabView.swift` + `Features/Activity/ActivityStarter.swift` |
| Well done! | `Features/Activity/CelebrationView.swift` |
| Document your moment (camera or photo album) + dismiss moment + camera locked | `Features/Document/DocumentSheet.swift` |
| Favorites + empty favorites | `Features/Favorites/FavoritesView.swift` |
| Library + empty library | `Features/Library/` |
| Memory details + photo + edit caption + delete memory | `Features/Memory/` |
| Top banners (started, saved, added/removed from favorites, deleted, downloaded) | `DesignSystem/TopBanner.swift` |

## Tara and her animations

The same Tara artwork and animations as in the HTML file, with the same durations and distances:

- **Artwork** (`DesignSystem/TaraCharacter.swift`) — Tara's expressions:
  - `.happy`: home, search, and empty favorites.
  - `.surprised`: shocked without brows when there are no activities (static, with a "?" rising and fading like the "z"s and hearts).
  - She can look left and right (`look`) while searching.
  - `.sleepy`: empty library and offline.
  - `.excited`: Well done.
  - `.logo` and `.logoWink`: the logo face and its wink on the splash screen.
- **Animations** (`DesignSystem/TaraMotion.swift`):
  - **Float:** 6 points up and down every 4 seconds.
  - **Twinkling stars:** on home, and colored dots in "Well done."
  - **Rising symbols** (`RisingSymbols`): "z"s in the empty library, "?"s when there are no results, hearts in empty favorites.
  - **Loading dots.**
  - **Flickering flame.**
- **Reduce Motion:** all animations freeze if "Reduce Motion" is enabled on the device.

## iPhone components (so everything feels like iOS)

- **Tabs:** system `TabView` — Library on the right, Discover in the center, Favorites on the left.
- **Navigation (one rule across the app):**
  - Cards (memories and activities) expand into their detail page with a `zoom` transition; the photo expands into the "Photo" page.
  - Other pages use standard push, and edge swipe-back works everywhere. Even "Activities for you" opens with a standard push, with Tara searching inside it.
  - The tab bar is visible on every page, and the top bar exists on every page (transparent over the home gradient).
  - "Activity details" and "Memory details" share the same layout.
- **Alerts:** native iOS `.alert`s:
  - "You already have an activity in progress"
  - "Dismiss the moment?"
  - "Tara needs the camera"
  - "Delete the memory?"
- **Sheets:** iOS `.sheet`s with a solid white background, sized exactly to their content (`fittedSheet`): "Suggest me an activity," "Document your moment," and "Edit caption."
- **Buttons:** one primary button per page (purple), the secondary one the same size (light purple), and the small one only inside rows. "Start" appears on "Activities for you" cards (light purple) and on "Activity details"; "Document the moment" keeps the same name everywhere.
- **Inputs:** segmented controls for energy level and party size, and a slider for budget.
- **Camera:** the stock iOS camera.
  - **In the simulator:** no camera, so the app simulates capture with the activity artwork and a flash.
- **Top banner:** the only hand-built component, since iOS has no ready-made equivalent.

## Colors

- **Base:** UI colors live in `Assets.xcassets` (with dark mode), surfaced by `DesignSystem/Theme.swift`. Artwork colors (Tara, the flame, the jars) are in code.
- **Categories:** each category has a color, used consistently everywhere (dots, chips, "Progress" bars):
  - Outdoor: coral
  - Arts: pink
  - Relax: green
  - Sports: blue
- **Pages:** all white. Grid cards are white with a thin border and a subtle shadow (`taraCard`); small tiles are very light gray.
- **Secondary buttons and chips:** iOS gray with black text — no purple over light purple.
- **Banners:** each icon is colored — green for success, red for delete and heart, blue for start, orange for warning.
- **Motion:** one smooth, bounce-free animation for all UI changes (`Animation.tara`).
- **Jars:** from the first "Reimagining iOS" version (enjoyed it, it was okay, didn't enjoy it).
- **Prices:** shown with the official Saudi Riyal symbol (`DesignSystem/RiyalSign.swift`), drawn in code because phone fonts don't include it yet. Its shape is from "Saudi Riyal Font" by Imran Al-Haddad, under the SIL Open Font License 1.1.
- **Numbers:** Arabic throughout the app (١٢٣) regardless of device language (`Locale.tara`).
- **Backgrounds and text:** system colors, so dark mode works automatically.

## Data (all stored on the device)

- **`Models/Activity.swift`:** the activities, with each activity's image in Assets named `Activity-<id>`.
- **`Models/TaraStore.swift`** (UserDefaults): favorites, current activity, streak, completed activities, and search choices.
- **`Models/Library.swift`** (SwiftData): the `MemoryEntry` memories; each photo is saved as an external file (`externalStorage`) after downscaling to 2048 px.
- **`Models/LegacyMemoryImport.swift`:** migrates old-version memories (JSON) into SwiftData once.
- **`App/AppRouter.swift`:** the selected tab, each tab's path, and the sheets. A sheet that should open after another one waits on `onDismiss` (no time delay).

See `LOCAL_STORAGE_NOTES.md` for full storage details.

### Streak and "Progress"

- **Streak:** the number of consecutive days with a finished activity. More than one activity in a day = one flame. Missing a full day without an activity breaks it. Updated on launch and at midnight.
- **Progress:** per category, the share of its activities you've finished (e.g. 2 of 4 in "Arts" = 50%).

## Notes

- **Date:** the library shows the photo's date and time, e.g. "17 November 2026, 6:42 PM."
- **Motion:** system animations for navigation, sheets, and alerts; "Well done!" opens full screen. Tara floats calmly, without tilt or bounce.
- **UIKit:** used only for the camera (`CameraPicker.swift`), since SwiftUI has no camera.
- **"Offline" page:** appears in "Activities for you" when the phone has no internet connection.
- **"Couldn't save the memory" banner:** appears if a SwiftData save fails, with a "Retry" button.
