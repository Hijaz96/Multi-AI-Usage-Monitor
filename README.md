# Multi-AI Usage Monitor v3.1.0

## macOS desktop monitor

### Install the Mac package

[Download Multi-AI Usage Monitor 1.1 for Mac](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/download/macos-v1.1/Multi-AI-Usage-Monitor-1.1.pkg) · [Release notes](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/tag/macos-v1.1)

On Apple silicon or Intel with macOS 14 or later, install Python 3.9+ and Codex CLI or a supported app that includes it. Check Python in Terminal with `python3 --version`. If Python is missing or older than 3.9, run `brew install python` with Homebrew, or run `open https://www.python.org/downloads/macos/` and install the macOS package. Check the version again in a new Terminal window.

Python runs the monitor’s helper scripts. Local token charts only need Python and existing session logs. Live quotas, account status and reset credits use Codex CLI. If Account & Settings detects the CLI bundled with ChatGPT or Codex, skip the separate CLI installation.

Quit the monitor before upgrading. Double-click `Multi-AI-Usage-Monitor-1.1.pkg` and follow Installer. In Finder press Shift-Command-H, open Applications and launch Multi-AI Usage Monitor. The monitor starts automatically on subsequent logins.

The local package is unsigned and has not been notarized. macOS may block installation. For a local source build, follow the commands below.

To uninstall, quit the app and remove `~/Applications/Multi-AI Usage Monitor.app` and `~/Library/LaunchAgents/org.local.multiaiusage.login.plist`. Log out and back in.

### Build from source

Run `bash macos/package.sh` to create and verify a universal installer under `build/`. Optional environment variables `SIGN_IDENTITY` and `INSTALLER_IDENTITY` select app and installer signing identities. Notarization is separate.

Build on your Mac with Apple Command Line Tools (Swift and Python 3) and a signed-in Codex CLI. The reader checks ChatGPT and Codex app bundles, common Homebrew paths and PATH.

```sh
bash macos/build.sh
open "build/Multi-AI Usage Monitor.app"
```

The menu bar shows remaining five-hour (5h) and weekly (W) quota plus available reset credits (↻). A dash means unavailable.

Drag the header to move the panel. Click the yellow minus to minimize to the menu bar. Click the bar chart icon and choose Show / Hide Dashboard to restore it. Choose 7 or 30 days for local token totals. The chart ends with today. Quotas and history refresh every five minutes by default. Open Settings from the menu bar or gear icon to choose 1, 5 or 15 minutes, preview Numbers, Bars or Rings, and select Theme, Cyan, Green or Amber. Save applies the changes. Use the bar chart icon in the menu bar to show or hide the panel, keep it above other windows, refresh or quit.

The monitor starts with a compact desktop tile behind normal windows. Drag the header to preview the snapped position, then release to place it. Click the pencil or choose Edit Widget from the menu bar. Pick Small, Medium or Large, or drag the bottom-right handle to preview a size. Click the checkmark to finish. The monitor saves the size and position locally. Its grid is independent of Apple widgets. Use Desktop Widget in the menu bar to hide or restore it. Click Dashboard for token history. Keep the menu-bar app running. This tile is managed by the app and does not appear in Edit Widgets.

The desktop sizes are 164 × 164, 344 × 164 and 344 × 344 points. The tile uses your chosen accent when the desktop is active or you edit the tile. It turns monochrome when normal windows return after Show Desktop, even if Finder stays active, or when another app takes focus. Hovering does not change the colors.

The experimental WidgetKit build (WIDGETKIT=1 bash macos/build.sh) is disabled by default because the extension crashed during registration on macOS 27. It shares only quota values, credits, reset times, update time and display preferences via ~/.local/state/multi-ai-monitor/usage.json.

For a signed WidgetKit test with full Xcode and XcodeGen, run `cd macos && xcodegen generate && open MultiAI.xcodeproj`. Choose the same development team for Monitor and CodexQuota, quit the standalone build, run Monitor and check Edit Widgets for Codex Usage. This configuration suppresses the standalone desktop tile. The signed build has not been verified.

Choose Reset quota… in the menu bar or Reset… on the panel or widget to open a confirmation. Use 1 Credit requests a real reset on the current Codex account. Cancel leaves credits untouched. Open Account & Settings from the menu bar to check your Codex email and plan, refresh account status or sign in and out. Sign-out affects the shared Codex session immediately and requires confirmation. Account details are excluded from the widget snapshot. To keep the app outside the checkout, quit it and copy the built app to Applications.

## Kubuntu / KDE Plasma 5

[Download the Kubuntu installer](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/download/kubuntu-v3.1.1/multi-ai-usage-monitor_3.1.1_all.deb) · [Release notes](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/tag/kubuntu-v3.1.1)

Open the .deb in Discover or the local package installer and click Install. Right-click the desktop, choose **Add Widgets** and search for **Multi-AI Usage Monitor**. Log out and back in if needed. This package targets Plasma 5 with Qt 5.15, including Kubuntu 24.04. Plasma 6 is unsupported.

The system package installs under `/usr/share/plasma/plasmoids`. A previous install.sh copy in `~/.local/share/plasma/plasmoids/org.local.multiaiusage` overrides it. Back up and move that copy outside the plasmoids folder before switching. Remove the package with `sudo apt remove multi-ai-usage-monitor`. Build on Ubuntu with `bash kubuntu/package.sh`.

<!-- SCREENSHOT_GALLERY_START -->
## Screenshots

See Multi-AI Usage Monitor in action on KDE Plasma 5.

### Dashboard and token analytics

| Main dashboard | Token analytics and controls |
|:---:|:---:|
| ![Multi-AI Monitor dashboard](screenshots/dashboard.png) | ![Token usage analytics](screenshots/token-analytics.png) |

### Responsive widget layouts

| Extra small | Small |
|:---:|:---:|
| ![Extra-small widget](screenshots/widget-xs.png) | ![Small widget](screenshots/widget-small.png) |

| Medium | Large |
|:---:|:---:|
| ![Medium widget](screenshots/widget-medium.png) | ![Large widget](screenshots/widget-large.png) |

### Settings and customization

| Numbers | Bars | Rings |
|:---:|:---:|:---:|
| ![Numbers meter style](screenshots/settings-numbers.png) | ![Bars meter style](screenshots/settings-bars.png) | ![Rings meter style](screenshots/settings-rings.png) |

> Screenshots show example quota and token usage values. Claude and Custom API options are marked as coming soon.
<!-- SCREENSHOT_GALLERY_END -->


KDE Plasma 5 widget for Codex account quota and local token analytics.

## Features
- Adaptive desktop layouts (XS, Small, Medium, Large)
- Compact panel widget with click-to-open report
- 5-hour and weekly remaining quota display
- 7/30-day local token usage chart
- Account status, login/logout and reset-credit confirmation

## Requirements
- KDE Plasma 5 with `PlasmaCore 2.0` and QtQuick Controls 2
- Python 3
- Codex CLI for account features. The .deb checks the ChatGPT Desktop path, local npm, ~/.local/bin, /snap/bin and PATH.
- Existing Codex session JSONL files under `~/.codex/sessions` for token history

## Alternative per-user install
Extract the release and run `bash install.sh` from its directory.
The installer backs up an existing widget, installs required helper scripts and
replaces the original developer-specific `/home/uitm/` QML paths with your home directory.

**Important:** The installer has not been tested on another machine. The Codex
CLI location is currently specific to the ChatGPT Desktop Linux environment;
other distributions or CLI installs may require modifying the helper scripts.
Restart Plasma to reload the widget if necessary.

## Privacy and caution
Token report scans local JSONL session files but uses only token metadata.
Do not upload your `~/.codex` directory, account credentials or local state.
The Reset Credit action can consume a real credit; use only intentionally.
Login/logout may affect the shared Codex authentication session.

## License
No license has been selected yet. Do not assume open-source reuse rights
until the project owner adds a license.
