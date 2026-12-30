import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth.dart';
import 'data.dart';
import 'secure_store.dart';
import 'tables.dart';
import 'tickets.dart';

class CartLine {
  final String itemId;
  final int size; // 0 small, 1 regular, 2 large
  final List<String> extras;
  final String note;
  int qty;
  CartLine(this.itemId, this.size, this.extras, this.note, this.qty);

  String get key => '$itemId|$size|${(List.of(extras)..sort()).join(',')}|$note';

  int get unit {
    final it = itemOf(itemId);
    double p = it.price.toDouble();
    if (it.sizes) p = p * (size == 0 ? 0.8 : size == 2 ? 1.3 : 1.0);
    int e = 0;
    for (final x in extras) {
      e += (kExtras[x]![2] as int);
    }
    return p.round() + e;
  }

  int get total => unit * qty;

  Map<String, dynamic> toJson() =>
      {'i': itemId, 's': size, 'e': extras, 'n': note, 'q': qty};
  static CartLine fromJson(Map<String, dynamic> j) => CartLine(
      j['i'], j['s'], List<String>.from(j['e']), j['n'] ?? '', j['q']);
}

class Order {
  final String id;
  final DateTime at;
  final List<CartLine> lines;
  final int subtotal, fee, discount, total;
  final String address, payment;

  /// Kitchen time and ride time are fixed when the order is placed, from the
  /// slowest dish and the restaurant's delivery fee, so the timeline is real
  /// clock time and does not change on reload.
  final int prepMinutes, rideMinutes;

  Order(this.id, this.at, this.lines, this.subtotal, this.fee, this.discount,
      this.total, this.address, this.payment,
      {this.prepMinutes = 25, this.rideMinutes = 15});

  DateTime get acceptedAt => at;
  DateTime get preparingAt => at.add(const Duration(minutes: 1));
  DateTime get readyAt => at.add(Duration(minutes: prepMinutes));
  DateTime get pickedAt => readyAt.add(const Duration(minutes: 3));
  DateTime get deliveredAt => pickedAt.add(Duration(minutes: rideMinutes));

  /// 0 received, 1 in the kitchen, 2 on the way, 3 delivered.
  int get step {
    final now = DateTime.now();
    if (!now.isAfter(preparingAt)) return 0;
    if (now.isBefore(pickedAt)) return 1;
    if (now.isBefore(deliveredAt)) return 2;
    return 3;
  }

  bool get delivered => step >= 3;

  double get progress {
    final span = deliveredAt.difference(acceptedAt).inSeconds;
    if (span <= 0) return 1;
    final done = DateTime.now().difference(acceptedAt).inSeconds;
    return (done / span).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'at': at.toIso8601String(),
        'lines': lines.map((e) => e.toJson()).toList(),
        'sub': subtotal,
        'fee': fee,
        'disc': discount,
        'tot': total,
        'addr': address,
        'pay': payment,
        'prep': prepMinutes,
        'ride': rideMinutes,
      };
  static Order fromJson(Map<String, dynamic> j) => Order(
      j['id'],
      DateTime.parse(j['at']),
      (j['lines'] as List).map((e) => CartLine.fromJson(e)).toList(),
      j['sub'],
      j['fee'],
      j['disc'],
      j['tot'],
      j['addr'],
      j['pay'],
      prepMinutes: (j['prep'] ?? 25) as int,
      rideMinutes: (j['ride'] ?? 15) as int);
}

class Reservation {
  final String id, restId, seating, time, tableId;
  final DateTime date;
  final int guests;
  bool cancelled;
  Reservation(this.id, this.restId, this.date, this.time, this.guests,
      this.seating, this.tableId,
      {this.cancelled = false});

  String get dateKey =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  int get tableSeats => tablesOf(restId)
      .firstWhere((t) => t.id == tableId, orElse: () => RTable(tableId, guests, seating))
      .seats;

  Map<String, dynamic> toJson() => {
        'id': id,
        'r': restId,
        'd': date.toIso8601String(),
        't': time,
        'g': guests,
        's': seating,
        'tb': tableId,
        'c': cancelled,
      };
  static Reservation fromJson(Map<String, dynamic> j) => Reservation(
      j['id'], j['r'], DateTime.parse(j['d']), j['t'], j['g'], j['s'],
      (j['tb'] ?? 'T1') as String,
      cancelled: j['c'] ?? false);
}

class AppState extends ChangeNotifier {
  final SecureStore store = SecureStore();
  SharedPreferences? _p;
  bool loaded = false;

  // interface preferences (not personal data)
  bool ar = true;
  bool dark = false;
  bool onboarded = false;

  // accounts and the signed in user
  List<Account> _accounts = [];
  Account? _account;
  String? pendingRecovery;

  bool get signedIn => _account != null;
  Account? get account => _account;
  String get email => _account?.email ?? '';
  String get storageMode => store.keyLocation;

  // the signed in user's data
  String userName = '';
  String phone = '';
  List<String> addresses = [];
  int addrIndex = 0;
  final List<CartLine> cart = [];
  final Set<String> favs = {};
  final List<Order> orders = [];
  final List<Reservation> reservations = [];
  bool promo = false;
  int cartBump = 0;

  String t(String k) => (kStr[k] ?? [k, k])[ar ? 0 : 1];
  String nm(String a, String e) => ar ? a : e;
  String itemName(Item i) => ar ? i.ar : i.en;
  String itemDesc(Item i) => ar ? i.dAr : i.dEn;
  String restName(Restaurant r) => ar ? r.ar : r.en;
  String catName(Cat c) => ar ? c.ar : c.en;
  String price(num v) => ar ? '${_digits(v.round())} ${t('egp')}' : '${v.round()} ${t('egp')}';
  String num_(num v) => ar ? _digits(v is int ? v : v.round()) : '$v';
  String _digits(int v) {
    const d = '٠١٢٣٤٥٦٧٨٩';
    return v.toString().split('').map((c) => d[int.parse(c)]).join();
  }

  String digits(Object v) {
    final s = v.toString();
    if (!ar) return s;
    const d = '٠١٢٣٤٥٦٧٨٩';
    return s.split('').map((c) {
      final i = '0123456789'.indexOf(c);
      return i >= 0 ? d[i] : c;
    }).join();
  }

  /// 12-hour clock with the local time zone, e.g. ٨:٤٥ م.
  String clock(DateTime d) {
    var h = d.hour % 12;
    if (h == 0) h = 12;
    final m = d.minute.toString().padLeft(2, '0');
    final suffix = d.hour < 12 ? (ar ? 'ص' : 'AM') : (ar ? 'م' : 'PM');
    return '${digits(h)}:${digits(m)} $suffix';
  }

  String dayLabel(DateTime d) {
    const arDays = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    const enDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return (ar ? arDays : enDays)[d.weekday - 1];
  }

  // ------------------------------------------------------------ loading
  Future<void> load() async {
    await store.init();
    final p = _p = store.prefs;
    ar = p.getBool('ui.ar') ?? true;
    dark = p.getBool('ui.dark') ?? false;
    onboarded = p.getBool('ui.onb') ?? false;

    final accountsBlob = await store.readMap('accounts');
    final list = accountsBlob?['list'] as List?;
    if (list != null) {
      _accounts = list
          .map((e) => Account.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    final session = await store.readMap('session');
    final id = session?['accountId'] as String?;
    if (id != null) {
      for (final a in _accounts) {
        if (a.id == id) {
          _account = a;
          break;
        }
      }
      if (_account != null) await _loadData();
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _loadData() async {
    final acc = _account;
    if (acc == null) return;
    final d = await store.readMap('data.${acc.id}');
    userName = (d?['name'] ?? acc.name) as String;
    phone = (d?['phone'] ?? acc.phone) as String;
    addresses = List<String>.from(d?['addr'] as List? ?? const []);
    addrIndex = (d?['ai'] ?? 0) as int;
    favs
      ..clear()
      ..addAll(List<String>.from(d?['favs'] as List? ?? const []));
    cart.clear();
    orders.clear();
    reservations.clear();
    promo = (d?['promo'] ?? false) as bool;
    try {
      for (final s in List<String>.from(d?['cart'] as List? ?? const [])) {
        cart.add(CartLine.fromJson(jsonDecode(s)));
      }
      for (final s in List<String>.from(d?['orders'] as List? ?? const [])) {
        orders.add(Order.fromJson(jsonDecode(s)));
      }
      for (final s in List<String>.from(d?['res'] as List? ?? const [])) {
        reservations.add(Reservation.fromJson(jsonDecode(s)));
      }
    } catch (_) {
      cart.clear();
      orders.clear();
      reservations.clear();
    }
  }

  Future<void> _saveUi() async {
    final p = _p;
    if (p == null) return;
    await p.setBool('ui.ar', ar);
    await p.setBool('ui.dark', dark);
    await p.setBool('ui.onb', onboarded);
  }

  Future<void> _saveAccounts() async {
    await store.writeMap('accounts', {
      'list': _accounts.map((a) => a.toJson()).toList(),
    });
  }

  Future<void> _saveSession() async {
    final acc = _account;
    if (acc == null) {
      await store.deleteMap('session');
      return;
    }
    await store.writeMap('session', {
      'accountId': acc.id,
      'token': newIdentifier('s'),
      'at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _saveData() async {
    final acc = _account;
    if (acc == null) return;
    await store.writeMap('data.${acc.id}', {
      'name': userName,
      'phone': phone,
      'addr': addresses,
      'ai': addrIndex,
      'favs': favs.toList(),
      'cart': cart.map((e) => jsonEncode(e.toJson())).toList(),
      'orders': orders.map((e) => jsonEncode(e.toJson())).toList(),
      'res': reservations.map((e) => jsonEncode(e.toJson())).toList(),
      'promo': promo,
    });
  }

  void change() {
    _saveData();
    notifyListeners();
  }

  void setLang(bool arabic) {
    ar = arabic;
    _saveUi();
    notifyListeners();
  }

  void setDark(bool v) {
    dark = v;
    _saveUi();
    notifyListeners();
  }

  void setOnboarded() {
    onboarded = true;
    _saveUi();
  }

  // ---------------------------------------------------------------- auth
  String? signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) {
    final nErr = nameProblem(name);
    if (nErr != null) return nErr;
    final e = normalizeEmail(email);
    final eErr = emailProblem(e);
    if (eErr != null) return eErr;
    if (_accounts.any((a) => a.email == e)) return 'err_email_taken';
    final pErr = passwordProblem(password);
    if (pErr != null) return pErr;
    final phErr = phoneProblem(phone);
    if (phErr != null) return phErr;

    final salt = base64Encode(Crypto.randomBytes(16));
    final codeSalt = base64Encode(Crypto.randomBytes(16));
    final code = newRecoveryCode();
    final acc = Account(
      id: newIdentifier('u'),
      name: name.trim(),
      email: e,
      phone: phone.trim(),
      salt: salt,
      hash: hashSecret(password, salt, defaultHashIterations()),
      iterations: defaultHashIterations(),
      codeSalt: codeSalt,
      codeHash: hashSecret(normalizeCode(code), codeSalt, defaultHashIterations()),
      createdAt: DateTime.now().toIso8601String(),
    );
    _accounts.add(acc);
    _account = acc;
    pendingRecovery = code;
    userName = acc.name;
    phone = acc.phone;
    cart.clear();
    orders.clear();
    reservations.clear();
    favs.clear();
    addresses.clear();
    promo = false;
    onboarded = true;
    _saveAccounts();
    _saveSession();
    _saveData();
    _saveUi();
    notifyListeners();
    return null;
  }

  String? signIn(String email, String password) {
    final e = normalizeEmail(email);
    if (e.isEmpty || password.isEmpty) return 'err_login_empty';
    Account? found;
    for (final a in _accounts) {
      if (a.email == e) {
        found = a;
        break;
      }
    }
    if (found == null) return 'err_login';
    if (!verifyPassword(found, password)) return 'err_login';
    _account = found;
    onboarded = true;
    _saveSession();
    _saveUi();
    return null;
  }

  Future<void> finishSignIn() async {
    await _loadData();
    notifyListeners();
  }

  Future<void> signOut() async {
    _account = null;
    cart.clear();
    orders.clear();
    reservations.clear();
    favs.clear();
    addresses.clear();
    userName = '';
    phone = '';
    promo = false;
    await _saveSession();
    notifyListeners();
  }

  /// Checks the address, the recovery code and the new password. On success
  /// the password is replaced and a fresh recovery code is issued.
  String? resetPassword(String email, String code, String newPassword) {
    final e = normalizeEmail(email);
    Account? found;
    for (final a in _accounts) {
      if (a.email == e) {
        found = a;
        break;
      }
    }
    if (found == null) return 'err_no_account';
    if (!verifyRecoveryCode(found, code)) return 'err_code';
    final pErr = passwordProblem(newPassword);
    if (pErr != null) return pErr;

    final salt = base64Encode(Crypto.randomBytes(16));
    final codeSalt = base64Encode(Crypto.randomBytes(16));
    final fresh = newRecoveryCode();
    final updated = found.copyWith(
      salt: salt,
      hash: hashSecret(newPassword, salt, defaultHashIterations()),
      codeSalt: codeSalt,
      codeHash: hashSecret(normalizeCode(fresh), codeSalt, defaultHashIterations()),
    );
    _accounts = _accounts.map((a) => a.id == updated.id ? updated : a).toList();
    pendingRecovery = fresh;
    _saveAccounts();
    return null;
  }

  String? changePassword(String current, String next) {
    final acc = _account;
    if (acc == null) return 'err_login';
    if (!verifyPassword(acc, current)) return 'err_login';
    final pErr = passwordProblem(next);
    if (pErr != null) return pErr;
    final salt = base64Encode(Crypto.randomBytes(16));
    final updated = acc.copyWith(
      salt: salt,
      hash: hashSecret(next, salt, defaultHashIterations()),
    );
    _accounts = _accounts.map((a) => a.id == updated.id ? updated : a).toList();
    _account = updated;
    _saveAccounts();
    notifyListeners();
    return null;
  }

  void updateProfile({String? name, String? phoneNumber}) {
    if (name != null) userName = name.trim();
    if (phoneNumber != null) phone = phoneNumber.trim();
    final acc = _account;
    if (acc != null) {
      final updated = acc.copyWith(name: userName, phone: phone);
      _accounts = _accounts.map((a) => a.id == updated.id ? updated : a).toList();
      _account = updated;
      _saveAccounts();
    }
    change();
  }

  bool accountExists(String email) {
    final e = normalizeEmail(email);
    return _accounts.any((a) => a.email == e);
  }

  void clearPendingRecovery() {
    pendingRecovery = null;
  }

  // ------------------------------------------------------------- shopping
  void toggleFav(String id) {
    favs.contains(id) ? favs.remove(id) : favs.add(id);
    change();
  }

  void addToCart(CartLine l) {
    final i = cart.indexWhere((e) => e.key == l.key);
    if (i >= 0) {
      cart[i].qty += l.qty;
    } else {
      cart.add(l);
    }
    cartBump++;
    change();
  }

  void setQty(CartLine l, int q) {
    if (q <= 0) {
      cart.remove(l);
    } else {
      l.qty = q;
    }
    change();
  }

  void removeLine(CartLine l) {
    cart.remove(l);
    change();
  }

  int get cartCount => cart.fold(0, (a, b) => a + b.qty);
  int get subtotal => cart.fold(0, (a, b) => a + b.total);

  int get fee {
    if (cart.isEmpty) return 0;
    final ids = cart.map((e) => itemOf(e.itemId).rest).toSet();
    return ids.fold<int>(0, (a, r) => a + restOf(r).fee);
  }

  int get discount => promo ? (subtotal * 0.10).round() : 0;
  int get total => subtotal + fee - discount;

  bool applyPromo(String code) {
    if (code.trim().toUpperCase() == 'LOKMA10') {
      promo = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  String get currentAddress =>
      addresses.isEmpty ? '' : addresses[addrIndex.clamp(0, addresses.length - 1)];

  void addAddress(String a) {
    if (a.trim().isEmpty) return;
    addresses.add(a.trim());
    addrIndex = addresses.length - 1;
    change();
  }

  void removeAddress(int i) {
    addresses.removeAt(i);
    addrIndex = 0;
    change();
  }

  void selectAddress(int i) {
    addrIndex = i;
    change();
  }

  String _code(String prefix) {
    const c = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return prefix + List.generate(5, (_) => c[r.nextInt(c.length)]).join();
  }

  Order placeOrder(String payment) {
    var prep = 10;
    for (final l in cart) {
      final m = itemOf(l.itemId).mins;
      if (m > prep) prep = m;
    }
    prep = prep.clamp(10, 60);
    final ride = (8 + fee * 0.5).round().clamp(8, 30);
    final o = Order(_code('L'), DateTime.now(),
        cart.map((e) => CartLine(e.itemId, e.size, List.of(e.extras), e.note, e.qty)).toList(),
        subtotal, fee, discount, total, currentAddress, payment,
        prepMinutes: prep, rideMinutes: ride);
    orders.insert(0, o);
    cart.clear();
    promo = false;
    change();
    return o;
  }

  void reorder(Order o) {
    for (final l in o.lines) {
      addToCart(CartLine(l.itemId, l.size, List.of(l.extras), l.note, l.qty));
    }
  }

  // ------------------------------------------------------------- bookings
  List<RTable> tablesFor(String restId) => tablesOf(restId);

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Set<String> takenTables(String restId, DateTime date, String time) {
    final taken = <String>{};
    for (final r in reservations) {
      if (r.cancelled) continue;
      if (r.restId != restId) continue;
      if (!_sameDay(r.date, date)) continue;
      if (!slotsOverlap(r.time, time)) continue;
      taken.add(r.tableId);
    }
    return taken;
  }

  List<RTable> freeTables({
    required String restId,
    required DateTime date,
    required String time,
    required int guests,
    required String zone,
  }) {
    final taken = takenTables(restId, date, time);
    return tablesOf(restId)
        .where((t) => t.seats >= guests && t.zone == zone && !taken.contains(t.id))
        .toList();
  }

  /// Books a specific table. Returns null when that table is no longer free at
  /// that time, so two bookings can never share a table and a slot.
  Reservation? bookTable({
    required String restId,
    required DateTime date,
    required String time,
    required int guests,
    required String zone,
    required String tableId,
  }) {
    final free = freeTables(
        restId: restId, date: date, time: time, guests: guests, zone: zone);
    if (!free.any((t) => t.id == tableId)) return null;
    final r = Reservation(_code('B'), restId, date, time, guests, zone, tableId);
    reservations.insert(0, r);
    change();
    return r;
  }

  void cancelReservation(Reservation r) {
    r.cancelled = true;
    change();
  }

  // -------------------------------------------------------------- tickets
  Uint8List get ticketKey => store.derivedKey('ticket/v1');

  String ticketTextFor(Reservation r) => ticketText(
        ticketKey,
        ticketBody(
          code: r.id,
          restId: r.restId,
          date: r.dateKey,
          time: r.time,
          guests: r.guests,
          tableId: r.tableId,
        ),
      );

  TicketCheck checkTicket(String raw) {
    final parsed = parseTicket(raw);
    if (!parsed.ok) return const TicketCheck('invalid');
    final expected = ticketSignature(ticketKey, parsed.body!);
    if (!Crypto.sameBytes(
        utf8.encode(expected), utf8.encode(parsed.signature!))) {
      return const TicketCheck('invalid');
    }
    Reservation? found;
    for (final r in reservations) {
      if (r.id == parsed.code) {
        found = r;
        break;
      }
    }
    if (found == null) return const TicketCheck('unknown');
    final expectedBody = ticketBody(
      code: found.id,
      restId: found.restId,
      date: found.dateKey,
      time: found.time,
      guests: found.guests,
      tableId: found.tableId,
    );
    if (expectedBody != parsed.body) return const TicketCheck('invalid');
    if (found.cancelled) {
      return TicketCheck('cancelled',
          code: found.id, restId: found.restId, date: found.dateKey, time: found.time, guests: found.guests, tableId: found.tableId);
    }
    final start = DateTime(found.date.year, found.date.month, found.date.day,
        minutesOf(found.time) ~/ 60, minutesOf(found.time) % 60);
    if (DateTime.now().difference(start).inHours > 6) {
      return TicketCheck('expired',
          code: found.id, restId: found.restId, date: found.dateKey, time: found.time, guests: found.guests, tableId: found.tableId);
    }
    return TicketCheck('valid',
        code: found.id, restId: found.restId, date: found.dateKey, time: found.time, guests: found.guests, tableId: found.tableId);
  }

  // ---------------------------------------------------------------- reset
  Future<void> resetAll() async {
    await store.wipe();
    _accounts = [];
    _account = null;
    cart.clear();
    favs.clear();
    orders.clear();
    reservations.clear();
    addresses.clear();
    userName = '';
    phone = '';
    onboarded = false;
    promo = false;
    await _p?.clear();
    loaded = true;
    notifyListeners();
  }
}

class Scope extends InheritedNotifier<AppState> {
  const Scope({super.key, required AppState state, required super.child})
      : super(notifier: state);
  static AppState of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
}

/// Ticker that refreshes the UI every second (for live order tracking).
class Ticker extends StatefulWidget {
  final Widget Function(BuildContext) builder;
  const Ticker(this.builder, {super.key});
  @override
  State<Ticker> createState() => _TickerState();
}

class _TickerState extends State<Ticker> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
