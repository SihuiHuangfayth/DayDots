# DayDots

A minimal native macOS desktop widget for weekly habit tracking and daily task management, built with SwiftUI, WidgetKit and App Intents.

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue) ![SwiftUI](https://img.shields.io/badge/SwiftUI-WidgetKit-orange) ![MIT](https://img.shields.io/badge/license-MIT-green)

## Widget preview

![Illustrative preview of Weekly Habits and Today's Tasks](docs/widget-preview.svg)

*Illustrative mockup with sample data; not an actual macOS screenshot. Appearance varies with system settings.*

## Features

- Interactive weekly habit grid with up to five customizable habits and six colors.
- Browse previous or future weeks and return to the current week.
- Add, complete and delete daily tasks; manually carry unfinished tasks forward.
- Small and medium task widgets, plus a medium habit widget.
- Local JSON storage shared between the app and widgets; no cloud service required.

## Build from source

Requires macOS 14 or later and a compatible Xcode version (15 or later). An Apple signing team with the required App Groups capability is needed.

1. Clone this repository and open `DayDots.xcodeproj` in Xcode. XcodeGen is optional; if regenerating the project, use `project.yml` and recheck signing afterward.
2. In Signing & Capabilities, select the same signing team for both `DayDots` and `DayDotsWidget`. Change the bundle identifiers to unique values if needed; the widget identifier must start with the app identifier followed by a dot.
3. Configure the same authorized App Group in both targets. Replace `YOUR_TEAM_ID.com.example.DayDots` in `Shared/Store.swift`, both `.entitlements` files and `project.yml` with that exact identifier. A macOS team-prefixed identifier worked in the original local installation; use the identifier authorized for your team. Personal Team support may vary.
4. Select the DayDots scheme and My Mac, then press Command-R.
5. Right-click the desktop, choose Edit Widgets, search for DayDots, and add Weekly Habits and Today's Tasks.
6. To use without Xcode, copy the built DayDots.app into Applications, quit Xcode, launch the installed app and re-add the widgets if needed.

For colored dots, choose Full-color in System Settings > Desktop & Dock > Widgets, where available.

## Storage and limitations

Data is stored in `state.json` in the shared App Group container. No account or network service is used. Widget refresh timing is controlled by macOS; the app also has a Refresh button. Concurrent writes can overwrite changes, and a read failure can fall back to default state. Back up important data. The original local build was tested on its author's Mac; this sanitized source package has not been rebuilt on macOS. No signed or notarized binary is included.

## Project structure

- `App/`: SwiftUI management app
- `Widget/`: WidgetKit views and App Intents
- `Shared/`: data models and JSON storage
- `DayDots.xcodeproj`: Xcode project
- `project.yml`: optional XcodeGen configuration

[中文说明](README_CN.md)
