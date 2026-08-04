import 'package:flutter/material.dart';

/// Splash palette. [SplashColors.background] must stay in sync with
/// `@color/splash_background` (Android) and the LaunchScreen background
/// (iOS) so the native splash hands off without a colour flash.
class SplashColors {
  const SplashColors._();

  static const Color background = Color(0xFF0B1120);
  static const Color paper = Color(0xFFF8FAFC);
  static const Color flap = Color(0xFFCBD5E1);
  static const Color ink = Color(0xFF94A3B8);
  static const Color checkLight = Color(0xFF3B82F6);
  static const Color checkDark = Color(0xFF1D4ED8);
}

/// Normalised mark geometry, mirroring the icon generator so the splash and
/// the launcher icon are recognisably the same mark. All values are
/// fractions of the mark's bounding box; the document occupies the left
/// portion and the checkmark sweeps past its right edge.
class _Mark {
  const _Mark._();

  static const Rect doc = Rect.fromLTRB(0.0, 0.0, 0.738, 1.0);
  static const double fold = 0.24;    // of document width
  static const double radius = 0.075; // of document width

  static const List<Offset> check = [
    Offset(0.129, 0.550),
    Offset(0.434, 0.789),
    Offset(0.917, 0.267),
  ];
  static const double checkWidth = 0.150; // of mark box width

  /// Ruled "invoice lines" that write themselves in, then the total bar.
  /// (yCentre, widthFraction) as fractions of the document box.
  static const List<(double, double)> lines = [
    (0.20, 1.00),
    (0.32, 0.86),
    (0.44, 0.64),
  ];
  static const double totalBarY = 0.58;
  static const double totalBarW = 0.52;
  static const double lineHeight = 0.045; // of document height
}

/// Shows the animated Billify mark, then calls [onFinished].
///
/// Timeline: the document card eases in, three invoice lines write
/// left-to-right in a quick stagger, a highlighted total bar follows, and
/// the checkmark pops in with an elastic overshoot. The whole surface then
/// fades out to reveal whatever is behind it.
class BillifySplash extends StatefulWidget {
  const BillifySplash({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<BillifySplash> createState() => _BillifySplashState();
}

class _BillifySplashState extends State<BillifySplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _card;
  late final List<Animation<double>> _lines;
  late final Animation<double> _totalBar;
  late final Animation<double> _check;
  late final Animation<double> _fade;

  /// Every CurvedAnimation created below, so they can all be disposed.
  final List<CurvedAnimation> _curves = [];

  CurvedAnimation _segment(double begin, double end, Curve curve) {
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: curve),
    );
    _curves.add(animation);
    return animation;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _card = _segment(0.00, 0.18, Curves.easeOutCubic);
    // Staggered so the lines read as being written one after another.
    _lines = [
      for (var i = 0; i < _Mark.lines.length; i++)
        _segment(0.16 + i * 0.09, 0.34 + i * 0.09, Curves.easeOutCubic),
    ];
    _totalBar = _segment(0.43, 0.56, Curves.easeOutCubic);
    _check = _segment(0.58, 0.90, Curves.elasticOut);
    _fade = _segment(0.90, 1.00, Curves.easeIn);

    _controller.forward().whenComplete(() {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    for (final curve in _curves) {
      curve.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Opacity(
          opacity: 1.0 - _fade.value,
          child: ColoredBox(
            color: SplashColors.background,
            child: Center(
              child: CustomPaint(
                size: Size.square(
                  MediaQuery.sizeOf(context).shortestSide * 0.46,
                ),
                painter: _MarkPainter(
                  card: _card.value,
                  lines: [for (final a in _lines) a.value],
                  totalBar: _totalBar.value,
                  check: _check.value,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({
    required this.card,
    required this.lines,
    required this.totalBar,
    required this.check,
  });

  final double card;
  final List<double> lines;
  final double totalBar;
  final double check;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final doc = Rect.fromLTRB(
      _Mark.doc.left * s,
      _Mark.doc.top * s,
      _Mark.doc.right * s,
      _Mark.doc.bottom * s,
    );
    final radius = _Mark.radius * doc.width;
    final fold = _Mark.fold * doc.width;

    // -- Document card, easing up into place ------------------------------
    canvas.save();
    canvas.translate(doc.center.dx, doc.center.dy);
    canvas.scale(0.92 + 0.08 * card);
    canvas.translate(-doc.center.dx, -doc.center.dy);

    final path = _documentPath(doc, radius, fold);
    canvas.drawPath(
      path,
      Paint()..color = SplashColors.paper.withValues(alpha: card),
    );
    canvas.drawPath(
      Path()
        ..moveTo(doc.right - fold, doc.top)
        ..lineTo(doc.right, doc.top + fold)
        ..lineTo(doc.right - fold, doc.top + fold)
        ..close(),
      Paint()..color = SplashColors.flap.withValues(alpha: card),
    );

    // -- Invoice lines writing themselves in ------------------------------
    canvas.save();
    canvas.clipPath(path);

    final x0 = doc.left + 0.14 * doc.width;
    final x1 = doc.right - 0.14 * doc.width;
    final lineH = _Mark.lineHeight * doc.height;

    for (var i = 0; i < _Mark.lines.length; i++) {
      final (yFrac, wFrac) = _Mark.lines[i];
      _drawWritingLine(
        canvas,
        x0: x0,
        maxWidth: (x1 - x0) * wFrac,
        y: doc.top + yFrac * doc.height,
        height: lineH,
        progress: lines[i],
        color: SplashColors.ink,
      );
    }

    _drawWritingLine(
      canvas,
      x0: x0,
      maxWidth: (x1 - x0) * _Mark.totalBarW,
      y: doc.top + _Mark.totalBarY * doc.height,
      height: lineH * 1.25,
      progress: totalBar,
      color: SplashColors.checkLight,
    );

    canvas.restore();
    canvas.restore();

    // -- Checkmark popping in ---------------------------------------------
    if (check <= 0) return;

    final pts = [for (final p in _Mark.check) Offset(p.dx * s, p.dy * s)];
    final bounds = Rect.fromPoints(pts.first, pts.last).expandToInclude(
      Rect.fromCircle(center: pts[1], radius: 0.01 * s),
    );
    final pivot = bounds.center;

    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.scale(check.clamp(0.0, 1.35));
    canvas.translate(-pivot.dx, -pivot.dy);

    final checkPath = Path()
      ..moveTo(pts[0].dx, pts[0].dy)
      ..lineTo(pts[1].dx, pts[1].dy)
      ..lineTo(pts[2].dx, pts[2].dy);

    canvas.drawPath(
      checkPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _Mark.checkWidth * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          colors: [SplashColors.checkLight, SplashColors.checkDark],
        ).createShader(bounds),
    );
    canvas.restore();
  }

  /// A rounded rect that grows from `x0` to its full width as `progress`
  /// runs 0..1, so it reads as a stroke being written left to right.
  void _drawWritingLine(
    Canvas canvas, {
    required double x0,
    required double maxWidth,
    required double y,
    required double height,
    required double progress,
    required Color color,
  }) {
    if (progress <= 0) return;
    final w = maxWidth * progress;
    if (w <= 0.5) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x0, y, w, height),
        Radius.circular(height / 2),
      ),
      Paint()..color = color,
    );
  }

  Path _documentPath(Rect d, double r, double fold) {
    return Path()
      ..moveTo(d.left + r, d.top)
      ..lineTo(d.right - fold, d.top)
      ..lineTo(d.right, d.top + fold)
      ..lineTo(d.right, d.bottom - r)
      ..quadraticBezierTo(d.right, d.bottom, d.right - r, d.bottom)
      ..lineTo(d.left + r, d.bottom)
      ..quadraticBezierTo(d.left, d.bottom, d.left, d.bottom - r)
      ..lineTo(d.left, d.top + r)
      ..quadraticBezierTo(d.left, d.top, d.left + r, d.top)
      ..close();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.card != card ||
      old.totalBar != totalBar ||
      old.check != check ||
      !_listEquals(old.lines, lines);

  static bool _listEquals(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
