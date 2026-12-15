# Privacy and Data Handling

## Default behavior

All in-app data categories are disabled by default. The app does not upload personal data. There is currently no configured server endpoint or upload implementation.

## Categories

- **Device information:** an app-scoped random installation identifier, manufacturer, and model. No IMEI, serial number, advertising ID, or hardware identifier is collected. The installation identifier is encrypted at rest and deleted when this category is disabled.
- **Battery:** current battery percentage, read only after the matching in-app consent.
- **Contacts:** only phone contacts individually selected by the user through Android's system contact picker. The app does not request READ_CONTACTS and does not scan the address book. Selected names and numbers are encrypted at rest and deleted when contact consent is disabled.
- **Messages:** only individual text messages the user explicitly shares to Shopping from another app, then reviews and saves. The app does not request READ_SMS, query the SMS provider, or scan the inbox. Shared message text is encrypted at rest, limited to 100 locally saved entries, and deleted when this consent is disabled.
- **Notification metadata:** requires both the in-app opt-in and the user enabling Android Notification Access in system settings. The listener reads only the posting app package, app label, and notification timestamp. It does not access notification title, text, sender, recipient, OTPs, or message body. At most 100 recent metadata events are retained locally, encrypted at rest, and cleared when consent is disabled.

## Installed applications

The app does not enumerate the installed-app inventory and does not request QUERY_ALL_PACKAGES. A future app-selection feature must use a narrowly scoped, user-visible, platform-compliant selection mechanism.

## Background processing and uploads

No persistent foreground sync service or upload worker is enabled. A local, consent-filtered payload can be assembled from individually selected contacts and user-shared messages, but assembling it performs no network request. The API destination, authentication, data schema, retention period, and server-side deletion contract have not been provided. The background controller therefore fails closed and refuses to send data.

## Revoking consent

Users can turn off an individual category or use **Revoke all permissions**. Revoking contacts or notification metadata deletes the locally stored records for that category. Revoking device information deletes the app-scoped installation identifier. No server-side deletion is needed because this milestone does not upload data.

## Platform requirements

- Android Notification Access is a special user-controlled setting separate from the in-app consent switch.
- Encrypted storage uses an AES-GCM key held by Android Keystore and requires Android 6.0 (API 23) or later for those encrypted data operations.