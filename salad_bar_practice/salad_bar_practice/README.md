# Loose Leaf Salad Bar | Real-Time Restaurant Ordering & Kitchen Portal

Loose Leaf Salad Bar is a cloud-hosted restaurant ordering application and staff kitchen management dashboard built with **Flutter Web, Dart, Cloud Firestore, and Firebase Authentication**. It enables customers to browse a live menu and place orders without friction while giving authenticated staff real-time control over inventory and order fulfillment.

**Live App:** https://web.app

## System Architecture

```text
[ Customer Menu UI (Flutter Web) ] ──(Public Write + Validation)──► [ Cloud Firestore ]
                                                                          ▲
[ Staff Kitchen Portal (Auth Guarded) ] ──(RBAC Read/Write)───────────────┘
```

## Key Engineering Highlights

* **Real-Time Menu & Order Sync:** Uses Cloud Firestore real-time listeners (`StreamBuilder`) so out-of-stock toggles, new menu items, and incoming orders reflect immediately across customer and kitchen views without page reloads.
* **Role-Based Access Control (RBAC):** Protects administrative actions—creating menu items, editing descriptions/prices, toggling item availability, and advancing order statuses (`pending` → `completed`)—behind Firebase Authentication.
* **Database-Level Security & Validation:** Enforces custom Firestore Security Rules that permit public order creation only when payloads match strict field types, required keys, and initial `pending` status constraints.
* **Production Cloud Deployment:** Configured multi-target Firebase Hosting (`loose-leaf-salad-bar.web.app`) with authorized authentication domains for seamless production access.

## Tech Stack

* **Frontend:** Flutter Web, Dart
* **Backend & Database:** Cloud Firestore (NoSQL), Firebase Authentication
* **Hosting & Tooling:** Firebase Hosting, Git / GitHub

## Local Quick Start

1. **Install dependencies:** `flutter pub get`
2. **Run locally in Chrome:** `flutter run -d chrome`
3. **Build & deploy to Firebase:**
   ```bash
   flutter build web
   firebase deploy --only hosting:main
   ```
