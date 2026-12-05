import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartfinance_mobile_app/main.dart';

void main() {
  testWidgets('SmartFinanceApp renders buyer navigation shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SmartFinanceApp()));
    await tester.pumpAndSettle();

    expect(find.text('Vehicle Catalog'), findsNWidgets(2));
    expect(find.text('Catalog'), findsOneWidget);
    expect(find.text('Simulator'), findsOneWidget);
    expect(find.text('Scoring'), findsOneWidget);
    expect(find.text('Credits'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
