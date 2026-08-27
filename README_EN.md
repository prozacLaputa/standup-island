# StandUp Island · 起身岛

[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-000000?logo=apple)](https://www.apple.com/macos/)
[![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)](https://www.swift.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-2ea44f.svg)](LICENSE)

[简体中文](README.md) | English

> A tiny droplet living at the top of your Mac, gently reminding you to hydrate and move.

<p align="center">
  <img src="docs/screenshots/settings-light.png" width="820" alt="StandUp Island settings in light mode">
</p>

## Overview

StandUp Island is a native macOS menu bar app. During your chosen working hours, it expands a Dynamic-Island-inspired panel at the top of the screen and nudges you to drink water, walk around, or relax your shoulders.

Everything runs locally. The app has no network access, collects no data, and does not modify the system notch. The floating reminder uses AppKit, while the settings experience is built with SwiftUI.

## Features

- Animated top-screen reminder with configurable visibility
- An original water-droplet companion named Xiao Di
- Rotating hydration, movement, and shoulder-relaxation prompts
- System, light, and dark appearance options
- Configurable interval, weekdays, and daily active hours
- Defaults to Monday–Friday, 09:00–21:00, every 60 minutes
- Reminders stay for 60 seconds by default, can be adjusted from 15–300 seconds, or kept visible until clicked
- Reminder slots stay anchored to the active-hours start; previews and button clicks never shift the cadence
- Complete now or snooze for 10 minutes
- Keeps a due reminder while the Mac is locked, the display is asleep, or the system is sleeping, then catches up once within 30 minutes
- Quick pause, preview, and settings access from the menu bar
- Settings stored locally in UserDefaults

## Screenshots

| Light settings | Dark settings |
| --- | --- |
| ![Light settings](docs/screenshots/settings-light.png) | ![Dark settings](docs/screenshots/settings-dark.png) |

![Dynamic-island reminder](docs/screenshots/island-reminder.png)

## Requirements

- macOS 13 Ventura or later
- The current Release build targets Apple Silicon (arm64)

## Install

1. Download `StandUpIsland-v1.1.0-macos-arm64.zip` from the [latest Release](https://github.com/prozacLaputa/standup-island/releases/latest).
2. Unzip it and drag “起身岛.app” into Applications.
3. On first launch, right-click the app in Finder and choose Open.

The public build is ad-hoc signed and not yet notarized with an Apple Developer ID. Keep Gatekeeper enabled; using Finder’s Open action preserves the normal macOS safety prompt.

## Usage

1. Launch the app and find the droplet icon in the menu bar.
2. Open Settings to choose the interval, reminder visibility, active days, hours, and appearance. You can also keep reminders visible until you act.
3. Use “Test Dynamic Island” for a preview that does not change the real schedule.
4. When a reminder appears, mark it complete or snooze for 10 minutes; snoozing does not shift the next regular slot.
5. If a reminder becomes due while the Mac is locked or asleep, the app catches up once when you return within 30 minutes. Older reminders are skipped.

The app must remain running to deliver reminders. After quitting or restarting your Mac, open it again manually.

## Keyboard Shortcuts

| Shortcut | Action |
| --- | --- |
| ⌘, | Open Settings |
| ⌘Q | Quit StandUp Island |

## Development

```sh
./scripts/test.sh
./scripts/build-app.sh
```

The app bundle is written to `dist/起身岛.app`. The project uses Swift Package Manager and has no third-party runtime dependencies.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## License

Released under the [MIT License](LICENSE).
