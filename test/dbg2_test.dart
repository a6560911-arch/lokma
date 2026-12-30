import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lokma/main.dart';

void main() {
  testWidgets('what is on screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const LokmaApp());
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 600));
    }
    final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).toList();
    // ignore: avoid_print
    print('TEXTS: $texts');
    // ignore: avoid_print
    print('ROUTES: ${find.byType(Scaffold).evaluate().length} scaffolds');
  });
}
