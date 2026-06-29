import 'package:flutter/material.dart';

class PitchPainter extends CustomPainter {
  final Color lineColor;

  PitchPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // 1. Líneas de Contorno (Outer Boundary)
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(rect, paint);

    // 2. Línea Media (Halfway Line)
    final middleY = size.height / 2;
    canvas.drawLine(Offset(0, middleY), Offset(size.width, middleY), paint);

    // 3. Círculo Central (Center Circle)
    final center = Offset(size.width / 2, middleY);
    final centerRadius = size.width * 0.15;
    canvas.drawCircle(center, centerRadius, paint);
    
    // Punto Central
    final pointPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 4.0, pointPaint);

    // 4. Áreas de Penal (Penalty Boxes)
    // Área Superior
    final penaltyWidth = size.width * 0.6;
    final penaltyHeight = size.height * 0.18;
    final penaltyRectTop = Rect.fromLTWH(
      (size.width - penaltyWidth) / 2,
      0,
      penaltyWidth,
      penaltyHeight,
    );
    canvas.drawRect(penaltyRectTop, paint);

    // Área Chica Superior
    final goalAreaWidth = size.width * 0.3;
    final goalAreaHeight = size.height * 0.06;
    final goalAreaRectTop = Rect.fromLTWH(
      (size.width - goalAreaWidth) / 2,
      0,
      goalAreaWidth,
      goalAreaHeight,
    );
    canvas.drawRect(goalAreaRectTop, paint);

    // Punto Penal Superior
    canvas.drawCircle(Offset(size.width / 2, size.height * 0.12), 3.0, pointPaint);

    // Arco de Área Superior
    final arcRectTop = Rect.fromLTWH(
      (size.width - penaltyWidth * 0.5) / 2,
      penaltyHeight - 20,
      penaltyWidth * 0.5,
      40,
    );
    canvas.drawArc(arcRectTop, 0, 3.1416, false, paint);

    // Área Inferior
    final penaltyRectBottom = Rect.fromLTWH(
      (size.width - penaltyWidth) / 2,
      size.height - penaltyHeight,
      penaltyWidth,
      penaltyHeight,
    );
    canvas.drawRect(penaltyRectBottom, paint);

    // Área Chica Inferior
    final goalAreaRectBottom = Rect.fromLTWH(
      (size.width - goalAreaWidth) / 2,
      size.height - goalAreaHeight,
      goalAreaWidth,
      goalAreaHeight,
    );
    canvas.drawRect(goalAreaRectBottom, paint);

    // Punto Penal Inferior
    canvas.drawCircle(Offset(size.width / 2, size.height - (size.height * 0.12)), 3.0, pointPaint);

    // Arco de Área Inferior
    final arcRectBottom = Rect.fromLTWH(
      (size.width - penaltyWidth * 0.5) / 2,
      size.height - penaltyHeight - 20,
      penaltyWidth * 0.5,
      40,
    );
    canvas.drawArc(arcRectBottom, 3.1416, 3.1416, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GradientPitch extends StatelessWidget {
  final Widget child;

  const GradientPitch({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.0),
        gradient: const RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: [
            Color(0xFF00FF88), // Verde Esmeralda Vibrante
            Color(0xFF065F46), // Verde Bosque Oscuro
            Color(0xFF022C22), // Verde Profundo / Negro
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.0),
        child: Stack(
          children: [
            // Líneas pintadas
            Positioned.fill(
              child: CustomPaint(
                painter: PitchPainter(
                  lineColor: Colors.white.withValues(alpha: 0.3),
                ),
              ),
            ),
            // Contenido interactivo
            child,
          ],
        ),
      ),
    );
  }
}
