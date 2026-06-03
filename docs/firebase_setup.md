# Firebase Setup & Verification Guide

This document lists the configured credentials and setups verified for BMS Connect.

## Configured Targets
* **Project ID**: `bms-connect-c55b9`
* **Platforms**: iOS, Android, macOS, Web

## Local Configuration Deliverables
* **Android**: [google-services.json](file:///Users/dakshsingh/Documents/App/mad_lab/android/app/google-services.json) verified.
* **iOS**: [GoogleService-Info.plist](file:///Users/dakshsingh/Documents/App/mad_lab/ios/Runner/GoogleService-Info.plist) verified.
* **macOS**: [GoogleService-Info.plist](file:///Users/dakshsingh/Documents/App/mad_lab/macos/Runner/GoogleService-Info.plist) verified.
* **Dart Bindings**: Configured in [firebase_options.dart](file:///Users/dakshsingh/Documents/App/mad_lab/lib/firebase_options.dart) for seamless dynamic platform resolution.

## Verification Checklist
- [x] firebase_core package dependency added.
- [x] main.dart calls WidgetsFlutterBinding.ensureInitialized() before initializing Firebase options.
