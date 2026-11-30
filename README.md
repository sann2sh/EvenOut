# EvenOut

EvenOut is a smart group expense management application designed to eliminate the friction of shared expenses. Targeted for eSewa users in Nepal, it handles expense logging, scanning, splitting, tracking, and settling debts—with gamification built in to encourage fast repayments.

## 📱 App Previews

<div align="center">
  <img src="frontend_evenout/UI_screenshots/Light/Home.png" width="200" alt="Home Light" />
  <img src="frontend_evenout/UI_screenshots/Dark/Home.png" width="200" alt="Home Dark" />
  <img src="frontend_evenout/UI_screenshots/Light/GROUPS%20.png" width="200" alt="Groups Light" />
  <img src="frontend_evenout/UI_screenshots/Dark/Login%20Page.png" width="200" alt="Login Dark" />
  <img src="frontend_evenout/UI_screenshots/Light/Screenshot%202026-06-03%20004846.png" width="200" />
  <br/>
  <em>See the <a href="frontend_evenout/README.md">Frontend UI Gallery</a> for all screenshots, including the Chaos Roulette Spin Wheel and OCR scanning.</em>
</div>

## 🏗️ Architecture & Technology Stack

The project uses a monorepo architecture pairing a Flutter mobile client with a NestJS + Supabase PostgreSQL backend.

- **Mobile Frontend**: Flutter (Dart) with Riverpod, GoRouter, local SQLite offline queue (`sqflite`), camera/gallery capture (`image_picker`), and Firebase Cloud Messaging (`firebase_messaging`).
- **Backend API**: TypeScript + Node.js + NestJS 11 (`@nestjs/schedule` cron jobs, 37 REST endpoints).
- **Database & BaaS**: Supabase (PostgreSQL, Row-Level Security across 11 tables, `peer_balances` SQL ledger view, PL/pgSQL triggers, Auth, Storage).
- **AI & Notifications**: Anthropic Claude Vision (`claude-sonnet-4-6`) for structured Nepali receipt OCR, Firebase Admin SDK (FCM) for manual and scheduled payment nudges.

### Repository Structure
```
/evenout-monorepo
├── /backend-evenout  # NestJS 11 API + Supabase SQL migrations & views
├── /frontend_evenout # Flutter mobile application (Riverpod + sqflite offline queue)
└── /docs             # Architecture & API documentation
```

## ✨ Core Features

1. **The Ledger Engine (`peer_balances` SQL View)**: Tracks group and P2P obligations in PostgreSQL with Row-Level Security, database triggers, and settlement recording.
2. **Offline-First Expense Queue**: Logs expenses locally in SQLite (`sqflite`) when offline and replays them idempotently (`UPSERT` on client-generated UUIDs) when connectivity returns.
3. **Multimodal AI Receipt OCR**: Uploads receipt photos (supporting eSewa/Khalti, VAT, and handwritten Nepali bills) to Claude Vision (`claude-sonnet-4-6`) to extract structured NPR line items and confidence scores.
4. **Greedy Debt Simplification**: Two-pointer settlement engine (`BalancesService`) that matches largest debtors against largest creditors to minimize the total number of transfers needed to settle a group.
5. **Automated & Manual Payment Nudges**: Push notifications via Firebase Cloud Messaging, including a daily scheduled `@Cron` job that detects unsettled splits older than 3 days and reminds debtors.
6. **Flexible & Gamified Splitting**: Supports equal, exact, percentage, and randomized "Chaos Roulette" splits across groups and P2P friendships.

## 🛠️ Getting Started

### Backend Setup
- Navigate to `/backend-evenout`.
- Configure your `.env` variables for Supabase and APIs.
- Run `npm install` and `npm run start:dev`.

### Frontend Setup
- Navigate to `/frontend_evenout`.
- Run `flutter pub get`.
- Run `flutter run` on your preferred emulator or device.

---
*Built to make settling up seamless, fun, and fast.*
