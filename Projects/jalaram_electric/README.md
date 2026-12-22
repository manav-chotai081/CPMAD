# Jalaram Electric

Full-stack **Flutter + Firebase** e-commerce and admin management application for **Jalaram Electric** — an electrical products store in Rajkot, Gujarat (White `#FFFFFF`, Navy Blue `#0B1F45` / `#001F54`, Electric Blue `#1677E8`, Yellow `#FFC107`).

## Store Details
- **Store**: Jalaram Electric (`StoreConfig` in `lib/config/store_config.dart`)
- **Contact**: Manav Chotai | `+91 96016 13909` | `jalaramelectric1117@gmail.com`
- **Address**: Sanganva Chowk, Diwanpara, Rajkot, Gujarat 360001
- **Working Hours**: Mon – Sat: 9:30 AM – 9:30 PM | Sun: 10:00 AM – 1:30 PM

## Architecture & Folders
- `lib/config/` — Centralized store configuration (`store_config.dart`)
- `lib/theme/` — Light & Dark Material 3 themes (`app_theme.dart`)
- `lib/screens/` — Customer storefront, auth (`SignInPage`, `SignUpPage`, `EmailVerificationPage`, `ForgotPasswordPage`, `ResetPasswordPage`), shopping (`HomePage`, `ProductsPage`, `CategoriesPage`, `SearchPage`, `ProductDetailPage`, `ComparePage`, `WishlistPage`, `CartPage`), COD checkout & orders (`CheckoutPage`, `OrderConfirmationPage`, `MyOrdersPage`, `OrderDetailsPage`, `OrderTrackingPage`, `InvoicePage`, `RefundStatusPage`), account & settings (`AccountPage`, `ProfilePage`, `EditProfilePage`, `AddressManagementPage`, `NotificationsPage`, `SettingsPage`), info (`AboutUsPage`, `ContactUsPage`, `FaqPage`, `PoliciesPage`, `HelpSupportPage`), and resilience (`OfflinePage`, `NotFoundPage`)
- `lib/screens/admin/` — Role-protected Admin & POS portal (`AdminShellPage`, `AdminVerificationCard`, `AdminDashboardPage`, `AdminProductsPage`, `AdminInventoryPage`, `AdminCategoriesPage`, `AdminOrdersPage`, `AdminCustomersPage`, `AdminReviewsPage`, `AdminCouponsPage`, `AdminAnalyticsPage`, `AdminPaymentsPage`, `AdminSettingsPage`, `AdminProfilePage`)
- `lib/services/` — `auth_state.dart`, `shop_state.dart`, `admin_state.dart`, `payment_service.dart`, `app_settings.dart`, `cloudinary_service.dart`, `connectivity_service.dart`, `invoice_download_service.dart`
- `lib/widgets/` — `product_card.dart`, `product_reviews_section.dart`, `app_footer.dart`, `google_auth_button.dart`
- `functions/` — TypeScript Firebase Cloud Functions (`createCheckoutOrder`, `recordCodCollection`, `requestRefund`, `transitionOrderStatus`, `adminAdjustStock`, `adminLogEvent`)
- `firestore.rules`, `firestore.indexes.json`, `storage.rules`, `firebase.json` — Least-privilege security rules & composite indexes
- `test/` — Unit, RBAC, boundary, payment, localization, and responsive widget tests (`flutter test`)

## Key Features
- **Cash on Delivery (COD) Only**: End-to-end COD checkout with server-aligned totals, 18% inclusive GST calculation, coupon validation, stock decrement, and formatted A4 PDF Tax Invoice download.
- **Firebase Spark-Plan Compatible**: Works directly with Cloud Firestore transactions and strict `firestore.rules` on the free Spark plan, while keeping Cloud Functions support ready if upgraded to Blaze.
- **Live Sync & Notifications**: Real-time Admin order updates, customer order-status notifications, and new-arrival notifications (sent to existing signed-up users) with Home screen pop-ups.
- **Admin Security**: Requires `roles/{uid}` (`owner` / `admin` / `staff`) in Firestore plus 2nd-step 15-digit verification on sign-in and `/admin` access.
- **Cloudinary Product Image Upload**: Direct unsigned upload from gallery/files to Cloudinary (`dbyrxmnjo` / `jalaram_products`) in Add & Edit Product dialogs, plus inline **Add Category** synced across Admin and User panels.
- **Dark Mode & 3 Languages**: Full Light/Dark theme support and live switching between **English**, **ગુજરાતી (Gujarati)**, and **हिन्दी (Hindi)**.
- **Offline & 404 Handling**: Automatic `OfflinePage` with connection retry and `NotFoundPage` (`onUnknownRoute`) for unknown paths.

## Local Development Setup
1. Install Flutter (`>= 3.12` Dart SDK) and Node.js (`>= 20`) for Cloud Functions tests.
2. Fetch dependencies:
   ```powershell
   flutter pub get
   ```
3. Run static analysis and tests:
   ```powershell
   $env:NO_PROXY="127.0.0.1,localhost"
   $env:no_proxy="127.0.0.1,localhost"
   flutter analyze
   flutter test --no-pub
   ```
4. Run on Web or Android:
   ```powershell
   flutter run -d chrome
   flutter run
   ```
5. Run Cloud Functions & rules tests:
   ```powershell
   cd functions
   npm install
   npm run build
   npm test
   node --test test/firestore.rules.test.js
   ```

## Firebase & Android Setup
- **Configured Platforms**: Web, Android (`com.jalaramelectric.app`), iOS, macOS, and Windows in `lib/firebase_options.dart` and `android/app/google-services.json`.
- **Deploy Firestore Rules & Indexes (Free on Spark plan)**:
  ```powershell
  firebase deploy --only firestore --project jalaram-electric
  ```
- **Admin Onboarding**: Create a document in Firestore `roles/{uid}` with `{ "role": "owner" }` (or `"admin"`). Clients cannot write to `roles`.
- **Build Android APK / App Bundle**:
  ```powershell
  flutter build apk --release
  flutter build appbundle --release
  ```
  *(Uses `android/key.properties` if present, or falls back to debug signing for local test APKs.)*
