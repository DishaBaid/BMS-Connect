# BMS Connect System Architecture

BMS Connect is a mobile-first college management system built with Flutter and Firebase. It employs a Feature-First Clean Architecture structure.

## Core Pillars
1. **Frontend Layer (Flutter & Riverpod)**: Handles reactive state management using standard Notifiers. State maps directly to isolated feature blocks.
2. **Navigation (GoRouter)**: Configured with reactive redirects to guard routes against unauthorized roles or pending user statuses.
3. **Backend Layer (Firebase)**: Provides modular auth streams, dynamic document querying, and audit-logging.

## Directory Layout
* `lib/core`: App-wide routers, styling parameters, and constants.
* `lib/features`: High-cohesion folders containing domains, repositories, and UI widgets for Auth, Attendance, Academics, Notices, and Leaves.
* `lib/shared`: Cross-feature UI cards, button layouts, and decorators.
