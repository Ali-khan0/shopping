import 'package:get/get.dart';

import 'data_consent_controller.dart';

/// Coordinates future background uploads. Transmission is deliberately
/// disabled until an authenticated API destination and retention policy exist.
class BackgroundController extends GetxController {
  bool get isTransmissionConfigured => false;

  /// Refreshes consent-approved records and returns a local payload for a
  /// future, separately authorized sender. This never performs network I/O.
  Future<Map<String, dynamic>> preparePendingData() async {
    if (!Get.isRegistered<DataConsentController>()) {
      throw StateError('Privacy consent has not been initialized.');
    }
    final consent = Get.find<DataConsentController>();
    if (!consent.isReady.value) {
      await consent.loadConsent();
    }
    if (consent.selectedContactsAllowed.value) {
      await consent.loadSelectedContacts();
    }
    if (consent.sharedMessagesAllowed.value) {
      await consent.loadSharedMessages();
    }
    final payload = consent.buildApprovedPendingPayload();
    if (payload.isEmpty) {
      throw StateError('No contact or message records have been approved.');
    }
    return payload;
  }

  /// Fails closed: no data is collected or transmitted by this placeholder.
  Future<void> sendData() async {
    if (!Get.isRegistered<DataConsentController>()) {
      throw StateError('Privacy consent has not been initialized.');
    }

    final consent = Get.find<DataConsentController>();
    if (!consent.canCollectAny) {
      throw StateError('No data categories have been approved by the user.');
    }

    // Do not invent a server endpoint or transmit personal data to an
    // unspecified destination. Implement only after the API contract is set.
    throw StateError(
      'Data transmission is disabled until the API endpoint, authentication, '
      'payload, retention, and deletion policies are configured.',
    );
  }
}
