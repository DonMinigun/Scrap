import 'package:material_ui/material_ui.dart';

/// Scrap's monochrome mark: a pixel-art spawn egg silhouette used where a
/// single-color vector mark is needed on frame 1 (e.g., header transitions).
abstract final class BrandMark {
  static const double aspectRatio = _width / _height;

  static const double _width = 12;
  static const double _height = 14;

  static final Path _silhouette = _buildPath();

  static Path _buildPath() {
    final path = Path()..fillType = PathFillType.evenOdd;
    path
      ..moveTo(4, 0)
      ..lineTo(8, 0)
      ..lineTo(8, 1)
      ..lineTo(9, 1)
      ..lineTo(9, 2)
      ..lineTo(10, 2)
      ..lineTo(10, 4)
      ..lineTo(11, 4)
      ..lineTo(11, 6)
      ..lineTo(12, 6)
      ..lineTo(12, 10)
      ..lineTo(11, 10)
      ..lineTo(11, 12)
      ..lineTo(10, 12)
      ..lineTo(10, 13)
      ..lineTo(8, 13)
      ..lineTo(8, 14)
      ..lineTo(4, 14)
      ..lineTo(4, 13)
      ..lineTo(2, 13)
      ..lineTo(2, 12)
      ..lineTo(1, 12)
      ..lineTo(1, 10)
      ..lineTo(0, 10)
      ..lineTo(0, 6)
      ..lineTo(1, 6)
      ..lineTo(1, 4)
      ..lineTo(2, 4)
      ..lineTo(2, 2)
      ..lineTo(3, 2)
      ..lineTo(3, 1)
      ..lineTo(4, 1)
      ..close();
    path
      ..addRect(const Rect.fromLTWH(3, 3, 2, 2))
      ..addRect(const Rect.fromLTWH(7, 4, 2, 2))
      ..addRect(const Rect.fromLTWH(5, 7, 2, 2))
      ..addRect(const Rect.fromLTWH(3, 9, 2, 2))
      ..addRect(const Rect.fromLTWH(8, 9, 2, 2));
    return path;
  }

  /// Paints the mark [height] tall with its box's top left at [topLeft].
  /// A [blurSigma] above zero softens it, in logical pixels.
  static void paint(
    Canvas canvas,
    Offset topLeft,
    double height,
    Color color, {
    double blurSigma = 0,
  }) {
    if (height <= 0 || color.a == 0) return;
    final scale = height / _height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    if (blurSigma > 0.05) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma / scale);
    }
    canvas
      ..save()
      ..translate(topLeft.dx, topLeft.dy)
      ..scale(scale)
      ..drawPath(_silhouette, paint)
      ..restore();
  }
}
