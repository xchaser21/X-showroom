import 'package:material_ui/material_ui.dart';

class XLogoPainter extends CustomPainter {
  const XLogoPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.width * 0.14;
    final strokeWidth = size.width * 0.17;

    final firstEnd = Offset.lerp(
      Offset(inset, inset),
      Offset(size.width - inset, size.height - inset),
      progress,
    )!;

    final secondEnd = Offset.lerp(
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      progress,
    )!;

    final primaryPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final accentPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Color(0xFF38BDF8),
          Color(0xFF818CF8),
        ],
      ).createShader(Offset.zero & size)
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(inset, inset), firstEnd, primaryPaint);
    canvas.drawLine(Offset(size.width - inset, inset), secondEnd, accentPaint);
  }

  @override
  bool shouldRepaint(covariant XLogoPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class XShowroomWordmark extends StatelessWidget {
  const XShowroomWordmark({
    super.key,
    this.logoSize = 22,
    this.fontSize = 24,
    this.showDzBadge = true,
  });

  final double logoSize;
  final double fontSize;
  final bool showDzBadge;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: logoSize,
          height: logoSize,
          child: const CustomPaint(painter: XLogoPainter(progress: 1.0)),
        ),
        Padding(
          padding: EdgeInsets.only(left: logoSize * 0.28, bottom: 2),
          child: Text(
            'showroom',
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        if (showDzBadge) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: const Color(0xFF10B981).withValues(alpha: 0.35),
              ),
            ),
            child: const Text(
              'DZ',
              style: TextStyle(
                color: Color(0xFF34D399),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
