# Project Tasks

## Privacy and consent foundation
- ✅ Add GetX dependency.
- ✅ Add granular consent categories, disabled by default.
- ✅ Persist consent choices locally in Android SharedPreferences; fail closed if loading fails.
- ✅ Add a privacy screen explaining each category and providing revoke-all.
- ✅ Clear local previews and selected personal data when consent is revoked.
- ✅ Encrypt stored contact numbers and notification metadata with an Android Keystore AES-GCM key.
- ✅ Add unit tests for consent defaults, per-category saving, and revoke-all behavior (not executed in this build-excluded milestone).
- ⏳ Add device-level tests for Android Keystore encryption and native permission flows.

## Approved data categories
- ✅ Device information preview: app-scoped installation ID, manufacturer, and model; no IMEI or serial number. Native read checks persisted consent.
- ✅ Battery percentage preview: native read checks persisted consent.
- ✅ Contacts: Android system contact picker; only individually selected phone contacts are stored. No READ_CONTACTS permission or full address-book scan. Stored values are encrypted at rest and deleted when contact consent is revoked.
- ✅ Messages: user can share individual text messages from another app to Shopping, review, and save them locally. No READ_SMS permission, inbox query, or automatic inbox scan. Shared text is encrypted at rest and removed when consent is revoked.
- ⏸️ Installed apps: full inventory collection is intentionally not implemented. Android package inventory access is highly privacy-sensitive and subject to platform/store restrictions. Do not request QUERY_ALL_PACKAGES or silently enumerate apps. Revisit only for a narrowly scoped user-facing feature using a compliant selection mechanism.
- ✅ Notifications: Android NotificationListenerService requires the user to grant special Notification Access in system settings and a separate in-app opt-in. It records only app label, package name, and posting timestamp; notification title, text, sender, recipient, OTPs, and message content are never read. Stored metadata is encrypted at rest and cleared when consent is revoked.

## Background execution and data handling
- ⏸️ Foreground sync service and upload worker are deferred until a real API destination, authentication contract, payload schema, and retention/deletion policy are supplied. Starting a persistent service without a defined, user-visible task or sending personal data to an unspecified destination would be unsafe and misleading.
- ✅ Add a local consent-filtered payload builder for individually selected contacts and user-shared messages; it performs no network operation.
- ⏳ Define the API destination, authentication, encrypted transport, payload schema, retention, and deletion policy before enabling uploads.
- ⏳ Implement upload only for individually consented categories; fail closed if consent cannot be read.
- ⏳ Add server-side deletion support and cancellation of pending uploads when consent is revoked.
- ⏳ Add automated tests for permission denial, partial consent, revocation, offline behavior, and notification-access denial.
- ⏳ Run `flutter pub get`, `flutter analyze`, and Android build/tests in a Flutter/Android environment (explicitly excluded from this milestone).
