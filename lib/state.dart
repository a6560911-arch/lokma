import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';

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
  Order(this.id, this.at, this.lines, this.subtotal, this.fee, this.discount,
      this.total, this.address, this.payment);

  /// Progress step 0..3 based on elapsed time (demo: ~15 s per step).
  int get step {
    final s = DateTime.now().difference(at).inSeconds;
    return min(3, s ~/ 15);
  }

  bool get delivered => step >= 3;

  Map<String, dynamic> toJson() => {
        'id': id,
        'at': at.toIso8601String(),
        'lines': lines.map((e) => e.toJson()).toList(),
        'sub': subtotal,
        'fee': fee,
        'disc': discount,
        'tot': total,
        'addr': address,
        'pay': payment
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
      j['pay']);
}

class Reservation {
  final String id, restId, seating, time;
  final DateTime date;
  final int guests;
  bool cancelled;
  Reservation(this.id, this.restId, this.date, this.time, this.guests,
      this.seating,
      {this.cancelled = false});
  Map<String, dynamic> toJson() => {
        'id': id,
        'r': restId,
        'd': date.toIso8601String(),
        't': time,
        'g': guests,
        's': seating,
        'c': cancelled
      };
  static Reservation fromJson(Map<String, dynamic> j) => Reservation(
      j['id'], j['r'], DateTime.parse(j['d']), j['t'], j['g'], j['s'],
      cancelled: j['c'] ?? false);
}

class AppState extends ChangeNotifier {
  SharedPreferences? _p;
  bool loaded = false;
  bool ar = true;
  bool dark = false;
  bool onboarded = false;
  String userName = '';
  String phone = '';
  List<String> addresses = [];
  int addrIndex = 0;
  final List<CartLine> cart = [];
  final Set<String> favs = {};
  final List<Order> orders = [];
  final List<Reservation> reservations = [];
  bool promo = false;
  int cartBump = 0; // increments to trigger cart badge animation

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

  Future<void> load() async {
    final p = _p = await SharedPreferences.getInstance();
    ar = p.getBool('ar') ?? true;
    dark = p.getBool('dark') ?? false;
    onboarded = p.getBool('onb') ?? false;
    userName = p.getString('name') ?? '';
    phone = p.getString('phone') ?? '';
    addresses = p.getStringList('addrs') ?? [];
    addrIndex = p.getInt('addrIdx') ?? 0;
    favs.addAll(p.getStringList('favs') ?? []);
    try {
      for (final s in p.getStringList('cart') ?? []) {
        cart.add(CartLine.fromJson(jsonDecode(s)));
      }
      for (final s in p.getStringList('orders') ?? []) {
        orders.add(Order.fromJson(jsonDecode(s)));
      }
      for (final s in p.getStringList('res') ?? []) {
        reservations.add(Reservation.fromJson(jsonDecode(s)));
      }
    } catch (_) {
      cart.clear();
      orders.clear();
      reservations.clear();
    }
    loaded = true;
    notifyListeners();
  }

  void _save() {
    final p = _p;
    if (p == null) return;
    p.setBool('ar', ar);
    p.setBool('dark', dark);
    p.setBool('onb', onboarded);
    p.setString('name', userName);
    p.setString('phone', phone);
    p.setStringList('addrs', addresses);
    p.setInt('addrIdx', addrIndex);
    p.setStringList('favs', favs.toList());
    p.setStringList('cart', cart.map((e) => jsonEncode(e.toJson())).toList());
    p.setStringList('orders', orders.map((e) => jsonEncode(e.toJson())).toList());
    p.setStringList('res', reservations.map((e) => jsonEncode(e.toJson())).toList());
  }

  void change() {
    _save();
    notifyListeners();
  }

  void setLang(bool arabic) {
    ar = arabic;
    change();
  }

  void setDark(bool v) {
    dark = v;
    change();
  }

  void finishOnboarding(String name, String ph) {
    onboarded = true;
    userName = name.trim();
    phone = ph.trim();
    change();
  }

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
    final r = Random();
    return prefix + List.generate(5, (_) => c[r.nextInt(c.length)]).join();
  }

  Order placeOrder(String payment) {
    final o = Order(_code('L'), DateTime.now(), cart.map((e) => CartLine(e.itemId, e.size, List.of(e.extras), e.note, e.qty)).toList(),
        subtotal, fee, discount, total, currentAddress, payment);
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

  Reservation book(String restId, DateTime date, String time, int guests, String seating) {
    final r = Reservation(_code('B'), restId, date, time, guests, seating);
    reservations.insert(0, r);
    change();
    return r;
  }

  void cancelReservation(Reservation r) {
    r.cancelled = true;
    change();
  }

  Future<void> resetAll() async {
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
