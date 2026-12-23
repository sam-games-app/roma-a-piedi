import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'data.dart';

/// Schema del percorso (non in scala), disegnato dalle coordinate delle tappe.
class RouteMap extends StatelessWidget {
  final Day day;
  const RouteMap({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1.45,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CustomPaint(
          painter: _RoutePainter(
            day: day,
            bg: cs.surfaceContainerHighest,
            line: cs.primary,
            ink: cs.onSurface,
            onPrimary: cs.onPrimary,
            halo: cs.surfaceContainerHighest,
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final Day day;
  final Color bg, line, ink, onPrimary, halo;
  _RoutePainter({
    required this.day,
    required this.bg,
    required this.line,
    required this.ink,
    required this.onPrimary,
    required this.halo,
  });

  String _short(String n) => n
      .replaceAll("Metro ", "")
      .replaceAll("Basilica di ", "")
      .replaceAll("Piazza di ", "P.za ")
      .replaceAll("Piazza del ", "P.za ")
      .replaceAll("Santa Maria in ", "S. Maria in ")
      .replaceAll("Via dei ", "")
      .replaceAll("Ritorno a ", "↩ ");

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    final stops = day.stops;
    final c = math.cos(41.9 * math.pi / 180);
    final xs = stops.map((s) => s.lng * c).toList();
    final ys = stops.map((s) => -s.lat).toList();
    final x0 = xs.reduce(math.min), x1 = xs.reduce(math.max);
    final y0 = ys.reduce(math.min), y1 = ys.reduce(math.max);
    const pad = 38.0;
    final sc = math.min((size.width - 2 * pad) / math.max(x1 - x0, 1e-6),
        (size.height - 2 * pad) / math.max(y1 - y0, 1e-6));
    final ox = (size.width - sc * (x1 - x0)) / 2;
    final oy = (size.height - sc * (y1 - y0)) / 2;
    final pts = List<Offset>.generate(stops.length,
        (i) => Offset(ox + (xs[i] - x0) * sc, oy + (ys[i] - y0) * sc));

    final path = Path();
    var first = true;
    for (var i = 0; i < stops.length; i++) {
      if (stops[i].kind == "metro") continue;
      if (first) {
        path.moveTo(pts[i].dx, pts[i].dy);
        first = false;
      } else {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);

    var n = 0;
    for (var i = 0; i < stops.length; i++) {
      final s = stops[i];
      final isM = s.kind == "metro", isS = s.kind == "start";
      if (!isM && !isS) n++;
      final fill = isM
          ? const Color(0xFFC0392B)
          : isS
              ? ink
              : line;
      canvas.drawCircle(pts[i], 12, Paint()..color = halo);
      canvas.drawCircle(pts[i], 10.5, Paint()..color = fill);
      final label = isM ? "M" : (isS ? "●" : "$n");
      _text(canvas, label, pts[i], 12, isS ? bg : Colors.white, true,
          center: true);
      final up = i % 2 == 0;
      final ly = up ? pts[i].dy - 24 : pts[i].dy + 14;
      _label(canvas, _short(s.name), Offset(pts[i].dx, ly), size.width);
    }
  }

  void _label(Canvas canvas, String t, Offset at, double maxW) {
    final tp = TextPainter(
      text: TextSpan(
          text: t,
          style: TextStyle(
              color: ink, fontSize: 11.5, fontWeight: FontWeight.w600)),
      textDirection: TextDirection.ltr,
    )..layout();
    var dx = at.dx - tp.width / 2;
    dx = dx.clamp(4.0, maxW - tp.width - 4).toDouble();
    final halo = TextPainter(
      text: TextSpan(
          text: t,
          style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3.5
                ..color = bg)),
      textDirection: TextDirection.ltr,
    )..layout();
    halo.paint(canvas, Offset(dx, at.dy));
    tp.paint(canvas, Offset(dx, at.dy));
  }

  void _text(Canvas canvas, String t, Offset c, double size, Color color,
      bool bold,
      {bool center = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: t,
          style: TextStyle(
              color: color,
              fontSize: size,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center ? c - Offset(tp.width / 2, tp.height / 2) : c);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) => old.day != day;
}
