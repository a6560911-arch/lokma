import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'secure_store.dart';

/// PBKDF2 work factor for password and recovery-code hashes.
///
/// The browser runs the same Dart crypto about five times slower than the
/// phone, so the web build uses a lower (but still deliberate) work factor to
/// keep sign-in under a second or two. Each account stores the count it was
/// hashed with, so verification always uses the right one.
const int kHashIterations = 120000;
const int kWebHashIterations = 25000;
const int kHashBytes = 32;

int defaultHashIterations() => kIsWeb ? kWebHashIterations : kHashIterations;

/// No 0/O/1/I: the code gets read off a screen and typed by a human.
const String kCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

class Account {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String salt;
  final String hash;
  final int iterations;
  final String codeSalt;
  final String codeHash;
  final String createdAt;

  const Account({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.salt,
    required this.hash,
    required this.iterations,
    required this.codeSalt,
    required this.codeHash,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'salt': salt,
        'hash': hash,
        'it': iterations,
        'cs': codeSalt,
        'ch': codeHash,
        'at': createdAt,
      };

  factory Account.fromJson(Map<String, dynamic> j) => Account(
        id: j['id'] as String,
        name: j['name'] as String,
        email: j['email'] as String,
        phone: (j['phone'] ?? '') as String,
        salt: j['salt'] as String,
        hash: j['hash'] as String,
        iterations: (j['it'] ?? kHashIterations) as int,
        codeSalt: j['cs'] as String,
        codeHash: j['ch'] as String,
        createdAt: (j['at'] ?? '') as String,
      );

  Account copyWith({
    String? name,
    String? phone,
    String? salt,
    String? hash,
    String? codeSalt,
    String? codeHash,
  }) =>
      Account(
        id: id,
        name: name ?? this.name,
        email: email,
        phone: phone ?? this.phone,
        salt: salt ?? this.salt,
        hash: hash ?? this.hash,
        iterations: iterations,
        codeSalt: codeSalt ?? this.codeSalt,
        codeHash: codeHash ?? this.codeHash,
        createdAt: createdAt,
      );
}

String normalizeEmail(String v) => v.trim().toLowerCase();

String normalizeCode(String v) => v.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

String newIdentifier([String prefix = 'u']) {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final rnd = Random.secure();
  return prefix + List.generate(10, (_) => chars[rnd.nextInt(chars.length)]).join();
}

/// 12 random characters in three groups, about 60 bits of entropy.
String newRecoveryCode() {
  final rnd = Random.secure();
  final raw = List.generate(12, (_) => kCodeAlphabet[rnd.nextInt(kCodeAlphabet.length)]).join();
  return '${raw.substring(0, 4)}-${raw.substring(4, 8)}-${raw.substring(8, 12)}';
}

String hashSecret(String secret, String saltB64, int iterations) {
  final out = Crypto.pbkdf2(
    Uint8List.fromList(utf8.encode(secret)),
    base64Decode(saltB64),
    iterations,
    kHashBytes,
  );
  return base64Encode(out);
}

bool checkSecret(String secret, String saltB64, int iterations, String expectedB64) {
  final actual = hashSecret(secret, saltB64, iterations);
  return Crypto.sameBytes(base64Decode(actual), base64Decode(expectedB64));
}

bool verifyPassword(Account a, String password) =>
    checkSecret(password, a.salt, a.iterations, a.hash);

bool verifyRecoveryCode(Account a, String code) =>
    checkSecret(normalizeCode(code), a.codeSalt, a.iterations, a.codeHash);

/// Returns an error key, or null when the address looks usable.
String? emailProblem(String v) {
  final e = normalizeEmail(v);
  if (e.isEmpty) return 'err_email';
  if (e.length > 120) return 'err_email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[A-Za-z]{2,}$').hasMatch(e)) return 'err_email';
  return null;
}

/// Returns an error key, or null when the password is acceptable.
String? passwordProblem(String v) {
  if (v.length < 8) return 'err_pass_short';
  if (v.length > 128) return 'err_pass_short';
  final hasLetter = RegExp(r'[A-Za-z]').hasMatch(v);
  final hasDigit = RegExp(r'[0-9]').hasMatch(v);
  if (!hasLetter || !hasDigit) return 'err_pass_weak';
  return null;
}

String? nameProblem(String v) {
  if (v.trim().length < 2) return 'err_name';
  return null;
}

String? phoneProblem(String v) {
  final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
  if (v.trim().isEmpty) return 'err_phone';
  if (digits.length < 8 || digits.length > 15) return 'err_phone';
  return null;
}
