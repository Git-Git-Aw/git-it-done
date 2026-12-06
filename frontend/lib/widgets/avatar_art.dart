import 'package:flutter/material.dart';

/// A ready made avatar the person can pick instead of uploading a photo.
class PresetInfo {
  const PresetInfo(this.id, this.label);

  final String id;
  final String label;
}

/// The avatars to choose from: two female, two male and two professional.
const List<PresetInfo> presetAvatars = [
  PresetInfo('f1', 'Female, long hair'),
  PresetInfo('f2', 'Female, bun'),
  PresetInfo('m1', 'Male, short hair'),
  PresetInfo('m2', 'Male, beard'),
  PresetInfo('p1', 'Professional, side part'),
  PresetInfo('p2', 'Professional, glasses'),
];

/// Draws one of the [presetAvatars] as a round picture.
class PresetAvatar extends StatelessWidget {
  const PresetAvatar({super.key, required this.id, this.size = 48});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PresetPainter(_shapesFor(id))),
    );
  }
}

enum _Kind { circle, ellipse, path, stroke, ring }

/// One shape of an avatar, on a 100 by 100 grid.
class _Shape {
  const _Shape(
    this.kind,
    this.color, {
    this.nums = const <double>[],
    this.d = '',
    this.width = 0,
  });

  final _Kind kind;
  final int color;
  final List<double> nums;

  /// Path data: M x y, L x y, C x1 y1 x2 y2 x y, Z (all written as numbers
  /// separated by spaces).
  final String d;
  final double width;
}

class _PresetPainter extends CustomPainter {
  _PresetPainter(this.shapes);

  final List<_Shape> shapes;

  Path _parse(String data) {
    final t = data.split(' ').where((s) => s.isNotEmpty).toList();
    final path = Path();
    var i = 0;
    double n() => double.parse(t[i++]);
    while (i < t.length) {
      final command = t[i++];
      switch (command) {
        case 'M':
          {
            final x = n();
            final y = n();
            path.moveTo(x, y);
          }
        case 'L':
          {
            final x = n();
            final y = n();
            path.lineTo(x, y);
          }
        case 'C':
          {
            final x1 = n();
            final y1 = n();
            final x2 = n();
            final y2 = n();
            final x = n();
            final y = n();
            path.cubicTo(x1, y1, x2, y2, x, y);
          }
        case 'Z':
          path.close();
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.clipPath(Path()..addOval(const Rect.fromLTWH(0, 0, 100, 100)));
    for (final shape in shapes) {
      final paint = Paint()..color = Color(shape.color);
      switch (shape.kind) {
        case _Kind.circle:
          canvas.drawCircle(
            Offset(shape.nums[0], shape.nums[1]),
            shape.nums[2],
            paint,
          );
        case _Kind.ellipse:
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(shape.nums[0], shape.nums[1]),
              width: shape.nums[2] * 2,
              height: shape.nums[3] * 2,
            ),
            paint,
          );
        case _Kind.path:
          canvas.drawPath(_parse(shape.d), paint);
        case _Kind.stroke:
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = shape.width
            ..strokeCap = StrokeCap.round;
          canvas.drawPath(_parse(shape.d), paint);
        case _Kind.ring:
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = shape.width;
          canvas.drawCircle(
            Offset(shape.nums[0], shape.nums[1]),
            shape.nums[2],
            paint,
          );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PresetPainter oldDelegate) =>
      oldDelegate.shapes != shapes;
}

List<_Shape> _shapesFor(String id) {
  switch (id) {
      case 'f1':
        return _f1Shapes;
      case 'f2':
        return _f2Shapes;
      case 'm1':
        return _m1Shapes;
      case 'm2':
        return _m2Shapes;
      case 'p1':
        return _p1Shapes;
      case 'p2':
        return _p2Shapes;
    default:
      return _f1Shapes;
  }
}

const List<_Shape> _f1Shapes = [
  _Shape(_Kind.circle, 0xFFE9D8C0, nums: [50.0, 50.0, 50.0]),
  _Shape(_Kind.path, 0xFF3B2217, d: 'M 29 46 C 27 18 73 18 71 46 L 75 82 C 75 90 25 90 25 82 Z'),
  _Shape(_Kind.path, 0xFF8F4F33, d: 'M 10 100 C 10 80 28 70 50 70 C 72 70 90 80 90 100 Z'),
  _Shape(_Kind.path, 0xFFF2CBA9, d: 'M 43 56 L 57 56 L 58 74 C 54 78 46 78 42 74 Z'),
  _Shape(_Kind.ellipse, 0xFFF2CBA9, nums: [50.0, 44.0, 15.0, 17.5]),
  _Shape(_Kind.circle, 0xFFF2CBA9, nums: [35.0, 46.0, 3.0]),
  _Shape(_Kind.circle, 0xFFF2CBA9, nums: [65.0, 46.0, 3.0]),
  _Shape(_Kind.path, 0xFF3B2217, d: 'M 33 44 C 32 24 68 24 67 44 C 60 36 44 33 33 44 Z'),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [44.0, 45.0, 1.7]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [56.0, 45.0, 1.7]),
  _Shape(_Kind.stroke, 0xFF2B1B14, d: 'M 45 54 C 48 57.5 52 57.5 55 54', width: 1.6),
];

const List<_Shape> _f2Shapes = [
  _Shape(_Kind.circle, 0xFFD8B89A, nums: [50.0, 50.0, 50.0]),
  _Shape(_Kind.path, 0xFF3B2217, d: 'M 10 100 C 10 80 28 70 50 70 C 72 70 90 80 90 100 Z'),
  _Shape(_Kind.path, 0xFFB67A55, d: 'M 43 56 L 57 56 L 58 74 C 54 78 46 78 42 74 Z'),
  _Shape(_Kind.ellipse, 0xFFB67A55, nums: [50.0, 44.0, 15.0, 17.5]),
  _Shape(_Kind.circle, 0xFFB67A55, nums: [35.0, 46.0, 3.0]),
  _Shape(_Kind.circle, 0xFFB67A55, nums: [65.0, 46.0, 3.0]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [50.0, 21.0, 8.0]),
  _Shape(_Kind.path, 0xFF2B1B14, d: 'M 33 44 C 31 24 69 24 67 44 C 60 35 42 34 33 44 Z'),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [44.0, 45.0, 1.7]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [56.0, 45.0, 1.7]),
  _Shape(_Kind.stroke, 0xFF2B1B14, d: 'M 45 54 C 48 57.5 52 57.5 55 54', width: 1.6),
];

const List<_Shape> _m1Shapes = [
  _Shape(_Kind.circle, 0xFFCDB79A, nums: [50.0, 50.0, 50.0]),
  _Shape(_Kind.path, 0xFF5A3626, d: 'M 10 100 C 10 80 28 70 50 70 C 72 70 90 80 90 100 Z'),
  _Shape(_Kind.path, 0xFFDDA97F, d: 'M 43 56 L 57 56 L 58 74 C 54 78 46 78 42 74 Z'),
  _Shape(_Kind.ellipse, 0xFFDDA97F, nums: [50.0, 44.0, 15.0, 17.5]),
  _Shape(_Kind.circle, 0xFFDDA97F, nums: [35.0, 46.0, 3.0]),
  _Shape(_Kind.circle, 0xFFDDA97F, nums: [65.0, 46.0, 3.0]),
  _Shape(_Kind.path, 0xFF2B1B14, d: 'M 33 44 C 31 22 69 22 67 44 C 62 34 44 32 33 44 Z'),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [44.0, 45.0, 1.7]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [56.0, 45.0, 1.7]),
  _Shape(_Kind.stroke, 0xFF2B1B14, d: 'M 45 54 C 48 57.5 52 57.5 55 54', width: 1.6),
];

const List<_Shape> _m2Shapes = [
  _Shape(_Kind.circle, 0xFFE9D8C0, nums: [50.0, 50.0, 50.0]),
  _Shape(_Kind.path, 0xFF7C4B3A, d: 'M 10 100 C 10 80 28 70 50 70 C 72 70 90 80 90 100 Z'),
  _Shape(_Kind.path, 0xFF8A5A3E, d: 'M 43 56 L 57 56 L 58 74 C 54 78 46 78 42 74 Z'),
  _Shape(_Kind.ellipse, 0xFF8A5A3E, nums: [50.0, 44.0, 15.0, 17.5]),
  _Shape(_Kind.circle, 0xFF8A5A3E, nums: [35.0, 46.0, 3.0]),
  _Shape(_Kind.circle, 0xFF8A5A3E, nums: [65.0, 46.0, 3.0]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [38.0, 29.0, 7.0]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [46.0, 25.0, 7.0]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [54.0, 25.0, 7.0]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [62.0, 29.0, 7.0]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [33.0, 38.0, 7.0]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [67.0, 38.0, 7.0]),
  _Shape(_Kind.path, 0xFF2B1B14, d: 'M 36 50 C 37 70 63 70 64 50 C 60 58 40 58 36 50 Z'),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [44.0, 45.0, 1.7]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [56.0, 45.0, 1.7]),
  _Shape(_Kind.stroke, 0xFFF6F1EA, d: 'M 45 54 C 48 57.5 52 57.5 55 54', width: 1.6),
];

const List<_Shape> _p1Shapes = [
  _Shape(_Kind.circle, 0xFFB88A6C, nums: [50.0, 50.0, 50.0]),
  _Shape(_Kind.path, 0xFF3B2217, d: 'M 10 100 C 10 80 28 70 50 70 C 72 70 90 80 90 100 Z'),
  _Shape(_Kind.path, 0xFFF2CBA9, d: 'M 43 56 L 57 56 L 58 74 C 54 78 46 78 42 74 Z'),
  _Shape(_Kind.path, 0xFFF6F1EA, d: 'M 36 71 L 50 88 L 64 71 L 58 70 L 50 80 L 42 70 Z'),
  _Shape(_Kind.path, 0xFF8F4F33, d: 'M 50 80 L 53 86 L 50 100 L 47 86 Z'),
  _Shape(_Kind.path, 0xFF2B1B14, d: 'M 10 100 C 10 80 28 70 38 69 L 50 90 L 50 100 Z'),
  _Shape(_Kind.path, 0xFF2B1B14, d: 'M 90 100 C 90 80 72 70 62 69 L 50 90 L 50 100 Z'),
  _Shape(_Kind.path, 0xFFF6F1EA, d: 'M 36 71 L 50 88 L 64 71 L 58 70 L 50 80 L 42 70 Z'),
  _Shape(_Kind.path, 0xFF8F4F33, d: 'M 50 80 L 53 86 L 50 98 L 47 86 Z'),
  _Shape(_Kind.ellipse, 0xFFF2CBA9, nums: [50.0, 44.0, 15.0, 17.5]),
  _Shape(_Kind.circle, 0xFFF2CBA9, nums: [35.0, 46.0, 3.0]),
  _Shape(_Kind.circle, 0xFFF2CBA9, nums: [65.0, 46.0, 3.0]),
  _Shape(_Kind.path, 0xFF5A3626, d: 'M 33 45 C 30 22 70 20 67 45 C 66 38 58 32 46 32 C 40 33 35 38 33 45 Z'),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [44.0, 45.0, 1.7]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [56.0, 45.0, 1.7]),
  _Shape(_Kind.stroke, 0xFF2B1B14, d: 'M 45 54 C 48 57.5 52 57.5 55 54', width: 1.6),
];

const List<_Shape> _p2Shapes = [
  _Shape(_Kind.circle, 0xFFD8B89A, nums: [50.0, 50.0, 50.0]),
  _Shape(_Kind.path, 0xFF3B2217, d: 'M 10 100 C 10 80 28 70 50 70 C 72 70 90 80 90 100 Z'),
  _Shape(_Kind.path, 0xFFDDA97F, d: 'M 43 56 L 57 56 L 58 74 C 54 78 46 78 42 74 Z'),
  _Shape(_Kind.path, 0xFFF6F1EA, d: 'M 36 71 L 50 88 L 64 71 L 58 70 L 50 80 L 42 70 Z'),
  _Shape(_Kind.path, 0xFF8F4F33, d: 'M 50 80 L 53 86 L 50 100 L 47 86 Z'),
  _Shape(_Kind.path, 0xFF2B1B14, d: 'M 10 100 C 10 80 28 70 38 69 L 50 90 L 50 100 Z'),
  _Shape(_Kind.path, 0xFF2B1B14, d: 'M 90 100 C 90 80 72 70 62 69 L 50 90 L 50 100 Z'),
  _Shape(_Kind.path, 0xFFF6F1EA, d: 'M 36 71 L 50 88 L 64 71 L 58 70 L 50 80 L 42 70 Z'),
  _Shape(_Kind.path, 0xFF8F4F33, d: 'M 50 80 L 53 86 L 50 98 L 47 86 Z'),
  _Shape(_Kind.ellipse, 0xFFDDA97F, nums: [50.0, 44.0, 15.0, 17.5]),
  _Shape(_Kind.circle, 0xFFDDA97F, nums: [35.0, 46.0, 3.0]),
  _Shape(_Kind.circle, 0xFFDDA97F, nums: [65.0, 46.0, 3.0]),
  _Shape(_Kind.path, 0xFF2B1B14, d: 'M 33 44 C 31 22 69 22 67 44 C 62 34 44 32 33 44 Z'),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [44.0, 45.0, 1.7]),
  _Shape(_Kind.circle, 0xFF2B1B14, nums: [56.0, 45.0, 1.7]),
  _Shape(_Kind.stroke, 0xFF2B1B14, d: 'M 45 54 C 48 57.5 52 57.5 55 54', width: 1.6),
  _Shape(_Kind.ring, 0xFF2B1B14, nums: [44.0, 45.0, 5.6], width: 1.4),
  _Shape(_Kind.ring, 0xFF2B1B14, nums: [56.0, 45.0, 5.6], width: 1.4),
  _Shape(_Kind.stroke, 0xFF2B1B14, d: 'M 49.6 45 L 50.4 45', width: 1.4),
];
