# Jalaram Electric - Security Review Summary

Audit date: 2026-12-12

## Executive summary

No confirmed exploitable vulnerabilities were identified in the locally accessible source and configuration.

The review identified one release-signing configuration concern, a client-side-only payment/order flow that is not production payment verification, one potentially distinguishable authentication error, and unavailable server-side Firestore authorization evidence.

## Findings

| # | Severity | File | Lines | Vulnerability | Confidence |
|---|----------|-------|-------|---------------|------------|
| 1 | ⚪ LOW | android/app/build.gradle.kts | 28-32 | Debug signing configuration is used for release builds. | 7/10 |
| 2 | ⚪ LOW | lib/services/shop_state.dart | 475-505 | Orders are stored in memory and non-COD payments are marked paid without a payment-provider confirmation or fulfillment backend. | 8/10 |
| 3 | ⚪ LOW | lib/services/auth_state.dart; lib/screens/sign_in_page.dart | 127-134; 31-34 | Sign-in can return and display different Firebase errors for unknown users and invalid credentials, which may enable account enumeration when Firebase email-enumeration protection is disabled. | 5/10 |
| 4 | ⚪ LOW | lib/services/shop_state.dart | 213-230 | Firestore authorization cannot be confirmed because no rules or Firebase deployment configuration are present in the repository. | 6/10 |

## Confirmed observations

### JE-SEC-01 - Release signing

The Android release build uses the debug signing configuration. This is not evidence that a private key is exposed, but it is unsuitable for a production release.

Required action:

- Configure a dedicated production keystore outside source control.
- Use Gradle properties or secure CI environment variables for signing credentials.
- Confirm that the release APK and App Bundle are signed with the production key.

### JE-PAY-01 - Client-side payment state

The client creates an in-memory order and marks non-COD payment methods as paid without receiving a verified server-side payment response.

Required action:

- Create payment orders only through an authenticated backend.
- Verify provider signatures and transaction status server-side.
- Persist orders and payments with server-side authorization and idempotency.
- Add explicit pending, succeeded, failed, cancelled, and refunded states.

## Unverified items

- Firebase email-enumeration protection could not be verified without Firebase Console access.
- Firestore rules, API-key restrictions, App Check, authentication policies, and production signing credentials could not be inspected locally.
- Payment sandbox and live-provider behavior could not be verified without credentials and authorization.

## Redaction and scope

The Firebase API key in `lib/firebase_options.dart` is client configuration and was not treated as a private credential. No private key or service-account credential was found in the repository.

