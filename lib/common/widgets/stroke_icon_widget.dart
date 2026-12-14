import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A 24x24 line icon drawn from raw SVG shapes (the `<path .../>` elements of an icon), in any
/// colour and stroke width. Used for the profile page icons, which come from the design file.
class StrokeIconWidget extends StatelessWidget {
  final String shapes;
  final double size;
  final Color color;
  final double strokeWidth;
  const StrokeIconWidget(this.shapes, {super.key, required this.size, required this.color, this.strokeWidth = 2});

  static String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) {
    final String hex = _hex(color);
    final String svg = '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" '
        'stroke="$hex" stroke-opacity="${color.a.toStringAsFixed(3)}" stroke-width="$strokeWidth" stroke-linecap="round" stroke-linejoin="round">'
        '${shapes.replaceAll('currentColor', hex)}</svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}
