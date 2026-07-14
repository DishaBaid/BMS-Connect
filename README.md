# BMS Connect 🎓

[![Flutter](https://img.shields.io/badge/Flutter-v3.0+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Clean Architecture](https://img.shields.io/badge/Architecture-Clean%20%2F%20Feature--First-0052CC)](https://pub.dev/packages/flutter_riverpod)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**BMS Connect** is a high-performance, mobile-first College ERP (Enterprise Resource Planning) and Management System built using Flutter and Firebase. Designed with enterprise-grade modular architecture and strict security constraints, it streamlines communication, attendance tracking, marks management, and leave pipelines across students, faculty, and administrators.

---

## 🚀 Key Features

*   **Role-Based Access Control (RBAC):** Distinct dashboards, route guards, and workflows for **Students**, **Teachers**, **HODs**, **Admins**, and **Super Admins**.
*   **Academics & Attendance Tracker:** 
    *   Interactive student GPA/CGPA charts showing academic progression.
    *   Continuous Internal Evaluation (CIE) marks dashboards.
    *   Real-time attendance register allowing teachers to record data by section (e.g. CSE-A).
*   **Leave Management Workflow:** Student leave submission portal featuring HOD review pipelines, document attachment reference fields, and feedback logs.
*   **Administrative Bulletin Board:** Notice board categorized by academic updates or events, supporting department-level filters and RSVPs.
*   **Strict Security Safeguards:** Production-ready Firestore Security Rules implementing field-level updates, registration state validation, and administrative log tracking.
*   **Developer Data Seeding:** Integrated mock-data seeding engine that dynamically configures multi-app authentication contexts and mock data structures without logging out active users.

---

## 🛠 Tech Stack & Architecture

*   **UI/Framework:** Flutter & Dart
*   **State Management:** Riverpod (using clean, testable `Notifier` streams)
*   **Navigation:** GoRouter (with reactive path redirects checking authorization levels and approval status)
*   **Backend Database:** Cloud Firestore (structured collections with sub-collections for academic records)
*   **Authentication:** Firebase Auth (dynamic token claims and multi-tenant setup support)

### Directory Layout

The codebase implements a **Feature-First Clean Architecture** system to maintain high cohesion and low coupling:

```text
lib/
├── core/               # Routing, themes, constants, and global utility configurations
├── shared/             # Reusable UI cards, custom buttons, inputs, and layout decorations
└── features/
    ├── auth/           # Login, registration, role selection, and approval guard flows
    ├── academics/      # Marks distribution, GPA indicators, and subject analytics
    ├── attendance/     # Mark attendance sheets, filters, and records history
    ├── leave/          # Leave application submittals and review state pipelines
    ├── notices/        # Circular bulletins and RSVP-ready event items
    └── dashboard/      # Unified home interfaces containing role-restricted quick actions
```

---

## 🔒 Security Architecture (Firestore Rules)

Unlike basic applications, BMS Connect implements robust field-level validation:
*   **Privilege Lock:** Users updating their own profiles are forbidden from editing structural fields like `primaryRole`, `assignedRoles`, and `approvalStatus`.
*   **Creation Guards:** Document instantiation is restricted to the specific resource owner or administrators holding explicit access permissions (`manage_users`, `manage_roles`, `approve_leaves`).
*   **Audit Logging:** Critical system state modifications auto-generate audit trails protected against deletion.

---

## ⚙️ Setting Up Locally

### Prerequisites
*   Flutter SDK (v3.0.0+)
*   Dart SDK
*   Firebase CLI installed and configured

### Installation Steps

1. **Clone the repository:**
   ```bash
   git clone https://github.com/dakshsingh7/BMS-Connect.git
   cd BMS-Connect
   ```

2. **Install Flutter packages:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase:**
   Initialize a Firebase project and add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) files to their respective platforms.

4. **Deploy Security Rules:**
   ```bash
   firebase deploy --only firestore
   ```

5. **Run the Application:**
   ```bash
   flutter run
   ```

6. **Seed Database (Staging/Demo):**
   *   Log in using the Super Admin credentials (`admin@gmail.com` / `adminadmin`).
   *   Tap the **Database Seeder** button in the dashboard to populate full academic tables, leave requests, attendance history, and mock accounts automatically.

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
