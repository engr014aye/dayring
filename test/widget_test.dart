import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dayrings/app.dart';

void main() {
  testWidgets('Dayrings onboarding render test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    // Verify onboarding screen is shown (has welcome title)
    expect(find.text('Welcome to Dayrings'), findsOneWidget);
  });
}
