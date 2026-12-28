import 'dart:math';

import 'package:flutter/material.dart';

/// The recording drawn as bars. Played bars are solid; dots below mark the
/// moments where a to-do was said.
class Wave extends CustomPainter {
  Wave(this.peaks, {this.played = 1, this.marks = const [], this.color = Colors.white, this.markColor = Colors.white, this.fill = .45});
  final List<double> peaks;
  final double played; // 0 to 1
  final List<double> marks; // 0 to 1
  final Color color, markColor;
  final double fill; // bar width as a share of its slot

  @override
  void paint(Canvas canvas, Size size) {
    if (peaks.isEmpty) return;
    final room = marks.isEmpty ? size.height : size.height - 12;
    final slot = size.width / peaks.length;
    final on = Paint()..color = color, off = Paint()..color = color.withValues(alpha: .36);
    for (final (i, p) in peaks.indexed) {
      final h = max(2.0, p * room);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(i * slot, (room - h) / 2, slot * fill, h), const Radius.circular(1)),
        (i + .5) / peaks.length <= played ? on : off,
      );
    }
    final dot = Paint()..color = markColor;
    for (final m in marks) {
      canvas.drawCircle(Offset(m * size.width, size.height - 4), 3, dot);
    }
  }

  @override
  bool shouldRepaint(Wave old) => old.played != played || old.peaks != peaks || old.marks.length != marks.length;
}
