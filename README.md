# Nexora Operator (CNC / VMC Mobile App)

Flutter companion app for CNC and VMC shop-floor operators. Operators sign in, view assigned machines and pending jobs, pick a machine, and start or stop work while managers monitor live progress on the Nexora ERP web dashboard.

## Prerequisites

- Flutter 3.47.x (Dart 3.13.x)
- Running `cnc-vmc-api` (default local port `8001`)

## Run Locally

```bash
flutter pub get
# Web / Linux desktop (defaults to http://127.0.0.1:8001)
flutter run -d chrome
# Android emulator (defaults to http://10.0.2.2:8001)
flutter run
# Custom API URL
flutter run --dart-define=API_BASE_URL=http://<YOUR_LAN_IP>:8001
```

You can also change the API Server URL directly from **Server Settings** on the login screen.

## Synthetic Local Demo Accounts

When `ALLOW_DEMO_SEED=1 python scripts/seed_cnc_demo.py` has been run on `cnc-vmc-api`:

- Operator 1: `rajesh@demo-apex.local` / `Operator@123`
- Operator 2: `amit@demo-apex.local` / `Operator@123`
- Manager: `manager@demo-apex.local` / `Manager@123`
- Owner: `owner@demo-apex.local` / `Owner@123`

## Checks

```bash
flutter analyze
flutter test
flutter build web --release
```
