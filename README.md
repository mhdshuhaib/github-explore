# GitHub Explorer

A Flutter app for searching GitHub developers and exploring their public
repositories.

**Flutter:** 3.47 · **Dart:** ^3.13.0

## Features

- **Search** — look up any GitHub handle, with inline username validation
  and duplicate-request protection.
- **Profile** — avatar, name, bio, company, location, and compactly
  formatted follower/following/repo counts.
- **Repositories** — name, description, language, stars, last updated; sort
  by stars or recency; forked/archived badges; pull-to-refresh.
- **Recent searches** — last five handles saved on-device, tap to re-run,
  swipe to remove or clear all.
- **Error handling** — human-readable messages for offline, timeout, 404,
  rate limits, and server errors, with retry where it helps.
- **Theming** — light and dark themes, persisted across launches.
- **Accessibility** — screen-reader labels, 48pt tap targets, reduced-motion
  support, scalable text.

## Run

```bash
flutter pub get
flutter run
```

No API key required — uses the public, unauthenticated GitHub API.
