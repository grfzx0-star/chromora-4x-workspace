# Chromora 4X

![Project identity](assets/repository-identity.svg)

![stars](docs/badges/stars.svg) ![forks](docs/badges/forks.svg)

[![Platform](https://img.shields.io/badge/Platform-Google%20Chrome-4285F4?logo=googlechrome&logoColor=white)](https://www.google.com/chrome/)
[![Manifest](https://img.shields.io/badge/Manifest-V3-brightgreen)](https://developer.chrome.com/docs/extensions/develop/)
[![Layout](https://img.shields.io/badge/Layout-2%C3%972%20Workspace-7C3AED)](#workspace-layout)
[![Language](https://img.shields.io/badge/JavaScript-ES6%2B-F7DF1E?logo=javascript&logoColor=black)](https://developer.mozilla.org/en-US/docs/Web/JavaScript)
[![Status](https://img.shields.io/badge/Status-Development-blue)](#project-status)
[![License](https://img.shields.io/badge/License-TBD-lightgrey)](#license)

**Four AI Assistants. One Workspace.**

Chromora 4X is a full-screen Chrome workspace designed to organize four AI assistants in a single 2×2 interface.

It provides independent panes, quick assistant switching, focus mode, editable URLs, and keyboard shortcuts — helping users manage multiple AI sessions from one workspace.

---

## Screenshots & Preview

The following screenshots show the Chromora 4X workspace interface and its development views.

| Preview 1 | Preview 2 | Preview 3 |
|---|---|---|
| ![Chromora 4X screenshot 1](Screenshot%202026-12-14%20091616.png) | ![Chromora 4X screenshot 2](Screenshot%202026-12-14%20091653.png) | ![Chromora 4X screenshot 3](Screenshot%202026-12-14%20093904.png) |
| ![Chromora 4X screenshot 4](Screenshot%202026-12-14%20094038.png) | ![Chromora 4X screenshot 5](Screenshot%202026-12-14%20094215.png) | ![Chromora 4X screenshot 6](Screenshot%202026-12-14%20094429.png) |
| ![Chromora 4X screenshot 7](Screenshot%202026-12-14%20104123.png) | ![Chromora 4X screenshot 8](Screenshot%202026-12-14%20110207.png) | ![Chromora 4X screenshot 9](Screenshot%202026-12-14%20113921.png) |

---

## Workspace Layout

```text
┌──────────────────────┬──────────────────────┐
│                      │                      │
│    Assistant 01      │    Assistant 02      │
│                      │                      │
├──────────────────────┼──────────────────────┤
│                      │                      │
│    Assistant 03      │    Assistant 04      │
│                      │                      │
└──────────────────────┴──────────────────────┘
```

## Features

| Feature | Description |
|---|---|
| 2×2 Workspace | Four assistants displayed side by side. |
| Independent Panes | Each pane maintains its own destination. |
| Quick Switching | Switch between assistant panes. |
| Focus Mode | Expand one pane for focused work. |
| URL Editing | Customize the URL assigned to each pane. |
| Keyboard Shortcuts | Control workspace navigation efficiently. |

## Technology Stack

- Google Chrome
- Chrome Extensions Manifest V3
- JavaScript
- HTML5
- CSS3

## Installation

1. Download the latest available project archive from the repository.
2. Extract the ZIP archive.
3. Open `chrome://extensions/` in Google Chrome.
4. Enable **Developer mode**.
5. Click **Load unpacked**.
6. Select the extracted extension directory containing `manifest.json`.

## Browser Compatibility

Designed for Google Chrome with Manifest V3.

Compatibility with other Chromium-based browsers requires separate verification.

## Security & Privacy

Chromora 4X is designed as a browser-based workspace.

- Assistant destinations are configurable.
- Each pane has an independent workspace context.
- Third-party website security policies remain outside Chromora's control.
- No claim is made that CSP or X-Frame-Options restrictions are bypassed.

Actual permissions, network behavior, and data handling should be reviewed against the current source code before release.

## Project Status

**Development — P0 Baseline under review.**

The repository contains multiple historical ZIP archives. Their contents and test status should be verified before selecting a release baseline.

## Repository Structure

```text
chromora-4x-workspace/
├── README.md
├── workspace.css
├── PS-035-GitHub-Upload.ps1
├── chromora-4x-workspace-v0.2.zip
├── chromora-4x-workspace-v0.3.zip
├── chromora-4x-workspace-v0.4.zip
├── chromora-4x-workspace-v0.4.1.zip
└── chromora-4x-workspace-v1.1.0.zip
```

*This is a partial overview of the currently visible repository files, not a complete source tree.*

## License

To be determined.

---

**Chromora 4X — Four assistants, one screen.**
