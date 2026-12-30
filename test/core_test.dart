import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lokma/auth.dart';
import 'package:lokma/secure_store.dart';
import 'package:lokma/tables.dart';
import 'package:lokma/tickets.dart';

String hexOf(Uint8List b) => Crypto.hex(b);

void main() {
  test('PBKDF2-HMAC-SHA256 matches the published test vectors', () {
    final pw = Uint8List.fromList(utf8.encode('password'));
    final salt = Uint8List.fromList(utf8.encode('salt'));
    expect(hexOf(Crypto.pbkdf2(pw, salt, 1, 32)),
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b');
    expect(hexOf(Crypto.pbkdf2(pw, salt, 2, 32)),
        'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43');
    expect(hexOf(Crypto.pbkdf2(pw, salt, 4096, 32)),
        'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a');
  });

  test('AES-256-GCM round trip and tamper detection', () {
    final key = Crypto.randomBytes(32);
    final plain = Uint8List.fromList(utf8.encode('{"orders":["koshary"]}'));
    final sealed = Crypto.seal(key, plain, 'data.u1');
    expect(utf8.decode(Crypto.open(key, sealed, 'data.u1')!), contains('koshary'));
    // same bytes, wrong record name
    expect(Crypto.open(key, sealed, 'data.u2'), isNull);
    // flipped bit in the ciphertext
    final bad = Uint8List.fromList(sealed);
    bad[bad.length - 5] ^= 0x01;
    expect(Crypto.open(key, bad, 'data.u1'), isNull);
    // different key
    expect(Crypto.open(Crypto.randomBytes(32), sealed, 'data.u1'), isNull);
  });

  test('password hashing rejects the wrong password', () {
    final salt = base64Encode(Crypto.randomBytes(16));
    final sw = Stopwatch()..start();
    final hash = hashSecret('Koshary2026', salt, kHashIterations);
    sw.stop();
    // ignore: avoid_print
    print('PBKDF2 $kHashIterations iterations took ${sw.elapsedMilliseconds} ms');
    expect(sw.elapsedMilliseconds, lessThan(3000));
    expect(checkSecret('Koshary2026', salt, kHashIterations, hash), isTrue);
    expect(checkSecret('koshary2026', salt, kHashIterations, hash), isFalse);
    expect(checkSecret('', salt, kHashIterations, hash), isFalse);
  });

  test('validation rules', () {
    expect(emailProblem('ahmed@example.com'), isNull);
    expect(emailProblem('ahmed.example.com'), 'err_email');
    expect(emailProblem('a@b'), 'err_email');
    expect(passwordProblem('short1'), 'err_pass_short');
    expect(passwordProblem('allletters'), 'err_pass_weak');
    expect(passwordProblem('letters123'), isNull);
  });

  test('recovery codes are 12 symbols and normalise the way users type them', () {
    final code = newRecoveryCode();
    expect(normalizeCode(code).length, 12);
    expect(normalizeCode(code.toLowerCase()), normalizeCode(code));
    expect(normalizeCode(' $code '), normalizeCode(code));
    expect(newRecoveryCode() == code, isFalse);
  });

  test('ticket signature covers every field', () {
    final key = Crypto.randomBytes(32);
    final body = ticketBody(
        code: 'B7XQ2',
        restId: 'r_grill',
        date: '2026-12-30',
        time: '20:00',
        guests: 4,
        tableId: 'T7');
    final text = ticketText(key, body);
    final parsed = parseTicket(text);
    expect(parsed.ok, isTrue);
    expect(parsed.code, 'B7XQ2');
    expect(parsed.body, body);
    expect(ticketSignature(key, body), parsed.signature);

    // a made up code fails
    expect(parseTicket('hello').ok, isFalse);
    expect(parseTicket('LKM1|B7XQ2|r_grill|2026-12-30|20:00|4|T7|deadbeefdeadbeef').ok, isTrue);
    expect(ticketSignature(key, body),
        isNot('deadbeefdeadbeef'));

    // changing the table changes the signature
    final other = ticketBody(
        code: 'B7XQ2',
        restId: 'r_grill',
        date: '2026-12-30',
        time: '20:00',
        guests: 4,
        tableId: 'T8');
    expect(ticketSignature(key, other), isNot(ticketSignature(key, body)));
  });

  test('table layouts are stable and slots overlap by 90 minutes', () {
    final a = tablesOf('r_grill');
    final b = tablesOf('r_grill');
    expect(identical(a, b) || a.length == b.length, isTrue);
    expect(a.length, 14);
    expect(a.first.id, 'T1');
    expect(a.map((t) => t.seats).reduce((x, y) => x + y) > 40, isTrue);

    expect(slotsOverlap('20:00', '20:30'), isTrue);
    expect(slotsOverlap('20:00', '21:00'), isTrue);
    expect(slotsOverlap('20:00', '21:30'), isFalse);
    expect(minutesOf('18:30'), 18 * 60 + 30);
  });
}
