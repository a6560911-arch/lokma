import 'dart:async';
import 'package:flutter/material.dart';
import 'data.dart';
import 'state.dart';
import 'widgets.dart';
import 'screens_order.dart';

// ------------------------------------------------------------- Item card
class ItemCard extends StatelessWidget {
  final Item item;
  final String tag;
  const ItemCard(this.item, {super.key, this.tag = ''});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Pop(
      onTap: () => Navigator.of(context).push(fadeSlide(ItemPage(item, tag))),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(children: [
              Positioned.fill(
                child: Hero(tag: 'img_${item.id}$tag', child: FoodImg(item, radius: 24)),
              ),
              PositionedDirectional(top: 8, end: 8, child: HeartBtn(item.id, size: 32)),
              if (item.veg)
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(10)),
                    child: Text('🌱 ${a.t('veg')}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.itemName(item), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
              Text(a.restName(restOf(item.rest)), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.star_rounded, color: kAmber, size: 17),
                Text(a.digits(item.rating), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                const Spacer(),
                Text(a.price(item.price), style: const TextStyle(color: kRed, fontWeight: FontWeight.w900, fontSize: 14)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------- Home
class HomePage extends StatefulWidget {
  final void Function(int) onTab;
  const HomePage({super.key, required this.onTab});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _pc = PageController(viewportFraction: 0.88);
  Timer? _t;
  int _page = 0;
  String _cat = 'all';

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_pc.hasClients) return;
      _page = (_page + 1) % 3;
      _pc.animateToPage(_page, duration: const Duration(milliseconds: 600), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final popular = (kItems.toList()..sort((x, y) => y.rating.compareTo(x.rating))).take(10).toList();
    final list = _cat == 'all' ? kItems.toList() : kItems.where((i) => i.cat == _cat).toList();
    final offers = [
      ['offer1', 'offer1d', '🍔', kRed, kRedLight],
      ['offer2', 'offer2d', '🍽️', const Color(0xFF00897B), const Color(0xFF4DB6AC)],
      ['offer3', 'offer3d', '🥤', const Color(0xFFFF7A00), const Color(0xFFFFB74D)],
    ];
    return SafeArea(
      bottom: false,
      child: ListView(padding: const EdgeInsets.only(bottom: 120), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Row(children: [
            const LokmaLogo(size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${a.t('hello')} ${a.userName.isEmpty ? '' : a.userName} 👋', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18), maxLines: 1, overflow: TextOverflow.ellipsis),
                Row(children: [
                  const Icon(Icons.location_on, color: kRed, size: 15),
                  Flexible(
                    child: Text(a.currentAddress.isEmpty ? a.t('deliver_to') : a.currentAddress,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
                  ),
                ]),
              ]),
            ),
            Pop(
              onTap: () => a.setLang(!a.ar),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: kRed.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                child: Text(a.ar ? 'EN' : 'ع', style: const TextStyle(color: kRed, fontWeight: FontWeight.w900)),
              ),
            ),
          ]),
        ),
        Reveal(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Pop(
              onTap: () => widget.onTab(1),
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 14, offset: const Offset(0, 5))]),
                child: Row(children: [
                  const Icon(Icons.search_rounded, color: kRed),
                  const SizedBox(width: 10),
                  Expanded(child: Text(a.t('search_hint'), style: TextStyle(color: Colors.grey.shade500))),
                  const Icon(Icons.tune_rounded, color: kRed),
                ]),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _pc,
            itemCount: 3,
            onPageChanged: (v) => _page = v,
            itemBuilder: (c, i) {
              final o = offers[i];
              return AnimatedBuilder(
                animation: _pc,
                builder: (_, child) {
                  double v = 1;
                  if (_pc.position.haveDimensions) v = (1 - ((_pc.page ?? 0) - i).abs() * 0.1).clamp(0.88, 1.0);
                  return Transform.scale(scale: v, child: child);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [o[3] as Color, o[4] as Color], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [BoxShadow(color: (o[3] as Color).withOpacity(0.4), blurRadius: 18, offset: const Offset(0, 8))],
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a.t(o[0] as String), style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, height: 1.25)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(14)),
                          child: Text(a.t(o[1] as String), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5)),
                        ),
                      ]),
                    ),
                    _Bob(child: Text(o[2] as String, style: const TextStyle(fontSize: 76))),
                  ]),
                ),
              );
            },
          ),
        ),
        SectionTitle(a.t('categories')),
        SizedBox(
          height: 48,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Chip2(a.t('all'), _cat == 'all', () => setState(() => _cat = 'all'), emoji: '✨')),
            for (final c in kCats)
              Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Chip2(a.catName(c), _cat == c.id, () => setState(() => _cat = c.id), emoji: c.emoji)),
          ]),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: SizedBox(
            key: ValueKey(_cat),
            height: 230,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (c, i) => Reveal(index: i, from: const Offset(0.3, 0), child: SizedBox(width: 165, child: ItemCard(list[i], tag: 'h'))),
            ),
          ),
        ),
        SectionTitle(a.t('popular'), onAll: () => widget.onTab(1)),
        SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: popular.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (c, i) => Reveal(index: i, from: const Offset(0.3, 0), child: SizedBox(width: 165, child: ItemCard(popular[i], tag: 'p'))),
          ),
        ),
        SectionTitle(a.t('restaurants')),
        for (var i = 0; i < kRests.length; i++)
          Reveal(index: i, child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 14), child: RestCard(kRests[i]))),
      ]),
    );
  }
}

class _Bob extends StatefulWidget {
  final Widget child;
  const _Bob({required this.child});
  @override
  State<_Bob> createState() => _BobState();
}

class _BobState extends State<_Bob> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.translate(offset: Offset(0, -10 * Curves.easeInOut.transform(_c.value)), child: Transform.rotate(angle: (_c.value - 0.5) * 0.2, child: child)),
        child: widget.child,
      );
}

class RestCard extends StatelessWidget {
  final Restaurant r;
  const RestCard(this.r, {super.key});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Pop(
      onTap: () => Navigator.of(context).push(fadeSlide(RestaurantPage(r))),
      child: Container(
        height: 108,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          Padding(padding: const EdgeInsets.all(10), child: Hero(tag: 'rest_${r.id}', child: RestImg(r, w: 88, h: 88, radius: 18))),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.restName(r), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              Text(a.ar ? r.tagAr : r.tagEn, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.star_rounded, color: kAmber, size: 17),
                Text(a.digits(r.rating), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
                const SizedBox(width: 10),
                Icon(Icons.timer_outlined, size: 15, color: Colors.grey.shade600),
                Text(' ${a.digits(r.mins)} ${a.t('min')}', style: const TextStyle(fontSize: 12)),
                if (r.dineIn) ...[const SizedBox(width: 10), const Icon(Icons.event_seat, size: 15, color: kGreen)],
              ]),
            ]),
          ),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.chevron_right_rounded, color: kRed)),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------- Explore
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});
  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _q = TextEditingController();
  String _cat = 'all';
  bool _veg = false;
  String _sort = 'rating';

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final q = _q.text.trim().toLowerCase();
    var list = kItems.where((i) {
      if (_cat != 'all' && i.cat != _cat) return false;
      if (_veg && !i.veg) return false;
      if (q.isEmpty) return true;
      final r = restOf(i.rest);
      return i.ar.contains(q) || i.en.toLowerCase().contains(q) || r.ar.contains(q) || r.en.toLowerCase().contains(q) || catOf(i.cat).ar.contains(q) || catOf(i.cat).en.toLowerCase().contains(q);
    }).toList();
    list.sort((x, y) => _sort == 'price' ? x.price.compareTo(y.price) : _sort == 'time' ? x.mins.compareTo(y.mins) : y.rating.compareTo(x.rating));
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: TextField(
            controller: _q,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: a.t('search_hint'),
              prefixIcon: const Icon(Icons.search_rounded, color: kRed),
              suffixIcon: q.isEmpty ? null : IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _q.clear())),
            ),
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Chip2(a.t('all'), _cat == 'all', () => setState(() => _cat = 'all'), emoji: '✨')),
            for (final c in kCats)
              Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Chip2(a.catName(c), _cat == c.id, () => setState(() => _cat = c.id), emoji: c.emoji)),
          ]),
        ),
        SizedBox(
          height: 52,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6), child: Chip2(a.t('veg'), _veg, () => setState(() => _veg = !_veg), emoji: '🌱')),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6), child: Chip2(a.t('by_rating'), _sort == 'rating', () => setState(() => _sort = 'rating'), emoji: '⭐')),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6), child: Chip2(a.t('by_price'), _sort == 'price', () => setState(() => _sort = 'price'), emoji: '💰')),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6), child: Chip2(a.t('by_time'), _sort == 'time', () => setState(() => _sort = 'time'), emoji: '⚡')),
          ]),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('🔍', style: TextStyle(fontSize: 64)), const SizedBox(height: 8), Text(a.t('no_results'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))]))
              : GridView.builder(
                  key: ValueKey('$_cat$_veg$_sort$q'),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.78),
                  itemCount: list.length,
                  itemBuilder: (c, i) => Reveal(index: i % 8, child: ItemCard(list[i], tag: 'x')),
                ),
        ),
      ]),
    );
  }
}

// ------------------------------------------------------------- Item page
class ItemPage extends StatefulWidget {
  final Item item;
  final String tag;
  const ItemPage(this.item, this.tag, {super.key});
  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  int _size = 1, _qty = 1;
  final Set<String> _ex = {};
  final _note = TextEditingController();

  int get _unit => CartLine(widget.item.id, _size, _ex.toList(), '', 1).unit;

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final it = widget.item;
    final r = restOf(it.rest);
    final sizes = ['small', 'regular', 'large'];
    return Scaffold(
      body: Stack(children: [
        ListView(padding: EdgeInsets.zero, children: [
          Stack(children: [
            SizedBox(
              height: 330,
              width: double.infinity,
              child: Hero(tag: 'img_${it.id}${widget.tag}', child: FoodImg(it, radius: 0)),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(0.35), Colors.transparent], stops: const [0, 0.4]))),
              ),
            ),
          ]),
          Transform.translate(
            offset: const Offset(0, -30),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 130),
              decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(32))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Reveal(child: Text(a.itemName(it), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
                const SizedBox(height: 6),
                Reveal(
                  index: 1,
                  child: Pop(
                    onTap: () => Navigator.of(context).push(fadeSlide(RestaurantPage(r))),
                    child: Text('${r.emoji} ${a.restName(r)}', style: const TextStyle(color: kRed, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 14),
                Reveal(
                  index: 2,
                  child: Wrap(spacing: 10, runSpacing: 8, children: [
                    _Info(Icons.star_rounded, a.digits(it.rating), kAmber),
                    _Info(Icons.timer_outlined, '${a.digits(it.mins)} ${a.t('min')}', kRed),
                    _Info(Icons.local_fire_department_rounded, '${a.digits(it.kcal)} ${a.t('kcal')}', const Color(0xFFFF7A00)),
                    if (it.veg) _Info(Icons.eco_rounded, a.t('veg'), kGreen),
                  ]),
                ),
                const SizedBox(height: 16),
                Reveal(index: 3, child: Text(a.itemDesc(it), style: TextStyle(fontSize: 15.5, height: 1.7, color: Colors.grey.shade600))),
                if (it.sizes) ...[
                  const SizedBox(height: 22),
                  Text(a.t('size'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                  const SizedBox(height: 10),
                  Row(children: [
                    for (var k = 0; k < 3; k++)
                      Expanded(
                        child: Pop(
                          onTap: () => setState(() => _size = k),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _size == k ? kRed : Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: _size == k ? kRed : Colors.grey.withOpacity(0.3)),
                            ),
                            child: Column(children: [
                              Text(a.t(sizes[k]), style: TextStyle(fontWeight: FontWeight.w800, color: _size == k ? Colors.white : null)),
                              Text(a.price((it.price * (k == 0 ? 0.8 : k == 2 ? 1.3 : 1.0))), style: TextStyle(fontSize: 12, color: _size == k ? Colors.white70 : Colors.grey)),
                            ]),
                          ),
                        ),
                      ),
                  ]),
                ],
                const SizedBox(height: 22),
                Text(a.t('extras'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 6),
                for (final k in kExtrasIds)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: kRed,
                    value: _ex.contains(k),
                    onChanged: (v) => setState(() => v! ? _ex.add(k) : _ex.remove(k)),
                    title: Text(a.ar ? kExtras[k]![0] as String : kExtras[k]![1] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                    secondary: Text((kExtras[k]![2] as int) == 0 ? '' : '+${a.price(kExtras[k]![2] as int)}', style: const TextStyle(color: kRed, fontWeight: FontWeight.w800)),
                  ),
                const SizedBox(height: 12),
                TextField(controller: _note, maxLines: 2, decoration: InputDecoration(hintText: a.t('note'), prefixIcon: const Icon(Icons.edit_note_rounded))),
              ]),
            ),
          ),
        ]),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Pop(
                onTap: () => Navigator.of(context).pop(),
                child: Container(width: 42, height: 42, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: kInk)),
              ),
              const Spacer(),
              HeartBtn(it.id, size: 42),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(28)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 24)]),
            child: SafeArea(
              top: false,
              child: Row(children: [
                QtyStepper(qty: _qty, onChanged: (v) => setState(() => _qty = v.clamp(1, 20))),
                const SizedBox(width: 16),
                Expanded(
                  child: RedButton('${a.t('add')}  •  ${a.price(_unit * _qty)}', () {
                    a.addToCart(CartLine(it.id, it.sizes ? _size : 1, _ex.toList(), _note.text.trim(), _qty));
                    toast(context, a.t('added'));
                    Navigator.of(context).pop();
                  }),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData i;
  final String t;
  final Color c;
  const _Info(this.i, this.t, this.c);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(i, size: 17, color: c), const SizedBox(width: 5), Text(t, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: c))]),
      );
}

// ------------------------------------------------------------- Restaurant
class RestaurantPage extends StatelessWidget {
  final Restaurant r;
  const RestaurantPage(this.r, {super.key});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final items = kItems.where((i) => i.rest == r.id).toList();
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 250,
          pinned: true,
          backgroundColor: r.color,
          foregroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(a.restName(r), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
            background: Stack(fit: StackFit.expand, children: [
              Hero(tag: 'rest_${r.id}', child: RestImg(r, radius: 0)),
              DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, r.color.withOpacity(0.9)]))),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.ar ? r.tagAr : r.tagEn, style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
              const SizedBox(height: 12),
              Wrap(spacing: 10, runSpacing: 8, children: [
                _Info(Icons.star_rounded, a.digits(r.rating), kAmber),
                _Info(Icons.timer_outlined, '${a.digits(r.mins)} ${a.t('min')}', kRed),
                _Info(Icons.delivery_dining, '${a.t('fee')}: ${a.price(r.fee)}', const Color(0xFFFF7A00)),
                _Info(Icons.circle, a.t('open_now'), kGreen),
              ]),
              const SizedBox(height: 16),
              if (r.dineIn)
                RedButton(a.t('book_table'), () => Navigator.of(context).push(fadeSlide(BookingPage(initialRest: r.id, standalone: true))), icon: Icons.event_seat_rounded)
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.grey.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [const Icon(Icons.delivery_dining), const SizedBox(width: 8), Text(a.t('delivery_only'), style: const TextStyle(fontWeight: FontWeight.w700))]),
                ),
              SectionTitleInline(a.t('menu')),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.78),
            delegate: SliverChildBuilderDelegate((c, i) => Reveal(index: i, child: ItemCard(items[i], tag: 'r')), childCount: items.length),
          ),
        ),
      ]),
    );
  }
}

class SectionTitleInline extends StatelessWidget {
  final String t;
  const SectionTitleInline(this.t, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Row(children: [
          Container(width: 5, height: 22, decoration: BoxDecoration(color: kRed, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 10),
          Text(t, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ]),
      );
}
