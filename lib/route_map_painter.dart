import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class RouteMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintRoad = Paint()
      ..color = Colors.white
      ..strokeWidth = 24
      ..style = PaintingStyle.stroke;
    final paintRoute = Paint()
      ..color = const Color(0xFF534AB7)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(60, 40)
      ..cubicTo(120, 100, 100, 200, 240, 260)
      ..lineTo(size.width - 60, size.height - 80);
    canvas.drawPath(path, paintRoad);
    canvas.drawPath(path, paintRoute);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
