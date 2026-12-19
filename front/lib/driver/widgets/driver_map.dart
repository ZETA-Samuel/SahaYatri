//AI
import 'package:material_ui/material_ui.dart';

import '../theme/driver_theme.dart';

class DriverMap extends StatelessWidget {
  final List<String> stops;

  const DriverMap({
    super.key,
    required this.stops,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),

      child: SizedBox(
        height: 190,
        width: double.infinity,

        child: Stack(
          fit: StackFit.expand,

          children: [
            CustomPaint(
              painter: _DriverMapPainter(
                stops: stops,
              ),
            ),

            Positioned(
              top: 10,
              left: 10,

              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(7),
                ),

                child: const Text(
                  'ROUTE PREVIEW',

                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: DriverColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverMapPainter extends CustomPainter {
  final List<String> stops;

  _DriverMapPainter({
    required this.stops,
  });

  @override
  void paint(Canvas canvas, Size size) {
   final background = Paint()
  ..color = DriverColors.mapBackground;

    canvas.drawRect(
      Offset.zero & size,
      background,
    );

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 3;

    for (double x = -100;
        x < size.width + 100;
        x += 38) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + 45, size.height),
        road,
      );
    }

    for (double y = 0;
        y < size.height;
        y += 30) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y + 15),
        road,
      );
    }

    if (stops.isEmpty) return;

    final points = List.generate(
      stops.length,

      (index) {
        final ratio = stops.length == 1
            ? 0.5
            : index / (stops.length - 1);

        return Offset(
          28 + ratio * (size.width - 56),

          size.height * 0.72 -
              ratio * size.height * 0.35 +
              (index.isOdd ? -20 : 10),
        );
      },
    );

    final path = Path()
      ..moveTo(
        points.first.dx,
        points.first.dy,
      );

    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    canvas.drawPath(
      path,

      Paint()
        ..color = DriverColors.primary
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    for (final point in points) {
      canvas.drawCircle(
        point,
        6,
        Paint()..color = DriverColors.primary,
      );

      canvas.drawCircle(
        point,
        3,
        Paint()..color = Colors.white,
      );
    }

    drawLabel(
      canvas,
      stops.first,
      Offset(8, size.height - 23),
      size.width / 2 - 12,
    );

    if (stops.length > 1) {
      drawLabel(
        canvas,
        stops.last,
        Offset(size.width / 2, 42),
        size.width / 2 - 8,
      );
    }
  }

  void drawLabel(
    Canvas canvas,
    String text,
    Offset position,
    double maxWidth,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,

        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: DriverColors.text,
        ),
      ),

      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '...',
    );

    painter.layout(maxWidth: maxWidth);
    painter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(
    covariant _DriverMapPainter oldDelegate,
  ) {
    return true;
  }
}