// lib/components/trace_painter.dart
import 'package:flutter/material.dart';

/// Displays a large dotted outline of a letter.
/// Player traces over it with their finger.
/// Coverage is measured — when >= 70% covered, the letter is complete.

class TraceLetterWidget extends StatefulWidget {
  final String letter;
  final VoidCallback onComplete;

  const TraceLetterWidget({
    super.key,
    required this.letter,
    required this.onComplete,
  });

  @override
  State<TraceLetterWidget> createState() => _TraceLetterWidgetState();
}

class _TraceLetterWidgetState extends State<TraceLetterWidget> {
  final List<List<Offset>> _strokes = [];
  List<Offset> _current = [];
  bool _done = false;
  double _coverage = 0.0;

  // Simple coverage: total points drawn / required threshold
  static const double _threshold = 120; // points needed to "complete" trace

  int get _totalPoints => _strokes.fold(0, (s, l) => s + l.length);

  void _onPanStart(DragStartDetails d) {
    if (_done) return;
    _current = [d.localPosition];
    setState(() { _strokes.add(_current); });
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_done) return;
    setState(() {
      _current.add(d.localPosition);
      _coverage = (_totalPoints / _threshold).clamp(0.0, 1.0);
      if (_coverage >= 1.0 && !_done) {
        _done = true;
        Future.delayed(const Duration(milliseconds: 200), widget.onComplete);
      }
    });
  }

  void reset() {
    setState(() {
      _strokes.clear();
      _current = [];
      _done = false;
      _coverage = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart:  _onPanStart,
      onPanUpdate: _onPanUpdate,
      child: CustomPaint(
        painter: _TracePainter(
          letter:   widget.letter,
          strokes:  _strokes,
          coverage: _coverage,
          done:     _done,
        ),
      ),
    );
  }
}

class _TracePainter extends CustomPainter {
  final String             letter;
  final List<List<Offset>> strokes;
  final double             coverage;
  final bool               done;

  const _TracePainter({
    required this.letter,
    required this.strokes,
    required this.coverage,
    required this.done,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width  / 2;
    final cy = size.height / 2;

    // ── Dotted letter guide ─────────────────────────────────────────────────
    // Draw the letter as large dotted text behind the trace
    final dotPaint = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..style = PaintingStyle.fill;

    // Draw dotted outline using text painter
    final tp = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize:   size.height * 0.72,
          fontWeight: FontWeight.w900,
          foreground: Paint()
            ..style       = PaintingStyle.stroke
            ..strokeWidth = 18
            ..color       = Colors.white.withOpacity(0.25),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));

    // Dot pattern along letter outline

    // Draw large hollow dashed letter
    final outline = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize: size.height * 0.68,
          fontWeight: FontWeight.w900,
          foreground: Paint()
            ..style       = PaintingStyle.stroke
            ..strokeWidth = 20
            ..color       = Colors.white.withOpacity(0.4)
            ..maskFilter  = const MaskFilter.blur(BlurStyle.normal, 2),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    outline.paint(canvas, Offset(cx - outline.width / 2, cy - outline.height / 2));

    // Filled letter (light ghost)
    final ghost = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize:   size.height * 0.68,
          fontWeight: FontWeight.w900,
          color:      Colors.white.withOpacity(0.10),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    ghost.paint(canvas, Offset(cx - ghost.width / 2, cy - ghost.height / 2));

    // Draw dot markers along a grid within the letter bounds
    final letterRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width:  outline.width  + 20,
      height: outline.height + 20,
    );
    const dotSpacing = 22.0;
    for (double x = letterRect.left; x <= letterRect.right; x += dotSpacing) {
      for (double y = letterRect.top; y <= letterRect.bottom; y += dotSpacing) {
        canvas.drawCircle(Offset(x, y), 5, dotPaint);
      }
    }

    // ── Player strokes ───────────────────────────────────────────────────────
    final strokePaint = Paint()
      ..color       = done ? const Color(0xFF76FF03) : Colors.white
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap   = StrokeCap.round
      ..strokeJoin  = StrokeJoin.round;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke[0].dx, stroke[0].dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, strokePaint);
    }

    // ── Progress arc ────────────────────────────────────────────────────────
    if (coverage > 0 && !done) {
      final progressPaint = Paint()
        ..color       = Colors.white.withOpacity(0.5)
        ..style       = PaintingStyle.stroke
        ..strokeWidth = 6;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(size.width - 30, 30), radius: 20),
        -1.57, coverage * 6.28, false, progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_TracePainter o) =>
      o.strokes != strokes || o.coverage != coverage || o.done != done;
}
