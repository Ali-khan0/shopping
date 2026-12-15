import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Stores granular consent locally on Android. Every category is opt-in.
class DataConsentController extends GetxController {
  static const _channel = MethodChannel('com.example.shopping/privacy');

  final deviceInfoAllowed = false.obs;
  final batteryStatusAllowed = false.obs;
  final selectedContactsAllowed = false.obs;
  final notificationMetadataAllowed = false.obs;
  final isReady = false.obs;
  final deviceSummary = <String, dynamic>{}.obs;
  final batteryPercent = RxnInt();

  @override
  void onInit() {
    super.onInit();
    loadConsent();
  }

  Future<void> loadConsent() async {
    try {
      final values = await _channel.invokeMapMethod<String, bool>('loadConsent');
      deviceInfoAllowed.value = values?['deviceInfo'] ?? false;
      batteryStatusAllowed.value = values?['batteryStatus'] ?? false;
      selectedContactsAllowed.value = values?['selectedContacts'] ?? false;
      notificationMetadataAllowed.value =
          values?['notificationMetadata'] ?? false;
    } on PlatformException {
      revokeInMemory();
    } finally {
      isReady.value = true;
    }
  }

  Future<void> _save(String key, bool value) async {
    try {
      await _channel.invokeMethod<void>('saveConsent', {
        'key': key,
        'value': value,
      });
    } on PlatformException {
      _setValue(key, false);
    }
  }

  void _setValue(String key, bool value) {
    switch (key) {
      case 'deviceInfo':
        deviceInfoAllowed.value = value;
        break;
      case 'batteryStatus':
        batteryStatusAllowed.value = value;
        break;
      case 'selectedContacts':
        selectedContactsAllowed.value = value;
        break;
      case 'notificationMetadata':
        notificationMetadataAllowed.value = value;
        break;
    }
  }

  Future<void> setDeviceInfoConsent(bool value) async {
    deviceInfoAllowed.value = value;
    await _save('deviceInfo', value);
  }

  Future<void> setBatteryStatusConsent(bool value) async {
    batteryStatusAllowed.value = value;
    await _save('batteryStatus', value);
  }

  Future<void> setSelectedContactsConsent(bool value) async {
    selectedContactsAllowed.value = value;
    await _save('selectedContacts', value);
  }

  Future<void> setNotificationMetadataConsent(bool value) async {
    notificationMetadataAllowed.value = value;
    await _save('notificationMetadata', value);
  }

  Future<Map<String, dynamic>> readApprovedDeviceInfo() async {
    if (!deviceInfoAllowed.value) {
      throw StateError('Device information consent is disabled.');
    }
    final value = await _channel.invokeMapMethod<String, dynamic>('readDeviceInfo') ??
        <String, dynamic>{};
    deviceSummary.assignAll(value);
    return value;
  }

  Future<int> readApprovedBatteryPercent() async {
    if (!batteryStatusAllowed.value) {
      throw StateError('Battery consent is disabled.');
    }
    final value = await _channel.invokeMethod<int>('readBatteryPercent');
    if (value == null || value < 0 || value > 100) {
      throw StateError('Battery percentage is unavailable.');
    }
    batteryPercent.value = value;
    return value;
  }

  Future<void> revokeAllConsent() async {
    revokeInMemory();
    try {
      await _channel.invokeMethod<void>('clearConsent');
    } on PlatformException {
      // In-memory state remains denied even if persistence is unavailable.
    }
  }

  void revokeInMemory() {
    deviceSummary.clear();
    batteryPercent.value = null;
    deviceInfoAllowed.value = false;
    batteryStatusAllowed.value = false;
    selectedContactsAllowed.value = false;
    notificationMetadataAllowed.value = false;
  }
}
