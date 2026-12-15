import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/data_consent_controller.dart';

class PrivacyConsentPage extends StatelessWidget {
  const PrivacyConsentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final consent = Get.put(DataConsentController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & permissions'),
        centerTitle: false,
      ),
      body: Obx(() {
        if (!consent.isReady.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Icon(Icons.shield_outlined,
                size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text('Your data. Your choice.',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'Every category starts disabled. Turning on a switch records your '
              'choice on this device only. This screen does not upload anything. '
              'You can revoke your choices at any time.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            _ConsentTile(
              icon: Icons.phone_android,
              title: 'Device information',
              description:
                  'App-scoped installation ID and device model. No IMEI or serial number.',
              value: consent.deviceInfoAllowed.value,
              onChanged: consent.setDeviceInfoConsent,
            ),
            _ConsentTile(
              icon: Icons.battery_charging_full,
              title: 'Battery percentage',
              description: 'Current battery level only.',
              value: consent.batteryStatusAllowed.value,
              onChanged: consent.setBatteryStatusConsent,
            ),
            _ConsentTile(
              icon: Icons.contacts_outlined,
              title: 'Selected contacts',
              description:
                  'Only contacts you individually choose in Android’s contact picker. No address-book scanning.',
              value: consent.selectedContactsAllowed.value,
              onChanged: consent.setSelectedContactsConsent,
            ),
            _ConsentTile(
              icon: Icons.markunread_outlined,
              title: 'Messages shared by you',
              description:
                  'Import only individual messages that you explicitly share to Shopping from your messaging app. No SMS inbox permission or automatic inbox scanning.',
              value: consent.sharedMessagesAllowed.value,
              onChanged: consent.setSharedMessagesConsent,
            ),
            _ConsentTile(
              icon: Icons.notifications_active_outlined,
              title: 'Notification metadata',
              description:
                  'Requires separate Android Notification Access. Limited to app name and notification time; message text, OTPs and private content are excluded.',
              value: consent.notificationMetadataAllowed.value,
              onChanged: consent.setNotificationMetadataConsent,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () async {
                try {
                  if (consent.deviceInfoAllowed.value) {
                    await consent.readApprovedDeviceInfo();
                  }
                  if (consent.batteryStatusAllowed.value) {
                    await consent.readApprovedBatteryPercent();
                  }
                  if (!consent.deviceInfoAllowed.value &&
                      !consent.batteryStatusAllowed.value) {
                    Get.snackbar('No consent enabled',
                        'Enable device information or battery access first.');
                  }
                } catch (error) {
                  Get.snackbar('Unable to read data', error.toString());
                }
              },
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Preview approved device data'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            if (consent.deviceSummary.isNotEmpty ||
                consent.batteryPercent.value != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Local preview',
                          style: theme.textTheme.titleMedium),
                      if (consent.deviceSummary.isNotEmpty)
                        Text('Device: ${consent.deviceSummary['manufacturer']} '
                            '${consent.deviceSummary['model']}'),
                      if (consent.deviceSummary['installationId'] != null)
                        SelectableText(
                            'App installation ID: ${consent.deviceSummary['installationId']}'),
                      if (consent.batteryPercent.value != null)
                        Text('Battery: ${consent.batteryPercent.value}%'),
                      const SizedBox(height: 6),
                      const Text('This preview stays on this device.'),
                    ],
                  ),
                ),
              ),
            ],
            if (consent.selectedContactsAllowed.value) ...[
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: () async {
                  try {
                    await consent.pickContact();
                  } catch (error) {
                    Get.snackbar('Contact picker', error.toString());
                  }
                },
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Choose a contact'),
              ),
              ...consent.selectedContacts.map((contact) => ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(contact['name']?.toString() ?? 'Contact'),
                    subtitle: Text(contact['number']?.toString() ?? ''),
                  )),
            ],
            if (consent.sharedMessagesAllowed.value) ...[
              const SizedBox(height: 8),
              const Text(
                'To add a message: open your messaging app, choose one message, tap Share, and select Shopping. Review it here before saving.',
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    await consent.refreshIncomingSharedMessage();
                    if (consent.incomingSharedMessage.value == null) {
                      Get.snackbar('No shared message', 'Share one message from your messaging app to Shopping first.');
                    }
                  } catch (error) {
                    Get.snackbar('Message import', error.toString());
                  }
                },
                icon: const Icon(Icons.inbox_outlined),
                label: const Text('Check for a shared message'),
              ),
              if (consent.incomingSharedMessage.value != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Review shared message', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        SelectableText(consent.incomingSharedMessage.value!),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: () async {
                            try {
                              await consent.saveIncomingSharedMessage();
                              Get.snackbar('Saved locally', 'The selected message is encrypted on this device.');
                            } catch (error) {
                              Get.snackbar('Message import', error.toString());
                            }
                          },
                          child: const Text('Save this message locally'),
                        ),
                      ],
                    ),
                  ),
                ),
              ...consent.sharedMessages.map((message) => ListTile(
                    leading: const Icon(Icons.message_outlined),
                    title: Text(message['text']?.toString() ?? 'Shared message',
                        maxLines: 3, overflow: TextOverflow.ellipsis),
                    subtitle: Text(message['savedAt']?.toString() ?? ''),
                  )),
              TextButton(
                onPressed: consent.clearSharedMessages,
                child: const Text('Clear saved messages'),
              ),
            ],
            if (consent.notificationMetadataAllowed.value) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    await consent.openNotificationAccessSettings();
                  } catch (error) {
                    Get.snackbar('Notification access', error.toString());
                  }
                },
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Open Android Notification Access'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    await consent.loadNotificationMetadata();
                  } catch (error) {
                    Get.snackbar('Notification metadata', error.toString());
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh app and time list'),
              ),
              ...consent.notificationEvents.map((event) => ListTile(
                    leading: const Icon(Icons.notifications_none),
                    title: Text(event['appName']?.toString() ?? 'App'),
                    subtitle: Text(
                      DateTime.fromMillisecondsSinceEpoch(
                        (event['postedAt'] as num?)?.toInt() ?? 0,
                      ).toLocal().toString(),
                    ),
                  )),
              TextButton(
                onPressed: consent.clearNotificationMetadata,
                child: const Text('Clear notification history'),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'No data is collected or sent by this consent screen. Messages are imported one at a time only when you share them to this app. '
                'Collection features must be implemented separately and must '
                'check the matching consent immediately before use. A server '
                'destination and retention policy must be disclosed before any upload.',
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: consent.revokeAllConsent,
              icon: const Icon(Icons.block),
              label: const Text('Revoke all permissions'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: SwitchListTile(
        secondary: Icon(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(description),
        ),
        value: value,
        onChanged: onChanged,
        isThreeLine: true,
      ),
    );
  }
}
