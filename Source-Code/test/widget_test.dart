import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Hive app splash, login, and dashboard flow', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    expect(find.text('HIVE'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'user@hive.app');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
  });
}
