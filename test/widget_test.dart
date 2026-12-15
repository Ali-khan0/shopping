import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.example.shopping/privacy');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'loadConsent':
          return <String, bool>{
            'deviceInfo': false,
            'batteryStatus': false,
            'selectedContacts': false,
            'sharedMessages': false,
            'notificationMetadata': false,
          };
        case 'getIncomingSharedMessage':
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

  testWidgets('shows privacy controls with all permissions disabled',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShoppingApp());
    await tester.pumpAndSettle();

    expect(find.text('Privacy & permissions'), findsOneWidget);
    expect(find.text('Your data. Your choice.'), findsOneWidget);
    expect(find.text('Device information'), findsOneWidget);
    expect(find.text('Battery percentage'), findsOneWidget);
    expect(find.text('Selected contacts'), findsOneWidget);
    expect(find.text('Messages shared by you'), findsOneWidget);
    expect(find.text('Notification metadata'), findsOneWidget);
  });
}
