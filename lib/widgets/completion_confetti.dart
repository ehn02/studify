part of '../main.dart';

class CompletionConfettiPainter extends CustomPainter {
  CompletionConfettiPainter(this.progress, this.dark, this.selectedColor);

  final double progress;
  final bool dark;
  final Color selectedColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final palette = StudifyPalette._(dark, selectedColor);
    final colors = [
      palette.primary,
      palette.success,
      palette.warning,
      palette.error
    ];
    final random = math.Random(42);
    for (var i = 0; i < 90; i++) {
      final x = random.nextDouble() * size.width;
      final delay = random.nextDouble() * 0.35;
      final speed = 0.7 + random.nextDouble() * 0.5;
      final fall = ((progress - delay) * speed).clamp(0.0, 1.0);
      if (fall == 0) continue;
      final y = -20 + fall * (size.height + 50);
      final sway = math.sin(progress * 13 + i) * 18;
      final paint = Paint()
        ..color = colors[i % colors.length]
            .withValues(alpha: (1 - progress * 0.35).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x + sway, y);
      canvas.rotate(progress * 9 + i);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset.zero,
                  width: 5 + random.nextDouble() * 5,
                  height: 10 + random.nextDouble() * 7),
              const Radius.circular(2)),
          paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CompletionConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.dark != dark ||
      oldDelegate.selectedColor != selectedColor;
}
