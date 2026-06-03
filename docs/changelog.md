# Changelog

All notable repairs to BMS Connect will be documented in this file.

## [1.0.0] - 2026-06-04
### Fixed
- Resolved `events_screen.dart` unmatched brace compile issues.
- Refactored `AuthStateNotifier` from `StateNotifier` to modern `Notifier` resolving all compile and constructor deprecations.
- Replaced invalid `EdgeInsets.bottom(...)` constructors with `EdgeInsets.only(bottom: ...)`.
- Fixed theme `CardTheme` type mismatch by refactoring to `CardThemeData`.
- Fixed FontWeight enum getter mismatch (`FontWeight.extrabold` replaced with `FontWeight.w800`).
- Removed unused imports in `admin_repository.dart`.
- Fixed relative router imports in `login_screen.dart`.
- Executed `dart format .` on the entire workspace.
- Configured and committed all Firebase configurations and plist files.
