import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medistock/main.dart';

void main() {
  testWidgets('MediStock app launches', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MediStockApp()),
    );
    await tester.pumpAndSettle();

    // Verify the login screen is shown
    expect(find.text('MediStock'), findsOneWidget);
  });
}
