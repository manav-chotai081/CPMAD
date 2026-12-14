# Jalaram Electric

E-commerce, services, and POS/inventory Flutter + Firebase application for **Jalaram Electric** (White primary `#FFFFFF`, Navy Blue secondary `#001F54`).

## Architecture & Folders
- `lib/screens/` — Customer auth/onboarding, shopping, checkout/orders, support, and `admin_portal_page.dart`
- `lib/services/` — `auth_state.dart`, `shop_state.dart`, `payment_service.dart`, `admin_state.dart`
- `lib/widgets/` — `product_card.dart`, `google_auth_button.dart`
- `functions/` — TypeScript Firebase Cloud Functions (server-side checkout totals, coupon validation, atomic inventory transactions, Razorpay HMAC-SHA256 verification & replay-safe webhook, legal order transitions, audit logs)
- `firestore.rules`, `firestore.indexes.json`, `storage.rules`, `firebase.json` — Least-privilege security rules & emulator configuration
- `test/` — Unit, RBAC, boundary, payment, and responsive/accessibility widget tests

## Local Development Setup
1. Install Flutter (`>= 3.44`) and Dart (`>= 3.12`), plus Node.js (`>= 20`) for Cloud Functions.
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run static analysis and tests (set `NO_PROXY` if using a local HTTP proxy):
   ```powershell
   $env:NO_PROXY="127.0.0.1,localhost"
   flutter format --set-exit-if-changed lib test
   flutter analyze
   flutter test --no-pub
   ```
4. Run Node backend/rules tests:
   ```bash
   node --test functions/test/backend_logic.test.js functions/test/firestore.rules.test.js
   ```

## Firebase & Emulator Setup
1. Install Firebase CLI (`firebase-tools`) and FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure --project=jalaram-electric
   ```
   *(Required for native Android/iOS/desktop `firebase_options.dart` and `google-services.json`.)*
2. Deploy Firestore & Storage rules and indexes:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes,storage
   ```
3. Run rules tests against the Firestore Emulator:
   ```bash
   cd functions
   npm install
   npm run test:rules
   ```

## Payment Provider Setup (India / UPI + Razorpay)
- **UPI QR**: Configured in `lib/services/payment_service.dart` (`chotaimanav17@okicici`). Non-COD orders stay `Pending Verification` until verified server-side.
- **Razorpay (Sandbox & Production)**:
  - Never put `RAZORPAY_KEY_SECRET` or `RAZORPAY_WEBHOOK_SECRET` in Flutter code.
  - Set secrets in Firebase Functions environment / Secret Manager:
    ```bash
    firebase functions:secrets:set RAZORPAY_KEY_ID
    firebase functions:secrets:set RAZORPAY_KEY_SECRET
    firebase functions:secrets:set RAZORPAY_WEBHOOK_SECRET
    ```
  - Deploy functions: `firebase deploy --only functions`.

## Android Signing Setup (Release)
`android/app/build.gradle.kts` uses `applicationId = "com.jalaramelectric.app"`, ProGuard/R8 shrinking, and reads release signing credentials from **gitignored** `android/key.properties` or environment variables:
1. Generate a production keystore outside the repo:
   ```bash
   keytool -genkey -v -keystore C:\keys\jalaram-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias jalaram_release
   ```
2. Copy `android/key.properties.example` to `android/key.properties` (gitignored) and fill in your passwords/path, OR set CI environment variables:
   - `JALARAM_KEYSTORE_PATH`
   - `JALARAM_KEYSTORE_PASSWORD`
   - `JALARAM_KEY_ALIAS`
   - `JALARAM_KEY_PASSWORD`
3. Build release APK & App Bundle:
   ```bash
   flutter build apk --release
   flutter build appbundle --release
   ```

## Operations, Policies & Incident Response
- **Admin Onboarding**: Assign `{ "role": "owner" }` or `{ "role": "admin" }` in `roles/{uid}` (or Firebase Auth custom claims) via Admin SDK only; clients cannot self-elevate.
- **Backups & Retention**: Enable daily scheduled Firestore exports in Google Cloud Console; audit logs and invoices are immutable from clients.
- **Incident Response**: Rotate compromised secrets immediately via `firebase functions:secrets:set`, revoke user refresh tokens via Admin SDK, and review `auditLogs` in Firestore.
- **Shop Policies**: GST-inclusive pricing (configurable in `admin_state.dart`), Free delivery on orders ₹999+ or Store Pickup, 7-day return on unused items, manufacturer warranty as per brand terms.
