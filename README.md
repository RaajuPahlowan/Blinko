# Blinko

![Blinko's Music and Focus panels, with the compact eyes-only island below](docs/images/hero.png)

**Your Mac, with personality.** Blinko is a native macOS companion with playful, cursor-following eyes and an expandable Dynamic Island-inspired panel for music, focus, and everyday tools.

Click anywhere on the island header to open it. Click again or press **Escape** to collapse. The rounded compact island stays quiet: Spotify song details appear inside the expanded panel, never beside the eyes.

## A closer look

| Music | Focus |
|---|---|
| ![Music panel with song details, playback progress, volume, and transport controls](docs/images/music.png) | ![Focus panel with a circular countdown, duration selector, and Begin button](docs/images/focus.png) |
| Album artwork, song and artist, live progress, Spotify volume, and playback controls. | A circular countdown with adjustable duration, pause, resume, and reset. |

These previews are rendered from the current SwiftUI views using sample track text and the built-in artwork placeholder. They are UI previews, not captures of a live Spotify session. The playback bars are an animated activity indicator, not an audio spectrum.

The expanded panel uses a dark gradient surface, rounded cards, an animated icon tab bar, and softer controls across all seven tools:

| Tool | What it does |
|---|---|
| Music | Shows Spotify desktop playback with album artwork, elapsed and remaining time, volume, previous/next track, and play/pause. Includes a shortcut to open Spotify. |
| Focus | Runs a 1–120 minute timer with a progress ring, pause/resume, reset, and a completion notice. |
| Calendar | Loads events for the next 24 hours after permission is granted; opens event links. |
| Battery | Shows Mac battery percentage and charging status when a battery is available. |
| Clipboard | Captures text only after opt-in; supports search, copy, and clear. History lasts for the session. |
| Files | Holds temporary file references. Drop files onto the island and drag them back out. |
| Notes | Autosaves notes locally in preferences. |

## A companion with character

![Classic, Cartoon, Chill, and Mono eye styles rendered from the app](docs/images/eye-styles.png)

- Four eye styles, cursor tracking, natural blinking, sleepy/dizzy/focused moods, and boops with a daily counter.
- A rounded island below a built-in notch or near the top of an external display. The physical camera cutout remains unchanged.
- Floating and corner modes, monitor selection, adjustable width and height, and optional hover expansion.
- Focus countdown and temporary charging/timer notices in compact view; music details stay in the expanded Music tab.
- Optional click-through mode, launch at login, and a Dock icon while customizing.
- Privacy mode hides panel content and pauses clipboard capture and Spotify metadata refresh.

**Click-through must be off to click the island.** Change it from the Blinko menu bar menu or Settings. You can still boop the eyes from the menu or Settings preview.

## Connect Spotify

1. Open the **Spotify desktop app** and start playing a song.
2. Launch Blinko. When macOS asks, allow Blinko to control Spotify.
3. Click the island. During playback, it opens the Music tab automatically; you can also select Music from the icon bar.
4. Use the panel to pause/resume, skip tracks, or adjust Spotify's volume.

If the song does not appear, check **System Settings → Privacy & Security → Automation → Blinko → Spotify**, then click **Retry** in the Music panel. Retry also appears when no track is available.

Track details refresh about every two seconds. The progress display advances between updates while music is playing. Artwork loads from Spotify's HTTPS artwork URL. The volume slider changes Spotify's app volume, not the Mac's system volume.

Spotify integration uses the desktop app's scripting interface; no Spotify account login or API key is entered into Blinko. The Spotify web player and universal Now Playing metadata are not supported. If Spotify is not running, playback commands fall back to experimental media key events, which depend on Accessibility permission and the active player's behavior.

## Build and generate dist files without Xcode

The standalone app can be built entirely in Terminal with **Apple Command Line Tools**, **Swift 6+**, and a **macOS 15+ SDK**. You do not need the full Xcode app or a paid developer account for this local build. Apple provides Command Line Tools as a separate installation: [Apple's installation guide](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools).

The app runs on **macOS 15+**. It uses SwiftUI, AppKit, Observation, EventKit, IOKit, and AppIntents, with no third-party packages or paid runtime services. This repository distributes source; it does not include a signed or notarized release binary.

### 1. Install Command Line Tools

Run this once and finish the macOS installation dialog before continuing:

```bash
xcode-select --install
```

If tools are already installed, use Software Update to update them if needed. Check the standalone compiler and SDK explicitly:

```bash
DEVELOPER_DIR=/Library/Developer/CommandLineTools xcrun swiftc --version
DEVELOPER_DIR=/Library/Developer/CommandLineTools xcrun --sdk macosx --show-sdk-version
```

You need Swift **6 or newer** and an SDK version of **15 or newer**. This does not change your system's selected developer directory.

### 2. Build the app and DMG

Open Terminal in the repository directory. For example, if the project is in `~/Desktop/Blinko`:

```bash
cd ~/Desktop/Blinko
DEVELOPER_DIR=/Library/Developer/CommandLineTools bash Scripts/build-cli.sh
```

Use your own project path if it is elsewhere. The script invokes `swiftc` directly for **Apple Silicon and Intel**, combines the executables into a universal app, fills in the app's Info.plist, signs it locally with the Spotify Automation entitlement, verifies the bundle, and creates a compressed DMG with an Applications shortcut. It does not invoke `xcodebuild` or open Xcode. Existing generated `dist/Blinko` outputs are replaced after successful packaging.

### 3. Find and open the output

```text
dist/
  Blinko.app           # Universal standalone app
  Blinko.dmg           # Installer image with an Applications shortcut
  Blinko.dmg.sha256    # SHA-256 checksum of the DMG
```

```bash
open dist
open dist/Blinko.app
shasum -a 256 -c dist/Blinko.dmg.sha256
```

Quit an older running copy before opening the new app. To install through the DMG, open `dist/Blinko.dmg` and drag Blinko into Applications. If sharing it, send the DMG and checksum; a recipient can run `shasum -a 256 Blinko.dmg` and compare the result with the published hash.

This is an **ad-hoc-signed local test build**, not a notarized public release. Another Mac may show a Gatekeeper prompt. See [Share a Mac build](#share-a-mac-build) for local testing and Developer ID distribution. The CLI script builds the standalone app only; the optional widget edition still uses the Xcode project.

### Troubleshooting

| Message or symptom | What to do |
|---|---|
| `invalid active developer path` or missing developer tools | Complete `xcode-select --install`, then rerun the command with `DEVELOPER_DIR=/Library/Developer/CommandLineTools`. |
| Swift older than 6 or SDK older than 15 | Update Command Line Tools through Software Update, then check the versions again. |
| `xcodebuild requires Xcode` | Use `bash Scripts/build-cli.sh` with the Command Line Tools directory above. `Scripts/build.sh` is the separate Xcode-based build. |
| Spotify details are missing after installation | Allow the newly installed app to access Spotify under Automation, then select Retry in Music. |

## Build with Xcode tools instead

If full Xcode is installed and selected, the existing project-based packaging script remains available; it can also run entirely from Terminal:

```bash
bash Scripts/build.sh --local
open dist/Blinko.app
```

It produces the same three standalone distribution files using the Xcode project. For a development build without DMG packaging:

```bash
xcodebuild -project Blinko.xcodeproj -scheme Blinko \
  -configuration Debug -destination 'generic/platform=macOS' \
  -derivedDataPath build CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build
open build/Build/Products/Debug/Blinko.app
```

## Permissions and local data

| Feature | Access | When it is used |
|---|---|---|
| Eyes, Focus, Notes, Battery | No special privacy grant expected | Available without optional integrations |
| Spotify metadata and controls | Automation access to Spotify | When Spotify is running and privacy mode is off; playback controls also send Apple Events |
| Album artwork | Outbound HTTPS | Loads the current track's artwork in the expanded Music panel |
| Calendar | Calendar full access | Requested only after clicking Load |
| Fallback media keys | Accessibility, optional | Used for playback commands when Spotify is not running |
| Clipboard | Explicit opt-in, plus applicable macOS clipboard controls | Text is read only while capture is enabled and privacy mode is off |
| Files | User-selected files; possible Files & Folders prompts | Protected paths remain subject to macOS permissions |
| Launch at login | System-managed login item | Optional setting |
| Widgets | Authorized App Group | Optional Full edition only |

Clipboard capture starts off. Clipboard history and file references are held in memory; files are not copied and persistent bookmarks are not created. Capture skips common concealed/transient clipboard markers, which cannot guarantee exclusion of all sensitive text. Notes are stored locally in UserDefaults and are not encrypted. Privacy mode hides content; it does not prevent screen capture.

The eye engine samples pointer position at 30 Hz without global event monitors or keyboard idle queries. Sleepiness reflects pointer inactivity. CPU and memory usage have not been benchmarked.

## Standalone and widget editions

**Blinko** is the default standalone scheme. It uses standard UserDefaults, has no App Group entitlement or embedded widget, and is not App Sandboxed so desktop file and media integrations can work. Hardened runtime is enabled for distribution. Spotify uses the Automation entitlement and usage description; Full Disk Access is not required.

**BlinkoFull** embeds `BlinkoWidget`, enables App Sandbox, and builds with `BLINKO_WIDGETS`. Configure both targets with the same valid Apple developer team. Replace the placeholder bundle identifiers and `group.com.yourname.blinko` in `Models/Shared.swift`, `Config/App.entitlements`, and `Config/Widget.entitlements` with your authorized App Group. Then build the `BlinkoFull` scheme and add the widget through Edit Widgets.

The Full edition includes Spotify scripting targets and outbound network access for artwork. It still needs testing with your signing and sandbox configuration; file access and fallback media keys may be limited. The editions have separate bundle identifiers and local data. Widget updates are scheduled by WidgetKit, not delivered in real time. Do not distribute the placeholder App Group configuration.

## Share a Mac build

![Local testing and notarized distribution paths](docs/images/distribution.svg)

### Local testing

`bash Scripts/build-cli.sh` with Command Line Tools, or `bash Scripts/build.sh --local` with full Xcode, needs no paid developer account. A downloaded ad-hoc-signed DMG may trigger Gatekeeper on another Mac. If the recipient trusts the source and verifies its checksum, macOS may offer **System Settings → Privacy & Security → Open Anyway** after an attempted launch. Managed Macs may disallow this. Keep Gatekeeper and SIP enabled.

### Signed, notarized distribution

The release command below uses the full Xcode toolchain and the project-based build script. The Command Line Tools-only script creates local test builds.

On the build Mac, enroll in the Apple Developer Program, install a Developer ID Application certificate with its private key, and store notarization credentials in Keychain:

```bash
security find-identity -v -p codesigning
xcrun notarytool store-credentials BlinkoNotary \
  --apple-id YOUR_APPLE_ID --team-id YOUR_TEAM_ID
```

Enter an app-specific password when prompted. Use the exact certificate identity from `security find-identity`:

```bash
export BLINKO_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"
export BLINKO_NOTARY_PROFILE="BlinkoNotary"
bash Scripts/build.sh --release
```

The script signs the app with hardened runtime and a timestamp, notarizes and staples the app, checks Gatekeeper, creates and signs the DMG, then notarizes and staples the DMG. A failed check stops the script. The final checksum is generated after packaging.

Share `Blinko.dmg` and its checksum. Recipients can compare `shasum -a 256 Blinko.dmg` with the published hash, open the DMG, drag Blinko into Applications, eject the image, and launch the installed app. Xcode is not needed on the recipient's Mac. Permissions must be granted on that Mac; they are not pre-granted by a DMG.

For installation troubleshooting:

```bash
codesign -d --entitlements :- /Applications/Blinko.app
find /Applications/Blinko.app -name '*.appex'
codesign --verify --deep --strict --verbose=2 /Applications/Blinko.app
spctl --assess --type execute --verbose=4 /Applications/Blinko.app
```

Standalone should have the Automation entitlement, no application-groups entitlement, and no embedded `.appex`. For repeated permission prompts, quit older copies, confirm which edition is installed, and note which feature triggers the prompt. Avoid deleting protected containers or resetting all privacy permissions.

Apple references: [Notarizing macOS software](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution), [Safely open apps](https://support.apple.com/en-us/102445).

## Project layout

| Path | Purpose |
|---|---|
| `BlinkoApp.swift` | App lifecycle and menu bar |
| `Models/` | Local/shared preferences and widget intents |
| `Engine/` | Eye motion and mood |
| `Windowing/` | Per-display AppKit panels, placement, and expansion |
| `Views/` | Eyes and Settings |
| `Features/` | Utility state, Spotify reader, and panel UI |
| `Widget/` | Optional widget |
| `Config/` | Info plists and entitlements |
| `Scripts/` | Build, distribution, and documentation rendering |
| `docs/images/` | README previews and illustrations |

To regenerate the four UI preview images on a Mac with Swift 6+ and a macOS 15+ SDK (Command Line Tools or full Xcode):

```bash
bash Scripts/render-docs.sh
```

The renderer uses the real `Eyes` and `UtilityPanel` views with sample content. It does not start Spotify polling, request calendar access, or capture your desktop. The distribution diagram is a separate illustration.

## Verification and remaining work

The standalone Debug build has passed for Apple Silicon and Intel. The Command Line Tools-only build has also generated and verified a universal standalone app and DMG using Swift 6.1.2 with the macOS 15.5 SDK; it used no Xcode project build. Music and Focus layouts have been rendered and visually inspected. Live Spotify reads have verified playback state, track metadata, artwork URL, duration, position, and volume. This does not establish end-to-end verification of every control, permission flow, or distribution path.

Before shipping, check:

1. Launch standalone; confirm there is no App Group entitlement or embedded extension.
2. Check monitor placement, eye styles, click-through, hover expansion, header clicks, and Escape.
3. Play Spotify before and after launching Blinko; check artwork, progress, play/pause, skips, volume, paused state, and quitting Spotify. Test Automation access allowed and denied, then Retry. Confirm no song text appears beside the compact eyes.
4. Start a one-minute Focus session; pause/resume, reset, and verify completion.
5. Test Calendar access allowed and denied, and Battery on a laptop and desktop.
6. Enable clipboard capture, search/copy/clear, and confirm privacy mode hides content and pauses capture and Spotify refresh.
7. Drag a file into and out of the shelf; verify notes persist after relaunch.
8. Test fallback media keys with and without Accessibility access.
9. Validate signing/notarization and installation on another Mac; separately configure and test the widget edition.

Still planned: universal Now Playing metadata, audio-reactive eyes, AirPods battery, CPU/memory HUD, automatic meeting alerts, automatic screen-sharing detection, Windows file transfer, a global hide hotkey, Liquid Glass materials, and signed updates. A full activity priority queue is also future work. Existing GooglyNotch settings are not migrated automatically.

Inspired by the [Veylit Dynamic Island project](https://dev.to/codesavan/how-i-built-a-free-dynamic-island-for-the-mac-in-swift-with-no-xcode-project-m8c). This implementation extends the supplied GooglyNotch source; no Veylit source was copied. No repository license has been assumed.
