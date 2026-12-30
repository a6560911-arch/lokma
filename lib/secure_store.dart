import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pointycastle/export.dart' as pc;
import 'package:shared_preferences/shared_preferences.dart';

/// Cryptography used by the app: PBKDF2 for passwords, AES-256-GCM for
/// everything written to the device, HMAC-SHA256 for ticket signatures.
class Crypto {
  static Uint8List randomBytes(int length) {
    final rnd = Random.secure();
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = rnd.nextInt(256);
    }
    return out;
  }

  /// PBKDF2-HMAC-SHA256.
  static Uint8List pbkdf2(
      Uint8List password, Uint8List salt, int iterations, int length) {
    final d = pc.PBKDF2KeyDerivator(pc.HMac(pc.SHA256Digest(), 64));
    d.init(pc.Pbkdf2Parameters(salt, iterations, length));
    return d.process(password);
  }

  static Uint8List hmac(Uint8List key, Uint8List message) {
    final h = pc.HMac(pc.SHA256Digest(), 64)..init(pc.KeyParameter(key));
    return h.process(message);
  }

  static Uint8List _gcm(bool encrypt, Uint8List key, Uint8List nonce,
      Uint8List input, Uint8List aad) {
    final c = pc.GCMBlockCipher(pc.AESEngine())
      ..init(encrypt, pc.AEADParameters(pc.KeyParameter(key), 128, nonce, aad));
    final out = Uint8List(c.getOutputSize(input.length));
    var n = c.processBytes(input, 0, input.length, out, 0);
    n += c.doFinal(out, n);
    return Uint8List.sublistView(out, 0, n);
  }

  /// AES-256-GCM, authenticated. Result is nonce (12) + ciphertext + tag (16).
  static Uint8List seal(Uint8List key, Uint8List plain, String aad) {
    final nonce = randomBytes(12);
    final body =
        _gcm(true, key, nonce, plain, Uint8List.fromList(utf8.encode(aad)));
    final out = Uint8List(12 + body.length);
    out.setRange(0, 12, nonce);
    out.setRange(12, out.length, body);
    return out;
  }

  /// Returns null when the key is wrong or the stored bytes were changed.
  static Uint8List? open(Uint8List key, Uint8List sealed, String aad) {
    if (sealed.length < 29) return null;
    final nonce = Uint8List.sublistView(sealed, 0, 12);
    final body = Uint8List.sublistView(sealed, 12);
    try {
      return _gcm(false, key, nonce, body, Uint8List.fromList(utf8.encode(aad)));
    } catch (_) {
      return null;
    }
  }

  /// Constant-time comparison, so a wrong value cannot be found byte by byte.
  static bool sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static String hex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

/// Encrypted key/value storage on the device.
///
/// A random 256-bit master key is kept in the platform keystore (Android
/// Keystore, browser crypto on the web build). Every record is encrypted with
/// a key derived from it and authenticated, so editing a stored record on the
/// device makes it unreadable instead of silently accepted.
class SecureStore {
  static const String _masterName = 'lokma.master.v1';

  final FlutterSecureStorage _secure = const FlutterSecureStorage();
  SharedPreferences? _prefs;
  Uint8List? _master;

  /// 'keystore' when the key sits in the platform keystore, 'device' when it
  /// had to fall back to the app's private storage.
  String keyLocation = 'none';

  SharedPreferences get prefs => _prefs!;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    try {
      final existing = await _secure.read(key: _masterName);
      if (existing != null && existing.isNotEmpty) {
        _master = base64Decode(existing);
        keyLocation = 'keystore';
        return;
      }
      final fresh = Crypto.randomBytes(32);
      await _secure.write(key: _masterName, value: base64Encode(fresh));
      final check = await _secure.read(key: _masterName);
      if (check == null || check.isEmpty) {
        throw StateError('secure storage unavailable');
      }
      _master = fresh;
      keyLocation = 'keystore';
      return;
    } catch (_) {
      // No keystore on this platform: fall back below.
    }
    final existing = _prefs!.getString(_masterName);
    if (existing != null && existing.isNotEmpty) {
      _master = base64Decode(existing);
      keyLocation = 'device';
      return;
    }
    final fresh = Crypto.randomBytes(32);
    await _prefs!.setString(_masterName, base64Encode(fresh));
    _master = fresh;
    keyLocation = 'device';
  }

  Uint8List get master {
    final k = _master;
    if (k == null) throw StateError('SecureStore.init() was not called');
    return k;
  }

  /// A purpose specific key, so one leaked key cannot read another record.
  Uint8List derivedKey(String label) =>
      Crypto.hmac(master, Uint8List.fromList(utf8.encode('lokma/$label')));

  Future<Map<String, dynamic>?> readMap(String name) async {
    final raw = _prefs!.getString('blob.$name');
    if (raw == null) return null;
    final plain = Crypto.open(derivedKey(name), base64Decode(raw), name);
    if (plain == null) return null;
    try {
      return jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeMap(String name, Map<String, dynamic> value) async {
    final plain = Uint8List.fromList(utf8.encode(jsonEncode(value)));
    final sealed = Crypto.seal(derivedKey(name), plain, name);
    await _prefs!.setString('blob.$name', base64Encode(sealed));
  }

  Future<void> deleteMap(String name) async {
    await _prefs!.remove('blob.$name');
  }

  Future<void> wipe() async {
    for (final k in _prefs!.getKeys().where((k) => k.startsWith('blob.')).toList()) {
      await _prefs!.remove(k);
    }
    try {
      await _secure.delete(key: _masterName);
    } catch (_) {}
    _master = null;
  }
}
