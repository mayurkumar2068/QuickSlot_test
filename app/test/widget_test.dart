import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app/src/app.dart';
import 'package:app/src/data/models.dart';
import 'package:app/src/data/quickslot_api.dart';
import 'package:app/src/state/providers.dart';

class _FakeApi extends QuickSlotApi {
  @override
  Future<AppUser> getMe() async {
    return const AppUser(
      id: 1,
      name: 'Demo User',
      username: 'demo',
      email: 'demo@example.com',
    );
  }
}

void main() {
  testWidgets('splash to welcome auth flow renders', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quickSlotApiProvider.overrideWithValue(_FakeApi()),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const QuickSlotApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back 👋'), findsOneWidget);
    expect(find.text('Login'), findsAtLeastNWidgets(1));
    expect(find.text('Register'), findsAtLeastNWidgets(1));
    expect(find.text('Continue as Guest'), findsOneWidget);
  });
}
