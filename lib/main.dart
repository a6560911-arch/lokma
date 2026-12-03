import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'data.dart';
import 'state.dart';
import 'widgets.dart';
import 'screens_browse.dart';
import 'screens_order.dart';

final String kStart = Uri.base.queryParameters['start'] ?? '';
final String kLang = Uri.base.queryParameters['lang'] ?? '';
final bool kDarkT = Uri.base.queryParameters['dark'] == '1';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LokmaApp());
}

class LokmaApp extends StatefulWidget {
  const LokmaApp({super.key});
  @override
  State<LokmaApp> createState() => _LokmaAppState();
}

class _LokmaAppState extends State<LokmaApp> {
  final AppState state = AppState();
  @override
  void initState() {
    super.initState();
    state.load();
  }

  ThemeData _theme(bool dark) {
    final base = ColorScheme.fromSeed(
        seedColor: kRed,
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: kRed,
        surface: dark ? const Color(0xFF241A1C) : Colors.white);
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Cairo',
      colorScheme: base,
      scaffoldBackgroundColor: dark ? const Color(0xFF150F10) : kCream,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(fontFamily: 'Cairo', fontSize: 19, fontWeight: FontWeight.w800, color: dark ? Colors.white : kInk),
        iconTheme: IconThemeData(color: dark ? Colors.white : kInk),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF241A1C) : Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.grey.withOpacity(0.25))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: kRed, width: 1.6)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Lokma',
            theme: _theme(false),
            darkTheme: _theme(true),
            themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
            locale: Locale(state.ar ? 'ar' : 'en'),
            localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
            supportedLocales: const [Locale('ar'), Locale('en')],
            builder: (c, child) => Directionality(
              textDirection: state.ar ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: const Splash(),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- Splash
class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with TickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  late final AnimationController _f =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3000), _go);
  }

  void _go() {
    if (_gone || !mounted) return;
    final a = Scope.of(context);
    if (!a.loaded) {
      Future.delayed(const Duration(milliseconds: 200), _go);
      return;
    }
    _gone = true;
    if (kStart.isNotEmpty) {
      a.onboarded = true;
      if (kLang == 'en') a.ar = false;
      if (kDarkT) a.dark = true;
      a.userName = 'Ahmed';
      a.addresses = ['Beni Suef, Nile Corniche 12'];
      if (a.cart.isEmpty) {
        a.cart.add(CartLine('koshary', 1, ['spicy'], '', 2));
        a.cart.add(CartLine('mixed_grill', 1, [], '', 1));
        a.cart.add(CartLine('mango_juice', 2, [], '', 2));
      }
      if (a.orders.isEmpty) a.orders.add(Order('LK7Q2', DateTime.now(), List.of(a.cart), 400, 20, 0, 420, a.addresses.first, 'cash'));
      if (a.reservations.isEmpty) a.reservations.add(Reservation('BX9M4', 'r_grill', DateTime.now(), '20:00', 4, 'family'));
      final tabs = {'home': 0, 'explore': 1, 'booking': 2, 'orders': 3, 'profile': 4};
      final n = Navigator.of(context);
      n.pushReplacement(fadeSlide(Shell(initial: tabs[kStart] ?? 0)));
      a.change();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (kStart == 'item') n.push(fadeSlide(ItemPage(itemOf('kunafa'), '')));
        if (kStart == 'item2') n.push(fadeSlide(ItemPage(itemOf('mixed_grill'), '')));
        if (kStart == 'rest') n.push(fadeSlide(RestaurantPage(restOf('r_beit'))));
        if (kStart == 'cart') n.push(fadeSlide(const CartPage()));
        if (kStart == 'checkout') n.push(fadeSlide(const CheckoutPage()));
        if (kStart == 'ticket') n.push(fadeSlide(TicketPage(a.reservations.first, celebrate: true)));
        if (kStart == 'track') n.push(fadeSlide(TrackPage(a.orders.first)));
        if (kStart == 'success') n.push(fadeSlide(SuccessPage(a.orders.first)));
      });
      return;
    }
    Navigator.of(context).pushReplacement(fadeSlide(a.onboarded ? const Shell() : const Onboarding()));
  }

  @override
  void dispose() {
    _c.dispose();
    _f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      backgroundColor: kRed,
      body: Stack(children: [
        AnimatedBuilder(
          animation: _f,
          builder: (_, __) => CustomPaint(size: Size.infinite, painter: _FloatFood(_f.value)),
        ),
        Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final s = Curves.elasticOut.transform((_c.value / 0.5).clamp(0, 1));
              final txt = Curves.easeOut.transform(((_c.value - 0.45) / 0.4).clamp(0, 1));
              return Column(mainAxisSize: MainAxisSize.min, children: [
                Transform.rotate(
                  angle: (1 - s) * -0.8,
                  child: Transform.scale(
                    scale: s,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(48),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 40, offset: const Offset(0, 16))],
                      ),
                      alignment: Alignment.center,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Text('🍽️', style: TextStyle(fontSize: 56)),
                        Text(a.ar ? 'لقمة' : 'lokma',
                            style: TextStyle(color: kRed, fontSize: 34, fontWeight: FontWeight.w900, height: 1, fontStyle: a.ar ? FontStyle.normal : FontStyle.italic)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Opacity(
                  opacity: txt,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - txt)),
                    child: Text(a.t('tagline'),
                        style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700)),
                  ),
                ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class _FloatFood extends CustomPainter {
  final double t;
  _FloatFood(this.t);
  static const e = ['🍔', '🍕', '🍗', '🥤', '🍰', '🍢', '🥘', '🍟', '🧆', '🍋', '☕', '🌯'];
  @override
  void paint(Canvas canvas, Size s) {
    for (var i = 0; i < e.length; i++) {
      final r = Random(i * 13 + 1);
      final x = r.nextDouble() * s.width;
      final speed = 0.5 + r.nextDouble();
      final y = s.height - (((t * speed) + r.nextDouble()) % 1.0) * (s.height + 80) + 20;
      final tp = TextPainter(
        text: TextSpan(text: e[i], style: TextStyle(fontSize: 26 + r.nextDouble() * 20, color: Colors.white.withOpacity(0.35))),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(x + sin(t * 6.28 * speed + i) * 14, y);
      canvas.rotate(sin(t * 6.28 + i) * 0.3);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _FloatFood o) => true;
}

// ----------------------------------------------------------- Onboarding
class Onboarding extends StatefulWidget {
  const Onboarding({super.key});
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final _pc = PageController();
  int _i = 0;
  static const _em = [
    ['🍔', '🍗', '🍕', '🥘'],
    ['🛵', '📦', '🔥', '😋'],
    ['🍽️', '📅', '👨‍👩‍👧', '⭐'],
  ];

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final tt = ['ob1t', 'ob2t', 'ob3t'];
    final dd = ['ob1d', 'ob2d', 'ob3d'];
    final colors = [kRed, const Color(0xFFFF7A00), const Color(0xFF00897B)];
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [colors[_i].withOpacity(0.18), Theme.of(context).scaffoldBackgroundColor]),
        ),
        child: SafeArea(
          child: Column(children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Pop(
                    onTap: () => a.setLang(!a.ar),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(border: Border.all(color: kRed), borderRadius: BorderRadius.circular(20)),
                      child: Text(a.ar ? 'English' : 'عربي', style: const TextStyle(color: kRed, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(onPressed: () => _finish(context), child: Text(a.t('skip'))),
                ]),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: 3,
                onPageChanged: (v) => setState(() => _i = v),
                itemBuilder: (c, p) => _Slide(key: ValueKey('$p${a.ar}'), emojis: _em[p], color: colors[p], title: a.t(tt[p]), desc: a.t(dd[p])),
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var k = 0; k < 3; k++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.all(4),
                  width: _i == k ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(color: _i == k ? kRed : Colors.grey.withOpacity(0.4), borderRadius: BorderRadius.circular(4)),
                ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: RedButton(_i == 2 ? a.t('start') : a.t('next'), () {
                if (_i == 2) {
                  _finish(context);
                } else {
                  _pc.nextPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
                }
              }),
            ),
          ]),
        ),
      ),
    );
  }

  void _finish(BuildContext c) {
    Navigator.of(c).pushReplacement(fadeSlide(const Login()));
  }
}

class _Slide extends StatefulWidget {
  final List<String> emojis;
  final Color color;
  final String title, desc;
  const _Slide({super.key, required this.emojis, required this.color, required this.title, required this.desc});
  @override
  State<_Slide> createState() => _SlideState();
}

class _SlideState extends State<_Slide> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(
          height: 280,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => Stack(alignment: Alignment.center, children: [
              Container(
                width: 230 + sin(_c.value * 6.28) * 10,
                height: 230 + sin(_c.value * 6.28) * 10,
                decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withOpacity(0.15)),
              ),
              Container(width: 170, height: 170, decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withOpacity(0.25))),
              Text(widget.emojis[0], style: const TextStyle(fontSize: 96)),
              for (var k = 1; k < 4; k++)
                Transform.translate(
                  offset: Offset(cos(_c.value * 6.28 + k * 2.1) * 110, sin(_c.value * 6.28 + k * 2.1) * 100),
                  child: Text(widget.emojis[k], style: TextStyle(fontSize: 38.0 + k * 4)),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        Reveal(child: Text(widget.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, height: 1.3))),
        const SizedBox(height: 12),
        Reveal(index: 2, child: Text(widget.desc, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey.shade600, height: 1.6))),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Login
class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _n = TextEditingController(), _p = TextEditingController();
  String? _err;
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 20),
            const Reveal(child: LokmaLogo(size: 84)),
            const SizedBox(height: 28),
            Reveal(index: 1, child: Text(a.t('welcome'), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900))),
            Reveal(index: 2, child: Text(a.t('login_sub'), style: TextStyle(fontSize: 16, color: Colors.grey.shade600))),
            const SizedBox(height: 28),
            Reveal(index: 3, child: TextField(controller: _n, decoration: InputDecoration(labelText: a.t('name'), prefixIcon: const Icon(Icons.person_outline), errorText: _err))),
            const SizedBox(height: 14),
            Reveal(index: 4, child: TextField(controller: _p, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: a.t('phone'), prefixIcon: const Icon(Icons.phone_outlined)))),
            const SizedBox(height: 26),
            Reveal(
              index: 5,
              child: RedButton(a.t('continue'), () {
                if (_n.text.trim().isEmpty) {
                  setState(() => _err = a.t('need_name'));
                  return;
                }
                a.finishOnboarding(_n.text, _p.text);
                Navigator.of(context).pushReplacement(fadeSlide(const Shell()));
              }),
            ),
            const SizedBox(height: 10),
            Reveal(
              index: 6,
              child: Center(
                child: TextButton(
                  onPressed: () {
                    a.finishOnboarding(a.ar ? 'ضيف' : 'Guest', '');
                    Navigator.of(context).pushReplacement(fadeSlide(const Shell()));
                  },
                  child: Text(a.t('guest'), style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Shell
class Shell extends StatefulWidget {
  final int initial;
  const Shell({super.key, this.initial = 0});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int _i = widget.initial;
  void go(int i) => setState(() => _i = i);

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final pages = [
      HomePage(onTab: go),
      const ExplorePage(),
      const BookingPage(),
      const OrdersPage(),
      const ProfilePage(),
    ];
    final icons = [Icons.home_rounded, Icons.search_rounded, Icons.event_seat_rounded, Icons.receipt_long_rounded, Icons.person_rounded];
    final labels = ['home', 'explore', 'book', 'orders', 'profile'];
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (c, an) => FadeTransition(
          opacity: an,
          child: SlideTransition(position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(an), child: c),
        ),
        child: KeyedSubtree(key: ValueKey(_i), child: pages[_i]),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _CartFab(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 24, offset: const Offset(0, -6))],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 66,
            child: Row(children: [
              for (var k = 0; k < 5; k++) ...[
                if (k == 2) const SizedBox(width: 70),
                Expanded(child: _NavItem(icons[k], a.t(labels[k]), _i == k, () => go(k))),
              ]
            ]),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback tap;
  const _NavItem(this.icon, this.label, this.on, this.tap);
  @override
  Widget build(BuildContext context) {
    return Pop(
      onTap: tap,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          padding: EdgeInsets.symmetric(horizontal: on ? 16 : 8, vertical: 4),
          decoration: BoxDecoration(color: on ? kRed.withOpacity(0.14) : Colors.transparent, borderRadius: BorderRadius.circular(20)),
          child: AnimatedScale(scale: on ? 1.15 : 1, duration: const Duration(milliseconds: 300), child: Icon(icon, color: on ? kRed : Colors.grey, size: 26)),
        ),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, fontWeight: on ? FontWeight.w800 : FontWeight.w500, color: on ? kRed : Colors.grey)),
      ]),
    );
  }
}

class _CartFab extends StatefulWidget {
  @override
  State<_CartFab> createState() => _CartFabState();
}

class _CartFabState extends State<_CartFab> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  int _last = 0;
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    if (a.cartBump != _last) {
      _last = a.cartBump;
      _c.forward(from: 0);
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final s = 1 + 0.28 * sin(_c.value * pi) * (1 - _c.value * 0.3);
        return Transform.scale(scale: s, child: child);
      },
      child: Pop(
        onTap: () => Navigator.of(context).push(fadeSlide(const CartPage())),
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [kRedLight, kRed], begin: Alignment.topLeft, end: Alignment.bottomRight),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: kRed.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 30),
          ),
          if (a.cartCount > 0)
            PositionedDirectional(
              top: -4,
              end: -4,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: kInk, shape: BoxShape.circle),
                child: Text(a.digits(a.cartCount), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ),
        ]),
      ),
    );
  }
}
