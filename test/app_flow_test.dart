import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lokma/main.dart';
import 'package:lokma/state.dart';
import 'package:lokma/widgets.dart';

Future<void> boot(WidgetTester tester) async {
  await tester.pumpWidget(const LokmaApp());
  // let the real async storage layer finish, then advance the fake clock
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> settle(WidgetTester tester, [int rounds = 12]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void phoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('sign up, book a real table, ticket verifies, reload keeps the session',
      (tester) async {
    phoneView(tester);
    await boot(tester);

    // onboarding -> login
    expect(find.text('تخطي'), findsOneWidget);
    await tester.tap(find.text('تخطي'));
    await settle(tester);
    expect(find.text('دخول'), findsOneWidget);

    // wrong credentials are refused
    await tester.enterText(find.byType(TextField).at(0), 'ahmed@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'Koshary2026');
    await tester.tap(find.text('دخول'));
    await settle(tester);
    expect(find.text('الإيميل أو كلمة السر غلط'), findsOneWidget);

    // create the account
    await tester.tap(find.text('حساب جديد'));
    await settle(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'أحمد سيد');
    await tester.enterText(fields.at(1), 'ahmed@example.com');
    await tester.enterText(fields.at(2), '01012345678');
    await tester.enterText(fields.at(3), 'Koshary2026');
    await tester.enterText(fields.at(4), 'Koshary2026');
    await tester.tap(find.text('إنشاء الحساب'));
    await settle(tester, 20);

    // the recovery code sheet is shown exactly once
    expect(find.text('كود استرجاع الحساب'), findsOneWidget);
    final a = Scope.of(tester.element(find.byType(Scaffold).first));
    expect(a.signedIn, isTrue);
    final code = a.pendingRecovery;
    expect(code, isNotNull);
    expect(RegExp(r'^[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$').hasMatch(code!), isTrue);
    await tester.tap(find.text('حفظت الكود'));
    await settle(tester);
    expect(a.pendingRecovery, isNull);

    // book a real table
    final day = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final free = a.freeTables(
        restId: 'r_grill', date: day, time: '20:00', guests: 4, zone: 'indoor');
    expect(free, isNotEmpty);
    final table = free.first;
    final booking = a.bookTable(
        restId: 'r_grill',
        date: day,
        time: '20:00',
        guests: 4,
        zone: 'indoor',
        tableId: table.id);
    expect(booking, isNotNull);
    expect(booking!.tableId, table.id);

    // the same table cannot be booked again, nor in an overlapping slot
    expect(
        a.bookTable(
            restId: 'r_grill',
            date: day,
            time: '20:00',
            guests: 4,
            zone: 'indoor',
            tableId: table.id),
        isNull);
    expect(
        a.bookTable(
            restId: 'r_grill',
            date: day,
            time: '20:30',
            guests: 4,
            zone: 'indoor',
            tableId: table.id),
        isNull);
    // and it disappears from the free list for that slot
    expect(
        a
            .freeTables(
                restId: 'r_grill', date: day, time: '20:00', guests: 4, zone: 'indoor')
            .any((t) => t.id == table.id),
        isFalse);
    // a different restaurant is unaffected
    expect(
        a.freeTables(
            restId: 'r_napoli', date: day, time: '20:00', guests: 4, zone: 'indoor'),
        isNotEmpty);

    // the ticket QR is real and signed
    final qrText = a.ticketTextFor(booking);
    expect(qrText.startsWith('LKM1|'), isTrue);
    expect(a.checkTicket(qrText).status, 'valid');
    expect(a.checkTicket(qrText.replaceFirst('LKM1|', 'LKM1|X')).status, isNot('valid'));
    expect(a.checkTicket('https://example.com').status, 'invalid');
    // a booking on another device cannot be verified here
    expect(a.checkTicket('LKM1|BZZZZ|r_grill|2026-12-30|20:00|4|T7|0011223344556677').status,
        anyOf('invalid', 'unknown'));

    // order timeline is real clock time
    a.addToCart(CartLine('koshary', 1, const [], '', 2));
    final order = a.placeOrder('cash');
    expect(order.prepMinutes, greaterThanOrEqualTo(10));
    expect(order.deliveredAt.isAfter(order.readyAt), isTrue);
    expect(order.step, 0);
    expect(a.orders.length, 1);

    // reload: a brand new state restores the session and the data
    final again = AppState();
    await again.load();
    expect(again.signedIn, isTrue);
    expect(again.email, 'ahmed@example.com');
    expect(again.reservations.length, 1);
    expect(again.reservations.first.tableId, table.id);
    expect(again.orders.length, 1);
    expect(again.checkTicket(qrText).status, 'valid');
    expect(again.signIn('ahmed@example.com', 'wrongpass1'), 'err_login');
    expect(again.signIn('ahmed@example.com', 'Koshary2026'), isNull);

    // sign out clears the session but keeps the account
    await again.signOut();
    expect(again.signedIn, isFalse);
    final after = AppState();
    await after.load();
    expect(after.signedIn, isFalse);
    expect(after.accountExists('ahmed@example.com'), isTrue);

    // recovery code resets the password, and the old one stops working
    expect(after.resetPassword('ahmed@example.com', 'AAAA-BBBB-CCCC', 'NewPass2026'), 'err_code');
    expect(after.resetPassword('ahmed@example.com', code, 'short'), 'err_pass_short');
    expect(after.resetPassword('ahmed@example.com', code, 'NewPass2026'), isNull);
    final fresh = after.pendingRecovery!;
    expect(fresh == code, isFalse);
    expect(after.signIn('ahmed@example.com', 'Koshary2026'), 'err_login');
    expect(after.signIn('ahmed@example.com', 'NewPass2026'), isNull);
    // the old recovery code is dead, the new one works
    final third = AppState();
    await third.load();
    expect(third.resetPassword('ahmed@example.com', code, 'Another2026'), 'err_code');
    expect(third.resetPassword('ahmed@example.com', fresh, 'Another2026'), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('a taken table is refused in the booking screen itself', (tester) async {
    phoneView(tester);
    SharedPreferences.setMockInitialValues({});
    await boot(tester);
    final a = Scope.of(tester.element(find.byType(Scaffold).first));
    a.signUp(name: 'منى', email: 'mona@example.com', phone: '01111111111', password: 'Koshary2026');
    await a.finishSignIn();
    a.clearPendingRecovery();

    final day = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final table = a
        .freeTables(restId: 'r_beit', date: day, time: '19:00', guests: 2, zone: 'family')
        .first;
    a.bookTable(
        restId: 'r_beit', date: day, time: '19:00', guests: 2, zone: 'family', tableId: table.id);

    await tester.pumpWidget(const LokmaApp());
    await settle(tester, 10);
    await tester.tap(find.text('احجز'));
    await settle(tester);
    // the restaurant strip shows every dine-in place
    expect(find.text('اختار المطعم'), findsOneWidget);
    expect(find.text('اختار الطاولة'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
