import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'state.dart';
import 'widgets.dart';
import 'screens_browse.dart';
import 'screens_auth.dart';
import 'screens_verify.dart';
import 'tables.dart';

Widget _empty(String emoji, String title, [String? sub, Widget? action]) => Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Reveal(child: Text(emoji, style: const TextStyle(fontSize: 76))),
          const SizedBox(height: 10),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          if (sub != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(sub, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600))),
          if (action != null) Padding(padding: const EdgeInsets.only(top: 20), child: action),
        ]),
      ),
    );

// ------------------------------------------------------------------ Cart
class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _code = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(a.t('cart'))),
      body: a.cart.isEmpty
          ? _empty('🛒', a.t('cart_empty'), a.t('cart_empty_d'), SizedBox(width: 220, child: RedButton(a.t('browse'), () => Navigator.of(context).pop())))
          : Column(children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  itemCount: a.cart.length + 1,
                  itemBuilder: (c, i) {
                    if (i == a.cart.length) return _promo(a);
                    final l = a.cart[i];
                    final it = itemOf(l.itemId);
                    return Reveal(
                      key: ValueKey(l.key),
                      index: i,
                      child: Dismissible(
                        key: ValueKey('d${l.key}'),
                        background: Container(margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: kRed, borderRadius: BorderRadius.circular(22)), alignment: AlignmentDirectional.centerStart, padding: const EdgeInsets.symmetric(horizontal: 24), child: const Icon(Icons.delete_rounded, color: Colors.white, size: 30)),
                        secondaryBackground: Container(margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: kRed, borderRadius: BorderRadius.circular(22)), alignment: AlignmentDirectional.centerEnd, padding: const EdgeInsets.symmetric(horizontal: 24), child: const Icon(Icons.delete_rounded, color: Colors.white, size: 30)),
                        onDismissed: (_) => a.removeLine(l),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))]),
                          child: Row(children: [
                            FoodImg(it, w: 78, h: 78, radius: 16),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(a.itemName(it), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                if (it.sizes || l.extras.isNotEmpty)
                                  Text([
                                    if (it.sizes) a.t(['small', 'regular', 'large'][l.size]),
                                    ...l.extras.map((e) => a.ar ? kExtras[e]![0] as String : kExtras[e]![1] as String)
                                  ].join(' • '), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                                const SizedBox(height: 6),
                                Text(a.price(l.total), style: const TextStyle(color: kRed, fontWeight: FontWeight.w900)),
                              ]),
                            ),
                            QtyStepper(qty: l.qty, compact: true, onChanged: (v) => a.setQty(l, v)),
                          ]),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(28)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 24)]),
                child: SafeArea(
                  top: false,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    _row(a.t('subtotal'), a.price(a.subtotal)),
                    _row(a.t('delivery'), a.price(a.fee)),
                    if (a.promo) _row(a.t('discount'), '- ${a.price(a.discount)}', color: kGreen),
                    const Divider(height: 22),
                    _row(a.t('total'), a.price(a.total), big: true),
                    const SizedBox(height: 12),
                    RedButton(a.t('checkout'), () => Navigator.of(context).push(fadeSlide(const CheckoutPage()))),
                  ]),
                ),
              ),
            ]),
    );
  }

  Widget _row(String l, String v, {bool big = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(l, style: TextStyle(fontSize: big ? 19 : 15, fontWeight: big ? FontWeight.w900 : FontWeight.w600, color: big ? null : Colors.grey.shade600)),
          const Spacer(),
          AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: Text(v, key: ValueKey(v), style: TextStyle(fontSize: big ? 21 : 15, fontWeight: FontWeight.w900, color: color ?? (big ? kRed : null)))),
        ]),
      );

  Widget _promo(AppState a) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(children: [
          Expanded(child: TextField(controller: _code, textCapitalization: TextCapitalization.characters, decoration: InputDecoration(hintText: a.t('promo'), prefixIcon: const Icon(Icons.local_offer_outlined, color: kRed)))),
          const SizedBox(width: 10),
          SizedBox(
            width: 100,
            child: RedButton(a.t('apply'), () {
              final ok = a.applyPromo(_code.text);
              toast(context, ok ? a.t('promo_ok') : a.t('promo_bad'), icon: ok ? Icons.check_circle : Icons.error);
            }),
          ),
        ]),
      );
}

// -------------------------------------------------------------- Checkout
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _pay = 'cash';
  final _addr = TextEditingController();
  String? _err;
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(a.t('checkout'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(a.t('address'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 10),
        for (var i = 0; i < a.addresses.length; i++)
          Pop(
            onTap: () => a.selectAddress(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: a.addrIndex == i ? kRed : Colors.grey.withOpacity(0.25), width: a.addrIndex == i ? 2 : 1),
              ),
              child: Row(children: [
                Icon(a.addrIndex == i ? Icons.radio_button_checked : Icons.radio_button_off, color: kRed),
                const SizedBox(width: 10),
                Expanded(child: Text(a.addresses[i], style: const TextStyle(fontWeight: FontWeight.w700))),
              ]),
            ),
          ),
        TextField(
          controller: _addr,
          decoration: InputDecoration(hintText: a.t('addr_hint'), prefixIcon: const Icon(Icons.add_location_alt_outlined, color: kRed), errorText: _err,
              suffixIcon: IconButton(icon: const Icon(Icons.check_circle, color: kRed), onPressed: () {
                a.addAddress(_addr.text);
                _addr.clear();
                setState(() => _err = null);
              })),
        ),
        const SizedBox(height: 24),
        Text(a.t('payment'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 10),
        for (final p in [['cash', Icons.payments_rounded], ['card', Icons.credit_card_rounded], ['wallet', Icons.account_balance_wallet_rounded]])
          Pop(
            onTap: () => setState(() => _pay = p[0] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _pay == p[0] ? kRed.withOpacity(0.1) : Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _pay == p[0] ? kRed : Colors.grey.withOpacity(0.25), width: _pay == p[0] ? 2 : 1),
              ),
              child: Row(children: [
                Icon(p[1] as IconData, color: kRed),
                const SizedBox(width: 12),
                Expanded(child: Text(a.t(p[0] as String), style: const TextStyle(fontWeight: FontWeight.w800))),
                if (_pay == p[0]) const Icon(Icons.check_circle, color: kRed),
              ]),
            ),
          ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            Row(children: [Text(a.t('subtotal')), const Spacer(), Text(a.price(a.subtotal), style: const TextStyle(fontWeight: FontWeight.w800))]),
            const SizedBox(height: 6),
            Row(children: [Text(a.t('delivery')), const Spacer(), Text(a.price(a.fee), style: const TextStyle(fontWeight: FontWeight.w800))]),
            if (a.promo) ...[const SizedBox(height: 6), Row(children: [Text(a.t('discount')), const Spacer(), Text('- ${a.price(a.discount)}', style: const TextStyle(fontWeight: FontWeight.w800, color: kGreen))])],
            const Divider(height: 22),
            Row(children: [Text(a.t('total'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)), const Spacer(), Text(a.price(a.total), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: kRed))]),
          ]),
        ),
        const DemoBanner(),
        const SizedBox(height: 12),
        RedButton(a.t('place_order'), () {
          if (a.currentAddress.isEmpty) {
            setState(() => _err = a.t('need_addr'));
            return;
          }
          final o = a.placeOrder(_pay);
          Navigator.of(context).pushAndRemoveUntil(fadeSlide(SuccessPage(o)), (r) => r.isFirst);
        }),
        const SizedBox(height: 30),
      ]),
    );
  }
}

class SuccessPage extends StatelessWidget {
  final Order o;
  const SuccessPage(this.o, {super.key});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      body: Stack(children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const CheckBurst(),
              const SizedBox(height: 26),
              Reveal(index: 3, child: Text(a.t('order_done'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900))),
              const SizedBox(height: 8),
              Reveal(index: 4, child: Text('${a.t('order_no')} ${a.digits(o.id)}', style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.w700))),
              const SizedBox(height: 34),
              Reveal(index: 5, child: RedButton(a.t('track'), () => Navigator.of(context).pushReplacement(fadeSlide(TrackPage(o))), icon: Icons.delivery_dining)),
              const SizedBox(height: 10),
              Reveal(index: 6, child: TextButton(onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst), child: Text(a.t('home'), style: const TextStyle(fontWeight: FontWeight.w800)))),
            ]),
          ),
        ),
        const Positioned.fill(child: Confetti()),
      ]),
    );
  }
}

// -------------------------------------------------------------- Tracking
class TrackPage extends StatelessWidget {
  final Order o;
  const TrackPage(this.o, {super.key});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('${a.t('order_no')} ${a.digits(o.id)}')),
      body: Ticker((c) {
        final step = o.step;
        final prog = o.progress;
        final stageAt = [o.acceptedAt, o.preparingAt, o.pickedAt, o.deliveredAt];
        final emojis = ['📝', '👨‍🍳', '🛵', '🎉'];
        return ListView(padding: const EdgeInsets.all(22), children: [
          Container(
            height: 200,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [kRed.withOpacity(0.15), kAmber.withOpacity(0.2)]), borderRadius: BorderRadius.circular(28)),
            child: Stack(alignment: Alignment.center, children: [
              Positioned(left: 24, right: 24, bottom: 46, child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: prog, minHeight: 10, backgroundColor: Colors.white.withOpacity(0.6), color: kRed))),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 60),
                  child: LayoutBuilder(builder: (c, cons) {
                    final x = (cons.maxWidth - 50) * prog;
                    return Stack(alignment: Alignment.bottomLeft, children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeInOut,
                        left: a.ar ? null : x,
                        right: a.ar ? x : null,
                        bottom: 0,
                        child: Text(step >= 3 ? '🏠' : '🛵', style: const TextStyle(fontSize: 46)),
                      ),
                    ]);
                  }),
                ),
              ),
              Positioned(left: 20, top: 16, child: const Text('🍽️', style: TextStyle(fontSize: 30))),
              Positioned(right: 20, top: 16, child: const Text('🏠', style: TextStyle(fontSize: 30))),
              Positioned(bottom: 12, child: Text(a.t(['step1', 'step2', 'step3', 'step4'][step]), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17))),
            ]),
          ),
          const SizedBox(height: 24),
          for (var k = 0; k < 4; k++)
            Reveal(
              index: k,
              child: IntrinsicHeight(
                child: Row(children: [
                  Column(children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(color: k <= step ? kRed : Colors.grey.withOpacity(0.2), shape: BoxShape.circle, boxShadow: k == step ? [BoxShadow(color: kRed.withOpacity(0.5), blurRadius: 16)] : []),
                      alignment: Alignment.center,
                      child: Text(emojis[k], style: const TextStyle(fontSize: 22)),
                    ),
                    if (k < 3) Expanded(child: AnimatedContainer(duration: const Duration(milliseconds: 500), width: 4, color: k < step ? kRed : Colors.grey.withOpacity(0.25))),
                  ]),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 26, top: 10),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a.t(['step1', 'step2', 'step3', 'step4'][k]), style: TextStyle(fontWeight: k == step ? FontWeight.w900 : FontWeight.w600, fontSize: k == step ? 18 : 15, color: k <= step ? null : Colors.grey)),
                        Text(a.clock(stageAt[k]), style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: kRed.withOpacity(0.08), borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              const Icon(Icons.schedule_rounded, color: kRed, size: 20),
              const SizedBox(width: 8),
              Text(a.t('eta'), style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(a.clock(o.deliveredAt), style: const TextStyle(fontWeight: FontWeight.w900, color: kRed)),
            ]),
          ),
          const SizedBox(height: 8),
          _OrderSummary(o),
          const DemoBanner(),
        ]);
      }),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final Order o;
  const _OrderSummary(this.o);
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final l in o.lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Text('${a.digits(l.qty)} × ', style: const TextStyle(fontWeight: FontWeight.w800, color: kRed)),
              Expanded(child: Text(a.itemName(itemOf(l.itemId)), style: const TextStyle(fontWeight: FontWeight.w700))),
              Text(a.price(l.total)),
            ]),
          ),
        const Divider(),
        Row(children: [Text(a.t('total'), style: const TextStyle(fontWeight: FontWeight.w900)), const Spacer(), Text(a.price(o.total), style: const TextStyle(fontWeight: FontWeight.w900, color: kRed, fontSize: 18))]),
        const SizedBox(height: 6),
        Row(children: [const Icon(Icons.location_on, size: 16, color: kRed), const SizedBox(width: 4), Expanded(child: Text(o.address, style: TextStyle(color: Colors.grey.shade600)))]),
      ]),
    );
  }
}

// --------------------------------------------------------------- Booking
class BookingPage extends StatefulWidget {
  final String? initialRest;
  final bool standalone;
  const BookingPage({super.key, this.initialRest, this.standalone = false});
  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  String? _rest;
  int _day = 0;
  String? _time;
  String? _table;
  int _guests = 2;
  String _seat = 'indoor';

  @override
  void initState() {
    super.initState();
    _rest = widget.initialRest;
  }

  String _dayLabel(AppState a, DateTime d, int i) {
    if (i == 0) return a.t('today');
    if (i == 1) return a.t('tomorrow');
    const ar = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return (a.ar ? ar : en)[d.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final dine = kRests.where((r) => r.dineIn).toList();
    final today = DateTime.now();
    final days = List.generate(7, (i) => DateTime(today.year, today.month, today.day).add(Duration(days: i)));
    final body = ListView(padding: EdgeInsets.fromLTRB(20, 8, 20, widget.standalone ? 30 : 120), children: [
      Text(a.t('choose_rest'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      const SizedBox(height: 10),
      SizedBox(
        height: 118,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: dine.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (c, i) {
            final r = dine[i];
            final on = _rest == r.id;
            return Pop(
              onTap: () => setState(() {
                _rest = r.id;
                _time = null;
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 104,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: on ? kRed : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [BoxShadow(color: on ? kRed.withOpacity(0.4) : Colors.black.withOpacity(0.06), blurRadius: 14, offset: const Offset(0, 5))],
                ),
                child: Column(children: [
                  RestImg(r, w: 88, h: 64, radius: 14),
                  const SizedBox(height: 6),
                  Text(a.restName(r), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: on ? Colors.white : null)),
                ]),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 22),
      Text(a.t('date'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      const SizedBox(height: 10),
      SizedBox(
        height: 78,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 7,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (c, i) {
            final on = _day == i;
            return Pop(
              onTap: () => setState(() {
                _day = i;
                _time = null;
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 74,
                decoration: BoxDecoration(
                  color: on ? kRed : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: on ? kRed : Colors.grey.withOpacity(0.25)),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(_dayLabel(a, days[i], i), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: on ? Colors.white70 : Colors.grey)),
                  Text(a.digits(days[i].day), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: on ? Colors.white : null)),
                ]),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 22),
      Text(a.t('time'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      const SizedBox(height: 10),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (final t in kSlots)
          Builder(builder: (_) {
            final free = _rest == null
                ? null
                : a.freeTables(restId: _rest!, date: days[_day], time: t, guests: _guests, zone: _seat).length;
            final taken = free == 0;
            final on = _time == t;
            return Pop(
              onTap: taken
                  ? null
                  : () => setState(() {
                        _time = t;
                        _table = null;
                      }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: taken ? Colors.grey.withOpacity(0.15) : on ? kRed : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: on ? kRed : Colors.grey.withOpacity(0.25)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(a.digits(t), style: TextStyle(fontWeight: FontWeight.w800, color: taken ? Colors.grey : on ? Colors.white : null, decoration: taken ? TextDecoration.lineThrough : null)),
                  if (free != null)
                    Text('${a.digits(free)} ${a.t('tables_free')}',
                        style: TextStyle(fontSize: 9.5, color: taken ? Colors.grey : on ? Colors.white70 : Colors.grey.shade600)),
                ]),
              ),
            );
          }),
      ]),
      if (_rest != null && _time != null) ...[
        const SizedBox(height: 22),
        Text(a.t('pick_table'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final t in a.freeTables(restId: _rest!, date: days[_day], time: _time!, guests: _guests, zone: _seat))
            Pop(
              onTap: () => setState(() => _table = t.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: _table == t.id ? kRed : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _table == t.id ? kRed : Colors.grey.withOpacity(0.25)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('${a.t('table')} ${a.digits(t.id.substring(1))}',
                      style: TextStyle(fontWeight: FontWeight.w900, color: _table == t.id ? Colors.white : null)),
                  Text('${a.digits(t.seats)} ${a.t('seats')}',
                      style: TextStyle(fontSize: 10, color: _table == t.id ? Colors.white70 : Colors.grey.shade600)),
                ]),
              ),
            ),
        ]),
      ],
      const SizedBox(height: 22),
      Row(children: [
        Text(a.t('guests'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const Spacer(),
        QtyStepper(qty: _guests, onChanged: (v) => setState(() => _guests = v.clamp(1, 12))),
      ]),
      const SizedBox(height: 22),
      Text(a.t('seating'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      const SizedBox(height: 10),
      Row(children: [
        for (final s in [['indoor', '🛋️'], ['outdoor', '🌳'], ['family', '👨‍👩‍👧']])
          Expanded(
            child: Pop(
              onTap: () => setState(() => _seat = s[0]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _seat == s[0] ? kRed.withOpacity(0.12) : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _seat == s[0] ? kRed : Colors.grey.withOpacity(0.25), width: _seat == s[0] ? 2 : 1),
                ),
                child: Column(children: [Text(s[1], style: const TextStyle(fontSize: 26)), Text(a.t(s[0]), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5))]),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 26),
      const DemoBanner(),
      const SizedBox(height: 8),
      RedButton(a.t('confirm_book'), () {
        if (_rest == null) {
          toast(context, a.t('pick_rest'), icon: Icons.error);
          return;
        }
        if (_time == null) {
          toast(context, a.t('time'), icon: Icons.error);
          return;
        }
        if (_table == null) {
          toast(context, a.t('pick_table'), icon: Icons.error);
          return;
        }
        final r = a.bookTable(
          restId: _rest!,
          date: days[_day],
          time: _time!,
          guests: _guests,
          zone: _seat,
          tableId: _table!,
        );
        if (r == null) {
          toast(context, a.t('err_table_taken'), icon: Icons.error);
          setState(() {
            _time = null;
            _table = null;
          });
          return;
        }
        Navigator.of(context).push(fadeSlide(TicketPage(r, celebrate: true)));
        setState(() {
          _time = null;
          _table = null;
        });
      }, icon: Icons.event_available_rounded),
    ]);
    if (widget.standalone) {
      return Scaffold(appBar: AppBar(title: Text(a.t('book_table'))), body: body);
    }
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 6), child: Row(children: [Expanded(child: Text(a.t('book_table'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))), const Text('🍽️', style: TextStyle(fontSize: 30))])),
        Expanded(child: body),
      ]),
    );
  }
}

class TicketPage extends StatelessWidget {
  final Reservation r;
  final bool celebrate;
  const TicketPage(this.r, {super.key, this.celebrate = false});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final rest = restOf(r.restId);
    return Scaffold(
      appBar: AppBar(title: Text(a.t('booked'))),
      body: Stack(children: [
        ListView(padding: const EdgeInsets.all(24), children: [
          if (celebrate) const Center(child: CheckBurst(size: 90)),
          const SizedBox(height: 20),
          Reveal(
            index: 2,
            child: Container(
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 24, offset: const Offset(0, 10))]),
              child: Column(children: [
                ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(28)), child: Stack(children: [RestImg(rest, w: double.infinity, h: 130, radius: 0), Positioned.fill(child: Container(color: Colors.black38)), Positioned(left: 18, right: 18, bottom: 12, child: Text(a.restName(rest), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)))])),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    Row(children: [
                      _kv(a.t('date'), a.digits('${r.date.day}/${r.date.month}/${r.date.year}')),
                      _kv(a.t('time'), a.digits(r.time)),
                      _kv(a.t('guests'), a.digits(r.guests)),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      _kv(a.t('seating'), a.t(r.seating)),
                      _kv(a.t('table'), a.digits(r.tableId.substring(1))),
                      _kv(a.t('booking_code'), r.id),
                    ]),
                    const SizedBox(height: 18),
                    Row(children: List.generate(24, (i) => Expanded(child: Container(height: 2, margin: const EdgeInsets.symmetric(horizontal: 2), color: Colors.grey.withOpacity(0.4))))),
                    const SizedBox(height: 18),
                    QrView(a.ticketTextFor(r), size: 200),
                    const SizedBox(height: 10),
                    Text(a.t('qr_hint'), style: TextStyle(color: Colors.grey.shade600)),
                  ]),
                ),
              ]),
            ),
          ),
          const DemoBanner(),
          const SizedBox(height: 12),
          RedButton(a.t('home'), () => Navigator.of(context).popUntil((r) => r.isFirst)),
        ]),
        if (celebrate) const Positioned.fill(child: Confetti()),
      ]),
    );
  }

  Widget _kv(String k, String v) => Expanded(
        child: Column(children: [
          Text(k, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 2),
          Text(v, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        ]),
      );
}

// ---------------------------------------------------------------- Orders
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return DefaultTabController(
      length: 2,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 10), child: Align(alignment: AlignmentDirectional.centerStart, child: Text(a.t('orders'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)))),
          TabBar(
            labelColor: kRed,
            indicatorColor: kRed,
            labelStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 16),
            tabs: [Tab(text: a.t('orders')), Tab(text: a.t('my_res'))],
          ),
          Expanded(
            child: TabBarView(children: [
              a.orders.isEmpty
                  ? _empty('🧾', a.t('no_orders'))
                  : Ticker((c) => ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
                        itemCount: a.orders.length,
                        itemBuilder: (c, i) {
                          final o = a.orders[i];
                          return Reveal(
                            index: i,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 14, offset: const Offset(0, 5))]),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Text('${a.t('order_no')} ${a.digits(o.id)}', style: const TextStyle(fontWeight: FontWeight.w900)),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: (o.delivered ? kGreen : kAmber).withOpacity(0.18), borderRadius: BorderRadius.circular(12)),
                                    child: Text(o.delivered ? a.t('delivered') : a.t('in_progress'), style: TextStyle(color: o.delivered ? kGreen : const Color(0xFFB77900), fontWeight: FontWeight.w800, fontSize: 12)),
                                  ),
                                ]),
                                const SizedBox(height: 8),
                                Text(o.lines.map((l) => '${a.digits(l.qty)}× ${a.itemName(itemOf(l.itemId))}').join('، '), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600)),
                                const SizedBox(height: 10),
                                Row(children: [
                                  Text(a.price(o.total), style: const TextStyle(color: kRed, fontWeight: FontWeight.w900, fontSize: 17)),
                                  const Spacer(),
                                  TextButton(onPressed: () { a.reorder(o); toast(context, a.t('added')); }, child: Text(a.t('reorder'), style: const TextStyle(fontWeight: FontWeight.w800))),
                                  const SizedBox(width: 4),
                                  SizedBox(width: 96, height: 40, child: RedButton(a.t('view'), () => Navigator.of(context).push(fadeSlide(TrackPage(o))))),
                                ]),
                              ]),
                            ),
                          );
                        },
                      )),
              a.reservations.isEmpty
                  ? _empty('📅', a.t('no_res'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
                      itemCount: a.reservations.length,
                      itemBuilder: (c, i) {
                        final r = a.reservations[i];
                        final rest = restOf(r.restId);
                        return Reveal(
                          index: i,
                          child: Pop(
                            onTap: () => Navigator.of(context).push(fadeSlide(TicketPage(r))),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 14, offset: const Offset(0, 5))]),
                              child: Row(children: [
                                RestImg(rest, w: 70, h: 70, radius: 16),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(a.restName(rest), style: const TextStyle(fontWeight: FontWeight.w900)),
                                    Text('${a.digits('${r.date.day}/${r.date.month}')}  ${a.digits(r.time)}  •  ${a.digits(r.guests)} 👥', style: TextStyle(color: Colors.grey.shade600)),
                                    Text(r.cancelled ? a.t('cancelled') : a.t('confirmed'), style: TextStyle(color: r.cancelled ? kRed : kGreen, fontWeight: FontWeight.w800, fontSize: 12)),
                                  ]),
                                ),
                                if (!r.cancelled) IconButton(onPressed: () => a.cancelReservation(r), icon: const Icon(Icons.cancel_outlined, color: kRed)),
                              ]),
                            ),
                          ),
                        );
                      },
                    ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// --------------------------------------------------------------- Profile
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    Widget tile(IconData i, String label, VoidCallback f,
            {Widget? trailing, Color iconColor = kRed}) =>
        Pop(
          onTap: f,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(i, color: iconColor, size: 22)),
              const SizedBox(width: 14),
              Expanded(
                  child: Text(label,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15.5))),
              trailing ?? const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            ]),
          ),
        );

    return SafeArea(
      bottom: false,
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 120), children: [
        Reveal(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [kRedLight, kRed]),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                      color: kRed.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8))
                ]),
            child: Row(children: [
              Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(
                      a.userName.isEmpty
                          ? '🙂'
                          : a.userName.characters.first.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 30, fontWeight: FontWeight.w900, color: kRed))),
              const SizedBox(width: 16),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(a.userName.isEmpty ? '—' : a.userName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w900)),
                    Text(a.email,
                        style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    if (a.phone.isNotEmpty)
                      Text(a.digits(a.phone),
                          style: const TextStyle(color: Colors.white70)),
                  ])),
              Pop(
                  onTap: () => _editProfile(context, a),
                  child: const Icon(Icons.edit_rounded, color: Colors.white)),
            ]),
          ),
        ),
        const SizedBox(height: 18),
        Reveal(
            index: 1,
            child: tile(Icons.qr_code_scanner_rounded, a.t('verify_ticket'),
                () => Navigator.of(context).push(fadeSlide(const ScanPage())))),
        Reveal(
            index: 2,
            child: tile(Icons.favorite_rounded, a.t('favorites'),
                () => Navigator.of(context).push(fadeSlide(const FavoritesPage())))),
        Reveal(
            index: 3,
            child: tile(Icons.location_on_rounded, a.t('addresses'),
                () => Navigator.of(context).push(fadeSlide(const AddressesPage())))),
        Reveal(
            index: 4,
            child: tile(Icons.lock_reset_rounded, a.t('change_pass'),
                () => _changePassword(context, a))),
        Reveal(
            index: 5,
            child: tile(Icons.language_rounded, a.t('language'),
                () => a.setLang(!a.ar),
                trailing: Text(a.ar ? 'العربية' : 'English',
                    style: const TextStyle(
                        color: kRed, fontWeight: FontWeight.w900)))),
        Reveal(
            index: 6,
            child: tile(Icons.dark_mode_rounded, a.t('dark'),
                () => a.setDark(!a.dark),
                trailing: Switch(value: a.dark, activeColor: kRed, onChanged: a.setDark))),
        Reveal(
            index: 7,
            child: tile(Icons.info_rounded, a.t('about'),
                () => Navigator.of(context).push(fadeSlide(const AboutPage())))),
        Reveal(
          index: 8,
          child: tile(Icons.logout_rounded, a.t('sign_out'), () async {
            await a.signOut();
            if (context.mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                  fadeSlide(const LoginPage()), (r) => r.isFirst);
            }
          }, iconColor: const Color(0xFF6B7280)),
        ),
        Reveal(
          index: 9,
          child: tile(Icons.delete_forever_rounded, a.t('reset'), () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22)),
                title: Text(a.t('reset')),
                content: Text(a.t('reset_confirm'),
                    style: const TextStyle(height: 1.6)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: Text(a.t('cancel'))),
                  TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(a.t('yes_delete'),
                          style: const TextStyle(color: kRed))),
                ],
              ),
            );
            if (ok != true) return;
            await a.resetAll();
            if (context.mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                  fadeSlide(const LoginPage()), (r) => r.isFirst);
            }
          }),
        ),
        const SizedBox(height: 10),
        Center(
            child: Text(a.t('demo_note'),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
      ]),
    );
  }

  void _editProfile(BuildContext context, AppState a) {
    final n = TextEditingController(text: a.userName);
    final p = TextEditingController(text: a.phone);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => Directionality(
        textDirection: a.ar ? TextDirection.rtl : TextDirection.ltr,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              22, 22, 22, 22 + MediaQuery.of(c).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
                controller: n,
                decoration: InputDecoration(labelText: a.t('name'))),
            const SizedBox(height: 12),
            TextField(
                controller: p,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: a.t('phone'))),
            const SizedBox(height: 18),
            RedButton(a.t('save'), () {
              a.updateProfile(name: n.text, phoneNumber: p.text);
              Navigator.pop(c);
            }),
          ]),
        ),
      ),
    );
  }

  void _changePassword(BuildContext context, AppState a) {
    final cur = TextEditingController();
    final next = TextEditingController();
    final again = TextEditingController();
    String? err;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => StatefulBuilder(
        builder: (c, setSheet) {
          return Directionality(
            textDirection: a.ar ? TextDirection.rtl : TextDirection.ltr,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  22, 22, 22, 22 + MediaQuery.of(c).viewInsets.bottom),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(a.t('change_pass'),
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w900)),
                const SizedBox(height: 16),
                TextField(
                    controller: cur,
                    obscureText: true,
                    decoration:
                        InputDecoration(labelText: a.t('current_pass'))),
                const SizedBox(height: 12),
                TextField(
                    controller: next,
                    obscureText: true,
                    decoration:
                        InputDecoration(labelText: a.t('new_pass'))),
                const SizedBox(height: 12),
                TextField(
                    controller: again,
                    obscureText: true,
                    decoration:
                        InputDecoration(labelText: a.t('confirm_pass'))),
                if (err != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(err!,
                        style: const TextStyle(
                            color: kRed, fontWeight: FontWeight.w700)),
                  ),
                const SizedBox(height: 18),
                RedButton(a.t('save'), () {
                  if (next.text != again.text) {
                    setSheet(() => err = a.t('err_pass_match'));
                    return;
                  }
                  final problem = a.changePassword(cur.text, next.text);
                  if (problem != null) {
                    setSheet(() => err = a.t(problem));
                    return;
                  }
                  Navigator.pop(c);
                  toast(context, a.t('pass_changed'));
                }),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final list = kItems.where((i) => a.favs.contains(i.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(a.t('favorites'))),
      body: list.isEmpty
          ? _empty('💔', a.t('no_fav'))
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.78),
              itemCount: list.length,
              itemBuilder: (c, i) => Reveal(index: i, child: ItemCard(list[i], tag: 'f')),
            ),
    );
  }
}

class AddressesPage extends StatefulWidget {
  const AddressesPage({super.key});
  @override
  State<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends State<AddressesPage> {
  final _c = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(a.t('addresses'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        for (var i = 0; i < a.addresses.length; i++)
          Reveal(
            index: i,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                const Icon(Icons.location_on, color: kRed),
                const SizedBox(width: 10),
                Expanded(child: Text(a.addresses[i], style: const TextStyle(fontWeight: FontWeight.w700))),
                IconButton(onPressed: () { a.removeAddress(i); setState(() {}); }, icon: const Icon(Icons.delete_outline, color: kRed)),
              ]),
            ),
          ),
        TextField(controller: _c, decoration: InputDecoration(hintText: a.t('addr_hint'), prefixIcon: const Icon(Icons.add_location_alt_outlined, color: kRed))),
        const SizedBox(height: 14),
        RedButton(a.t('add_address'), () {
          a.addAddress(_c.text);
          _c.clear();
          setState(() {});
        }),
      ]),
    );
  }
}

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});
  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  Map<String, dynamic> _cr = {};
  @override
  void initState() {
    super.initState();
    rootBundle.loadString('assets/data/credits.json').then((s) => setState(() => _cr = jsonDecode(s)));
  }

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(a.t('about'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Center(child: LokmaLogo(size: 90)),
        const SizedBox(height: 14),
        Text(a.t('demo_note'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(a.t('photo_note'), textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(height: 16),
        for (final e in _cr.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text('• ${a.itemName(itemOf(e.key))}: ${e.value['title']} (${e.value['artist']}), ${e.value['license']}', style: const TextStyle(fontSize: 11.5, height: 1.4), textDirection: TextDirection.ltr),
          ),
      ]),
    );
  }
}
