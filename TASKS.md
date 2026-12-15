# Project Tasks

## Privacy and consent foundation
- ✅ Add GetX dependency.
- ✅ Add granular consent categories, disabled by default.
- ✅ Persist consent choices in Android SharedPreferences.
- ✅ Add a privacy screen explaining each category and providing revoke-all.
- ✅ Clear displayed local previews when all consent is revoked.
- ⏳ Add automated tests for consent loading, saving, and revocation.

## Approved data categories
- ✅ Device information preview: app-scoped installation ID, manufacturer, and model; no IMEI or serial number. Native read checks persisted consent.
- ✅ Battery percentage preview: native read checks persisted consent.
- ⏳ Contacts: implement Android system contact picker for individually selected contacts only; never read the full address book.
- ⏳ Installed apps: do not enumerate or upload the installed-app inventory. If needed for a valid user-facing feature, allow user-selected apps through a system-mediated selection flow.
- ⏳ Notifications: any future integration must require the user to enable Android Notification Access in system settings and must exclude notification text, OTPs, message bodies, recipients, and private conversation content. Only minimal app/source metadata may be considered.

## Background execution and data handling
- ⏳ Implement an explicit, user-started Android foreground service with a persistent notification and stop action.
- ⏳ Implement Android runtime permission and special-access flows with clear explanations.
- ⏳ Define an API destination, authentication, encrypted transport, payload schema, retention, and deletion policy before enabling uploads.
- ⏳ Gate each collection and upload operation on matching persisted consent; fail closed if consent cannot be read.
- ⏳ Add revocation handling that stops work, cancels pending uploads, and supports deletion of previously uploaded data.
- ⏳ Test permission denial, partial consent, revocation, offline behavior, service stop, and supported Android versions.
- ⏳ Run `flutter pub get`, `flutter analyze`, and Android build/tests in a Flutter/Android environment.
