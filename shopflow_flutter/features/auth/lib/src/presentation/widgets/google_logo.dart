import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Logotipo "G" do Google, desenhado em código (sem asset nem dependência).
///
/// As cores são as oficiais da marca Google e NÃO vêm do tema: as
/// diretrizes do botão "Continuar com o Google" exigem o logotipo original,
/// independentemente da identidade visual do app.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({this.size = 18, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Google',
    child: CustomPaint(size: Size.square(size), painter: _GoogleLogoPainter()),
  );
}

class _GoogleLogoPainter extends CustomPainter {
  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.22;
    final radius = (size.width - stroke) / 2;
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: radius);
    double rad(double degrees) => degrees * math.pi / 180;

    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    // Ângulos no sentido horário a partir das 3 horas.
    canvas
      ..drawArc(rect, rad(-45), rad(-115), false, arc(_red))
      ..drawArc(rect, rad(200), rad(-65), false, arc(_yellow))
      ..drawArc(rect, rad(135), rad(-90), false, arc(_green))
      ..drawArc(rect, rad(45), rad(-45), false, arc(_blue))
      // Barra horizontal do "G".
      ..drawRect(
        Rect.fromLTRB(
          center.dx,
          center.dy - stroke / 2,
          center.dx + radius + stroke / 2,
          center.dy + stroke / 2,
        ),
        Paint()..color = _blue,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
