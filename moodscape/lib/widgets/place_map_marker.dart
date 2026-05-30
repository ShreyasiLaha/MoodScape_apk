import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Custom place pin for the results map (Stitch gold / forest palette).
class PlaceMapMarker extends StatelessWidget {
  const PlaceMapMarker({
    super.key,
    required this.selected,
    required this.category,
  });

  final bool selected;
  final String category;

  @override
  Widget build(BuildContext context) {
    final fill = selected ? AppColors.primary : AppColors.tertiaryContainer;
    final border = selected ? AppColors.tertiaryFixed : AppColors.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: selected ? 40 : 34,
          height: selected ? 40 : 34,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: border, width: selected ? 3 : 2),
            boxShadow: AppShadows.card,
          ),
          child: Icon(
            Icons.place,
            color: selected ? AppColors.onPrimary : AppColors.primary,
            size: selected ? 22 : 18,
          ),
        ),
        CustomPaint(
          size: const Size(14, 8),
          painter: _PinTailPainter(color: fill),
        ),
      ],
    );
  }
}

class _PinTailPainter extends CustomPainter {
  _PinTailPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PinTailPainter oldDelegate) => oldDelegate.color != color;
}
