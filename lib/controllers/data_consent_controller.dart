import 'package:get/get.dart';

/// Granular, opt-in consent gates for privacy-sensitive device data.
///
/// All categories are disabled by default. Collection and transmission code
/// must check the relevant flag immediately before accessing or sending data.
/// This controller does not itself request Android permissions or collect data.
class DataConsentController extends GetxController {
  final deviceInfoAllowed = false.obs;
  final batteryStatusAllowed = false.obs;
  final selectedContactsAllowed = false.obs;
  final notificationMetadataAllowed = false.obs;

  bool get canCollectAny =>
      deviceInfoAllowed.value ||
      batteryStatusAllowed.value ||
      selectedContactsAllowed.value ||
      notificationMetadataAllowed.value;

  void setDeviceInfoConsent(bool allowed) =>
      deviceInfoAllowed.value = allowed;

  void setBatteryStatusConsent(bool allowed) =>
      batteryStatusAllowed.value = allowed;

  /// Consent applies only to contacts explicitly chosen through Android's
  /// system contact picker, never to a silent address-book dump.
  void setSelectedContactsConsent(bool allowed) =>
      selectedContactsAllowed.value = allowed;

  /// Consent applies to notification metadata (source app and time) only.
  /// Message bodies, OTPs, and private conversation content are excluded.
  void setNotificationMetadataConsent(bool allowed) =>
      notificationMetadataAllowed.value = allowed;

  void revokeAllConsent() {
    deviceInfoAllowed.value = false;
    batteryStatusAllowed.value = false;
    selectedContactsAllowed.value = false;
    notificationMetadataAllowed.value = false;
  }
}
