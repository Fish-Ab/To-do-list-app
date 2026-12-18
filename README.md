# Daylist

A clean, two-screen to-do list app built with Flutter. It demonstrates Material 3 theming, named-route navigation, animated transitions and progress updates, and shared app state using `ChangeNotifier`.

## Screens

- **Today:** Daily progress, task filters, completion toggles, and swipe-to-delete.
- **New task:** Validated task entry with optional notes, category selection, and due-date picker.

## Run

1. Install the Flutter SDK and ensure `flutter` is on your PATH.
2. From this directory, run `flutter pub get`.
3. Run `flutter run` and select a device or emulator.

Tasks are kept in memory for the current app session; no backend or persistence is configured.