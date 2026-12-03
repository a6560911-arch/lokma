import 'dart:math';
import 'package:flutter/material.dart';
import 'data.dart';
import 'state.dart';

Route<T> fadeSlide<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(c),
            child: child,
          ),
        );
      },
    );

/// Press feedback: scales down on touch, springs back.
class Pop extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const Pop({super.key, required this.child, this.onTap});
  @override
  State<Pop> createState() => _PopState();
}

class _PopState extends State<Pop> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.93 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fade + slide + scale in, with a delay (for staggered lists).
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  final Offset from;
  const Reveal({super.key, required this.child, this.index = 0, this.from = const Offset(0, 0.15)});
  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 60 * min(widget.index, 12)), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
    return FadeTransition(
      opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween(begin: widget.from, end: Offset.zero).animate(a),
        child: widget.child,
      ),
    );
  }
}

/// Food photo with fade-in, or a colorful emoji tile when no photo exists.
class FoodImg extends StatelessWidget {
  final Item item;
  final double? w, h;
  final double radius;
  const FoodImg(this.item, {super.key, this.w, this.h, this.radius = 20});
  @override
  Widget build(BuildContext context) {
    final r = restOf(item.rest).color;
    Widget fallback() => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [r.withOpacity(0.25), r.withOpacity(0.75)]),
          ),
          alignment: Alignment.center,
          child: LayoutBuilder(builder: (c, cons) {
            final s = (min(cons.maxWidth.isFinite ? cons.maxWidth : 120, cons.maxHeight.isFinite ? cons.maxHeight : 120)) * 0.5;
            return Text(item.emoji, style: TextStyle(fontSize: s.clamp(24, 90).toDouble()));
          }),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: item.hasPhoto
          ? Image.asset('assets/food/${item.id}.jpg',
              width: w,
              height: h,
              fit: BoxFit.cover,
              frameBuilder: (c, child, frame, sync) => AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 500),
                  child: child),
              errorBuilder: (_, __, ___) => fallback())
          : fallback(),
    );
  }
}

class RestImg extends StatelessWidget {
  final Restaurant r;
  final double? w, h;
  final double radius;
  const RestImg(this.r, {super.key, this.w, this.h, this.radius = 20});
  @override
  Widget build(BuildContext context) {
    final it = kItems.firstWhere((i) => i.id == r.hero, orElse: () => kItems.first);
    return FoodImg(it, w: w, h: h, radius: radius);
  }
}

class QtyStepper extends StatelessWidget {
  final int qty;
  final ValueChanged<int> onChanged;
  final bool compact;
  const QtyStepper({super.key, required this.qty, required this.onChanged, this.compact = false});
  @override
  Widget build(BuildContext context) {
    final s = compact ? 30.0 : 40.0;
    Widget btn(IconData i, VoidCallback f, bool filled) => Pop(
          onTap: f,
          child: Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              color: filled ? kRed : kRed.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(i, size: s * 0.55, color: filled ? Colors.white : kRed),
          ),
        );
    final a = Scope.of(context);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      btn(Icons.remove, () => onChanged(qty - 1), false),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (c, an) => ScaleTransition(scale: an, child: c),
        child: SizedBox(
          key: ValueKey(qty),
          width: compact ? 30 : 42,
          child: Text(a.digits(qty),
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: compact ? 15 : 18)),
        ),
      ),
      btn(Icons.add, () => onChanged(qty + 1), true),
    ]);
  }
}

class Chip2 extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? emoji;
  const Chip2(this.label, this.selected, this.onTap, {super.key, this.emoji});
  @override
  Widget build(BuildContext context) {
    return Pop(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? kRed : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: selected ? kRed : Colors.grey.withOpacity(0.3)),
          boxShadow: selected
              ? [BoxShadow(color: kRed.withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 5))]
              : [],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (emoji != null) Text('$emoji ', style: const TextStyle(fontSize: 16)),
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : null)),
        ]),
      ),
    );
  }
}

class RedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  const RedButton(this.label, this.onTap, {super.key, this.icon});
  @override
  Widget build(BuildContext context) {
    return Pop(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: onTap == null
              ? null
              : const LinearGradient(colors: [kRedLight, kRed], begin: Alignment.topLeft, end: Alignment.bottomRight),
          color: onTap == null ? Colors.grey : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow: onTap == null
              ? []
              : [BoxShadow(color: kRed.withOpacity(0.4), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[Icon(icon, color: Colors.white), const SizedBox(width: 8)],
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }
}

class HeartBtn extends StatelessWidget {
  final String id;
  final double size;
  const HeartBtn(this.id, {super.key, this.size = 36});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    final on = a.favs.contains(id);
    return Pop(
      onTap: () => a.toggleFav(id),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.92), shape: BoxShape.circle, boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 8),
        ]),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (c, an) => ScaleTransition(scale: CurvedAnimation(parent: an, curve: Curves.elasticOut), child: c),
          child: Icon(on ? Icons.favorite : Icons.favorite_border,
              key: ValueKey(on), color: kRed, size: size * 0.55),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final VoidCallback? onAll;
  const SectionTitle(this.text, {super.key, this.onAll});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(children: [
        Container(width: 5, height: 22, decoration: BoxDecoration(color: kRed, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
        if (onAll != null)
          Pop(onTap: onAll, child: Text(a.t('see_all'), style: const TextStyle(color: kRed, fontWeight: FontWeight.w700))),
      ]),
    );
  }
}

/// Pseudo QR code painted from a string hash (demo ticket).
class QrPainter extends CustomPainter {
  final String data;
  QrPainter(this.data);
  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final cell = size.width / n;
    final rnd = Random(data.hashCode);
    final p = Paint()..color = kInk;
    bool finder(int x, int y) =>
        (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (finder(x, y)) continue;
        if (rnd.nextBool()) {
          canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromLTWH(x * cell, y * cell, cell, cell).deflate(0.5), Radius.circular(cell * 0.25)), p);
        }
      }
    }
    void eye(int ox, int oy) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(ox * cell, oy * cell, 7 * cell, 7 * cell), Radius.circular(cell)), p);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH((ox + 1) * cell, (oy + 1) * cell, 5 * cell, 5 * cell), Radius.circular(cell * 0.7)),
          Paint()..color = Colors.white);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH((ox + 2) * cell, (oy + 2) * cell, 3 * cell, 3 * cell), Radius.circular(cell * 0.5)), Paint()..color = kRed);
    }

    eye(0, 0);
    eye(n - 7, 0);
    eye(0, n - 7);
  }

  @override
  bool shouldRepaint(covariant QrPainter old) => old.data != data;
}

/// Confetti burst.
class Confetti extends StatefulWidget {
  const Confetti({super.key});
  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  final _r = Random(7);
  late final List<List<double>> _p = List.generate(70, (i) => [_r.nextDouble(), _r.nextDouble() * 0.6, _r.nextDouble() * 2 - 1, _r.nextDouble() * 6.28, _r.nextDouble()]);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(painter: _CP(_c.value, _p), size: Size.infinite),
        ),
      );
}

class _CP extends CustomPainter {
  final double t;
  final List<List<double>> p;
  _CP(this.t, this.p);
  static const cols = [kRed, kAmber, kGreen, Color(0xFF29B6F6), kRedLight, Colors.white];
  @override
  void paint(Canvas canvas, Size s) {
    for (var i = 0; i < p.length; i++) {
      final q = p[i];
      final x = s.width * (0.5 + (q[0] - 0.5) * 0.4) + q[2] * s.width * 0.5 * t;
      final y = s.height * 0.35 + (q[1] * 0.5 - 0.3) * s.height * (1 - t) * 0.0 + (t * t * 500) * (0.4 + q[4]) - sin(t * pi) * 260 * (0.4 + q[1]);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(q[3] + t * 10 * q[2]);
      canvas.drawRect(const Rect.fromLTWH(-4, -2, 8, 4),
          Paint()..color = cols[i % cols.length].withOpacity((1 - t).clamp(0, 1)));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CP o) => o.t != t;
}

/// Animated draw-in checkmark inside a circle.
class CheckBurst extends StatefulWidget {
  final double size;
  const CheckBurst({super.key, this.size = 120});
  @override
  State<CheckBurst> createState() => _CheckBurstState();
}

class _CheckBurstState extends State<CheckBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(size: Size.square(widget.size), painter: _CheckP(_c.value)),
      );
}

class _CheckP extends CustomPainter {
  final double t;
  _CheckP(this.t);
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2;
    final e = Curves.elasticOut.transform((t / 0.55).clamp(0, 1));
    canvas.drawCircle(c, r * e, Paint()..color = kGreen);
    canvas.drawCircle(c, r * (1 + 0.25 * t), Paint()..color = kGreen.withOpacity((0.35 * (1 - t)).clamp(0, 1))..style = PaintingStyle.stroke..strokeWidth = 6);
    final k = ((t - 0.4) / 0.5).clamp(0, 1).toDouble();
    final a = Offset(c.dx - r * 0.42, c.dy + r * 0.02);
    final b = Offset(c.dx - r * 0.1, c.dy + r * 0.34);
    final d = Offset(c.dx + r * 0.46, c.dy - r * 0.3);
    final path = Path()..moveTo(a.dx, a.dy);
    if (k <= 0.4) {
      path.lineTo(a.dx + (b.dx - a.dx) * k / 0.4, a.dy + (b.dy - a.dy) * k / 0.4);
    } else {
      final m = (k - 0.4) / 0.6;
      path.lineTo(b.dx, b.dy);
      path.lineTo(b.dx + (d.dx - b.dx) * m, b.dy + (d.dy - b.dy) * m);
    }
    canvas.drawPath(path, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = r * 0.14..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _CheckP o) => o.t != t;
}

/// Wordmark logo: "lokma" / "لقمة" on a red badge, with a gentle float.
class LokmaLogo extends StatelessWidget {
  final double size;
  final bool light;
  const LokmaLogo({super.key, this.size = 90, this.light = false});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kRedLight, kRed], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [BoxShadow(color: kRed.withOpacity(0.45), blurRadius: size * 0.3, offset: Offset(0, size * 0.1))],
      ),
      alignment: Alignment.center,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('🍽️', style: TextStyle(fontSize: size * 0.34)),
        Text(a.ar ? 'لقمة' : 'lokma',
            style: TextStyle(color: Colors.white, fontSize: size * 0.24, fontWeight: FontWeight.w900, fontStyle: a.ar ? FontStyle.normal : FontStyle.italic, height: 1)),
      ]),
    );
  }
}

void toast(BuildContext context, String msg, {IconData icon = Icons.check_circle}) {
  final o = Overlay.of(context);
  late OverlayEntry e;
  e = OverlayEntry(builder: (_) => _Toast(msg, icon, () => e.remove()));
  o.insert(e);
}

class _Toast extends StatefulWidget {
  final String msg;
  final IconData icon;
  final VoidCallback done;
  const _Toast(this.msg, this.icon, this.done);
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  @override
  void initState() {
    super.initState();
    _c.forward();
    Future.delayed(const Duration(milliseconds: 1800), () async {
      if (!mounted) return;
      await _c.reverse();
      widget.done();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
    return Positioned(
      left: 24,
      right: 24,
      bottom: 110,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(a),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: kInk,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20)],
                ),
                child: Row(children: [
                  Icon(widget.icon, color: kGreen),
                  const SizedBox(width: 10),
                  Expanded(child: Text(widget.msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: kAmber.withOpacity(0.18), borderRadius: BorderRadius.circular(16), border: Border.all(color: kAmber.withOpacity(0.6))),
      child: Row(children: [
        const Icon(Icons.info_outline_rounded, color: Color(0xFFB77900), size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(a.t('demo_orders'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, height: 1.4))),
      ]),
    );
  }
}
