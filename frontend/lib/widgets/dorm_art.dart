import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// The Git-Inside building: three floors of windows and a door. The windows
/// light up one after another. It is the same picture as the app logo.
class DormBuilding extends StatefulWidget {
  const DormBuilding({
    super.key,
    this.size = 104,
    this.bodyColor = brandDeep,
    this.idleColor = const Color(0x33FFFFFF),
    this.doorColor = const Color(0x4DFFFFFF),
    this.animate = true,
  });

  /// Width of the building. The height is a little more than the width.
  final double size;

  /// Colour of the walls. Use a lighter brown on a dark background.
  final Color bodyColor;

  /// Colour of the windows that are switched off.
  final Color idleColor;

  /// Colour of the door.
  final Color doorColor;

  /// False draws the building still, with a fixed pattern of lit windows
  /// (this is the logo). True lights the windows up one after another.
  final bool animate;

  @override
  State<DormBuilding> createState() => _DormBuildingState();
}

class _DormBuildingState extends State<DormBuilding>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.animate || MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.4;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size * 1.1,
      child: CustomPaint(
        painter: _BuildingPainter(
          _controller,
          bodyColor: widget.bodyColor,
          idleColor: widget.idleColor,
          doorColor: widget.doorColor,
          still: !widget.animate,
        ),
      ),
    );
  }
}

class _BuildingPainter extends CustomPainter {
  _BuildingPainter(
    this.animation, {
    required this.bodyColor,
    required this.idleColor,
    required this.doorColor,
    required this.still,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Color bodyColor;
  final Color idleColor;
  final Color doorColor;
  final bool still;

  /// Lit windows of the logo, row by row.
  static const List<List<bool>> _logoPattern = [
    [true, true, true],
    [true, false, true],
    [false, true, false],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 120 by 132 grid, then scaled to the real size.
    final s = size.width / 120;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(6 * s, 12 * s, 108 * s, 120 * s),
        Radius.circular(14 * s),
      ),
      Paint()..color = bodyColor,
    );
    const xs = [26.0, 50.0, 74.0];
    const ys = [30.0, 52.0, 74.0];
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 3; c++) {
        final i = r * 3 + c;
        final wave = 0.5 + 0.5 * math.sin(2 * math.pi * (animation.value - i / 9));
        final lit = still ? (_logoPattern[r][c] ? 1.0 : 0.0) : wave * wave * wave;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(xs[c] * s, ys[r] * s, 20 * s, 14 * s),
          Radius.circular(4 * s),
        );
        if (lit > 0.25) {
          canvas.drawRRect(
            rect.inflate(2 * s),
            Paint()
              ..color = lampAmber.withValues(alpha: lit * 0.45)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 * s),
          );
        }
        canvas.drawRRect(
          rect,
          Paint()..color = Color.lerp(idleColor, lampAmber, lit)!,
        );
      }
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(50 * s, 102 * s, 20 * s, 30 * s),
        Radius.circular(4 * s),
      ),
      Paint()..color = doorColor,
    );
  }

  @override
  bool shouldRepaint(covariant _BuildingPainter oldDelegate) =>
      oldDelegate.animation != animation ||
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.idleColor != idleColor ||
      oldDelegate.doorColor != doorColor ||
      oldDelegate.still != still;
}

/// A row of dorm buildings in the evening. Most windows are dark, some are
/// lit, and a few switch on and off slowly. It sits at the bottom of a
/// dark gradient (the page header, the login panel, the side menu).
class DormSkyline extends StatefulWidget {
  const DormSkyline({super.key, this.tone = Colors.white});

  /// Colour of the buildings. They are drawn very light, so white is fine.
  final Color tone;

  @override
  State<DormSkyline> createState() => _DormSkylineState();
}

class _DormSkylineState extends State<DormSkyline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.35;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _SkylinePainter(_controller, widget.tone),
      ),
    );
  }
}

class _SkylinePainter extends CustomPainter {
  _SkylinePainter(this.animation, this.tone) : super(repaint: animation);

  final Animation<double> animation;
  final Color tone;

  /// Each building: left edge, width and height, as fractions of the area.
  static const List<List<double>> _layout = [
    [0.00, 0.13, 0.46],
    [0.11, 0.15, 0.70],
    [0.25, 0.12, 0.54],
    [0.37, 0.17, 0.92],
    [0.53, 0.13, 0.60],
    [0.65, 0.16, 0.78],
    [0.80, 0.12, 0.52],
    [0.90, 0.10, 0.66],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const winW = 5.0;
    const winH = 7.0;
    const gapX = 6.0;
    const gapY = 8.0;
    for (var b = 0; b < _layout.length; b++) {
      final x = _layout[b][0] * w;
      final bw = _layout[b][1] * w;
      final bh = _layout[b][2] * h;
      final top = h - bh;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, top, bw, bh),
          topLeft: const Radius.circular(5),
          topRight: const Radius.circular(5),
        ),
        Paint()..color = tone.withValues(alpha: 0.07 + 0.02 * (b % 3)),
      );
      final cols = ((bw - 8) / (winW + gapX)).floor();
      final rows = ((bh - 16) / (winH + gapY)).floor();
      if (cols < 1 || rows < 1) continue;
      final left = x + (bw - (cols * winW + (cols - 1) * gapX)) / 2;
      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols; c++) {
          final k = (b * 31 + r * 17 + c * 7) % 11;
          double alpha;
          Color color;
          if (k < 3) {
            color = lampAmber;
            alpha = 0.9;
          } else if (k == 3) {
            final phase = b * 0.13 + r * 0.07 + c * 0.11;
            color = lampAmber;
            alpha = 0.12 + 0.78 * (0.5 + 0.5 * math.sin(2 * math.pi * (animation.value + phase)));
          } else {
            color = tone;
            alpha = 0.10;
          }
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(
              left + c * (winW + gapX),
              top + 10 + r * (winH + gapY),
              winW,
              winH,
            ),
            const Radius.circular(1.5),
          );
          if (color == lampAmber && alpha > 0.5) {
            canvas.drawRRect(
              rect.inflate(1.5),
              Paint()
                ..color = lampAmber.withValues(alpha: alpha * 0.35)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
            );
          }
          canvas.drawRRect(rect, Paint()..color = color.withValues(alpha: alpha));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SkylinePainter oldDelegate) =>
      oldDelegate.animation != animation || oldDelegate.tone != tone;
}

/// The Git-Inside logo: an ivory tile with the dorm building inside it, dark
/// brown walls and a few lit gold windows. It is drawn in code (no image file),
/// so it is sharp at any size.
class LogoTile extends StatelessWidget {
  const LogoTile({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF3E6D3),
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(color: const Color(0x293B2217)),
      ),
      child: DormBuilding(
        size: size * 0.66,
        animate: false,
        bodyColor: brandDeep,
        idleColor: const Color(0xFF7A5646),
        doorColor: lampAmber,
      ),
    );
  }
}
