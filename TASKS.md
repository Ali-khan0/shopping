# Project Tasks

## Privacy and consent foundation
- ✅ Add GetX dependency to `pubspec.yaml`.
- ✅ Create `BackgroundController` placeholder.
- ✅ Add `DataConsentController` with granular consent disabled by default and a revoke-all method.
- ⏳ Build a clear in-app disclosure and consent screen explaining each data category, purpose, destination, retention, and revocation.
- ⏳ Persist consent choices securely and re-check consent immediately before every collection and upload.
- ⏳ Add a visible foreground-service notification with a stop action and a reliable in-app stop control.

## Data categories and platform integration
- ⏳ Device information: use an app-scoped installation identifier and device model/name where supported; do not collect IMEI, serial number, or other hardware identifiers.
- ⏳ Battery percentage: request only the platform access needed and collect only after explicit opt-in.
- ⏳ Installed apps: do not silently enumerate or upload the full installed-app inventory; if a legitimate feature needs app selection, show a user-visible picker and limit access to selected apps.
- ⏳ Contacts: use Android's system contact picker so the user chooses individual contacts; do not dump the address book.
- ⏳ Notifications: require the user to enable Android Notification Access in system settings, explain the special access clearly, and limit any implementation to explicitly selected apps and non-content metadata. Do not collect message bodies, OTPs, or private conversation contents (including WhatsApp messages).

## Background execution, transmission, and verification
- ⏳ Implement Android foreground data-sync service, notification channel, runtime notification permission handling, and Android-version-specific restrictions.
- ⏳ Define the API destination, payload schema, transport security, authentication, retention, and deletion behavior.
- ⏳ Implement upload only for individually consented categories; no consent means no collection and no transmission.
- ⏳ Add revocation handling that stops collection, cancels pending uploads, and supports deletion of previously uploaded data.
- ⏳ Test permission denial, partial consent, revocation, offline behavior, service stop, and supported Android versions.
