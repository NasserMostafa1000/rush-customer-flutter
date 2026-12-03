import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush/app.dart';
import 'package:rush/core/services/push_notification_service.dart';
import 'package:rush/core/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps widget tests off the Firebase platform channels.
class _NoPush extends Fake implements PushNotificationService {
  @override
  Future<void> start() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('RushApp builds architecture skeleton', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          pushNotificationServiceProvider.overrideWithValue(_NoPush()),
        ],
        child: const RushApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 3));

    expect(find.byType(RushApp), findsOneWidget);
  });
}
