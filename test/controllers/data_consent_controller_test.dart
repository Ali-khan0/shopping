import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/controllers/data_consent_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.example.shopping/privacy');
  final saved = <String, bool>{};
  var clearCalled = false;

  setUp(() {
    saved.clear();
    clearCalled = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'loadConsent':
          return <String, bool>{
            'deviceInfo': saved['deviceInfo'] ?? false,
            'batteryStatus': saved['batteryStatus'] ?? false,
            'selectedContacts': saved['selectedContacts'] ?? false,
            'notificationMetadata': saved['notificationMetadata'] ?? false,
          };
        case 'saveConsent':
          saved[call.arguments['key'] as String] =
              call.arguments['value'] as bool;
          return null;
        case 'clearConsent':
          saved.clear();
          clearCalled = true;
          return null;
        case 'clearSelectedContacts':
        case 'clearNotificationMetadata':
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('all consent categories default to denied', () async {
    final controller = DataConsentController();
    await controller.loadConsent();

    expect(controller.deviceInfoAllowed.value, isFalse);
    expect(controller.batteryStatusAllowed.value, isFalse);
    expect(controller.selectedContactsAllowed.value, isFalse);
    expect(controller.notificationMetadataAllowed.value, isFalse);
    expect(controller.canCollectAny, isFalse);
  });

  test('consent is saved per category', () async {
    final controller = DataConsentController();
    await controller.loadConsent();

    await controller.setBatteryStatusConsent(true);

    expect(controller.batteryStatusAllowed.value, isTrue);
    expect(saved['batteryStatus'], isTrue);
    expect(controller.canCollectAny, isTrue);
  });

  test('revoking all consent clears every category', () async {
    final controller = DataConsentController();
    await controller.loadConsent();
    await controller.setDeviceInfoConsent(true);
    await controller.setBatteryStatusConsent(true);

    await controller.revokeAllConsent();

    expect(controller.canCollectAny, isFalse);
    expect(controller.deviceInfoAllowed.value, isFalse);
    expect(controller.batteryStatusAllowed.value, isFalse);
    expect(controller.selectedContactsAllowed.value, isFalse);
    expect(controller.notificationMetadataAllowed.value, isFalse);
    expect(clearCalled, isTrue);
  });
}
