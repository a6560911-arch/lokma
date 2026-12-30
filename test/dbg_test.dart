import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lokma/state.dart';

void main() {
  test('load works headless', () async {
    SharedPreferences.setMockInitialValues({});
    final a = AppState();
    try {
      await a.load();
      // ignore: avoid_print
      print('loaded=${a.loaded} mode=${a.storageMode} signed=${a.signedIn}');
    } catch (e, st) {
      // ignore: avoid_print
      print('LOAD ERROR: $e\n$st');
    }
    expect(a.loaded, isTrue);
  });
}
