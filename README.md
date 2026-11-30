# Ladybird App — School Management Mobile Application

The official mobile application for **Ladybird Group of Schools**, powered by Flutter (Dart).

> **Motto:** *High Moral Standards, Academic Excellence*

## 🎯 Target Overview
- **Target Type:** Mobile Application (Android APK/AAB, iOS)
- **Institution Identifier:** `ladybird` (Voucher Prefix: `LB`)
- **Corresponding Web Target:** [Ladybird Web (`ladybird-web`)](https://github.com/cavindelrey-jpg/ladybird-web)
- **Tech Stack:** Flutter 3.x, Dart 3, Provider, SQLite (sqflite), Firebase, Supabase

## 🏛️ Ecosystem Relationship & Architecture
This repository represents the **APP** development target for Ladybird Group of Schools, paired with the **WEB** target (`ladybird-web`).

```
+--------------------------------------------------------------------------+
|                       LADYBIRD GROUP OF SCHOOLS ECOSYSTEM                |
+------------------------------------+-------------------------------------+
|   MOBILE TARGET (Flutter)          |   WEB TARGET (React + Vite)         |
|   Repo: ladybird_app               |   Repo: ladybird-web                |
|   - Mobile-first student app       |   - Desktop-first responsive portal |
|   - Native touch UI & offline sync |   - Administrative dashboards       |
|   - Android APK & iOS build targets|   - Fast browser curriculum reader  |
+------------------------------------+-------------------------------------+
                                     |
               +---------------------+---------------------+
               | SHARED BACKEND INFRASTRUCTURE             |
               | - Database: Supabase PostgreSQL (Shared)  |
               | - Auth: Unified User & Staff Accounts     |
               | - School Code: ladybird (LB)              |
               +-------------------------------------------+
```

## 🎨 Visual Identity
- **Primary Color:** `#1E6FEB` (Cobalt Blue)
- **Secondary Color:** `#0B1F4D` (Midnight Navy)
- **Accent Color:** `#F4B400` (Warm Amber)
- **Official Asset:** `assets/branding/ladybird_logo.jpg`

## 🛠️ Development & Build Guide

### Prerequisites
- Flutter SDK >= 3.24.0 (Dart >= 3.5.0)
- Android Studio / Android SDK (Java 17)

### Run Locally
```bash
flutter pub get
flutter run --dart-define=BRAND_ID=ladybird --dart-define=APP_MODE=school
```

### Build Release APK
```bash
flutter build apk --release --dart-define=BRAND_ID=ladybird --dart-define=APP_MODE=school
```
