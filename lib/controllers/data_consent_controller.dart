import 'dart:convert';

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
  final selectedContacts = <Map<String, dynamic>>[].obs;
  final notificationEvents = <Map<String, dynamic>>[].obs;
  final notificationAccessEnabled = false.obs;

  bool get canCollectAny =>
      deviceInfoAllowed.value ||
      batteryStatusAllowed.value ||
      selectedContactsAllowed.value ||
      notificationMetadataAllowed.value;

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
      if (selectedContactsAllowed.value) await loadSelectedContacts();
      if (notificationMetadataAllowed.value) await checkNotificationAccess();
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
    if (!value) deviceSummary.clear();
  }

  Future<void> setBatteryStatusConsent(bool value) async {
    batteryStatusAllowed.value = value;
    await _save('batteryStatus', value);
    if (!value) batteryPercent.value = null;
  }

  Future<void> setSelectedContactsConsent(bool value) async {
    selectedContactsAllowed.value = value;
    await _save('selectedContacts', value);
    if (!value) {
      selectedContacts.clear();
      await _channel.invokeMethod<void>('clearSelectedContacts');
    }
  }

  Future<void> setNotificationMetadataConsent(bool value) async {
    notificationMetadataAllowed.value = value;
    await _save('notificationMetadata', value);
    if (!value) {
      notificationEvents.clear();
      await clearNotificationMetadata();
    }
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

  Future<Map<String, dynamic>?> pickContact() async {
    if (!selectedContactsAllowed.value) {
      throw StateError('Contact consent is disabled.');
    }
    final contact = await _channel.invokeMapMethod<String, dynamic>('pickPhoneContact');
    if (contact != null) await loadSelectedContacts();
    return contact;
  }

  Future<void> loadSelectedContacts() async {
    if (!selectedContactsAllowed.value) {
      selectedContacts.clear();
      return;
    }
    final raw = await _channel.invokeMethod<String>('readSelectedContacts');
    final decoded = jsonDecode(raw ?? '[]') as List<dynamic>;
    selectedContacts.assignAll(
      decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)),
    );
  }

  Future<void> checkNotificationAccess() async {
    notificationAccessEnabled.value =
        await _channel.invokeMethod<bool>('hasNotificationAccess') ?? false;
  }

  Future<void> openNotificationAccessSettings() async {
    await _channel.invokeMethod<void>('openNotificationAccessSettings');
  }

  Future<void> loadNotificationMetadata() async {
    if (!notificationMetadataAllowed.value) {
      notificationEvents.clear();
      return;
    }
    await checkNotificationAccess();
    if (!notificationAccessEnabled.value) {
      throw StateError('Enable Android Notification Access first.');
    }
    final raw = await _channel.invokeMethod<String>('readNotificationMetadata');
    final decoded = jsonDecode(raw ?? '[]') as List<dynamic>;
    notificationEvents.assignAll(
      decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)),
    );
  }

  Future<void> clearNotificationMetadata() async {
    await _channel.invokeMethod<void>('clearNotificationMetadata');
    notificationEvents.clear();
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
    selectedContacts.clear();
    notificationEvents.clear();
    notificationAccessEnabled.value = false;
    batteryPercent.value = null;
    deviceInfoAllowed.value = false;
    batteryStatusAllowed.value = false;
    selectedContactsAllowed.value = false;
    notificationMetadataAllowed.value = false;
  }
}
