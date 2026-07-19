import 'package:flutter/material.dart';
import '../../controller/unified_video_player_controller.dart';
import '../../theme/unified_video_player_theme.dart';

/// A custom, highly responsive progress bar painter that renders
/// background, buffered ranges, active progress, and a pulsing thumb.
class UniversalProgressBar extends StatefulWidget {
  final UniversalVideoPlayerController controller;
  final UniversalVideoPlayerTheme theme;
  final ValueChanged<bool>? onDragStart;
  final ValueChanged<bool>? onDragEnd;

  const UniversalProgressBar({
    Key? key,
    required this.controller,
    required this.theme,
    this.onDragStart,
    this.onDragEnd,
  }) : super(key: key);

  @override
  State<UniversalProgressBar> createState() => _UniversalProgressBarState();
}

class _UniversalProgressBarState extends State<UniversalProgressBar> {
  bool _isDragging = false;
  Duration? _draggedPosition;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.controller,
      builder: (context, value, child) {
        final total = value.duration;
        final current = _draggedPosition ?? value.position;
        
        final progress = total == Duration.zero
            ? 0.0
            : current.inMilliseconds / total.inMilliseconds;
        
        final buffered = value.bufferedProgress;

        return GestureDetector(
          onHorizontalDragStart: (details) {
            setState(() {
              _isDragging = true;
            });
            widget.onDragStart?.call(true);
            _handleSeek(details.localPosition.dx, context.size?.width ?? 0.0);
          },
          onHorizontalDragUpdate: (details) {
            _handleSeek(details.localPosition.dx, context.size?.width ?? 0.0);
          },
          onHorizontalDragEnd: (details) {
            if (_draggedPosition != null) {
              widget.controller.seekTo(_draggedPosition!);
            }
            setState(() {
              _isDragging = false;
              _draggedPosition = null;
            });
            widget.onDragEnd?.call(false);
          },
          onTapDown: (details) {
            _handleSeek(details.localPosition.dx, context.size?.width ?? 0.0);
          },
          onTapUp: (details) {
            if (_draggedPosition != null) {
              widget.controller.seekTo(_draggedPosition!);
            }
            setState(() {
              _draggedPosition = null;
            });
          },
          child: Container(
            height: 20.0,
            width: double.infinity,
            alignment: Alignment.center,
            color: Colors.transparent, // expand touch area
            child: CustomPaint(
              size: const Size(double.infinity, 4.0),
              painter: _ProgressBarPainter(
                progress: progress,
                buffered: buffered,
                isDragging: _isDragging,
                primaryColor: widget.theme.primaryColor,
                secondaryColor: widget.theme.secondaryColor,
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleSeek(double dx, double width) {
    if (width <= 0) return;
    final total = widget.controller.value.duration;
    if (total == Duration.zero) return;

    final percent = (dx / width).clamp(0.0, 1.0);
    final targetMs = (total.inMilliseconds * percent).toInt();
    setState(() {
      _draggedPosition = Duration(milliseconds: targetMs);
    });
  }
}

class _ProgressBarPainter extends CustomPainter {
  final double progress;
  final double buffered;
  final bool isDragging;
  final Color primaryColor;
  final Color secondaryColor;

  const _ProgressBarPainter({
    required this.progress,
    required this.buffered,
    required this.isDragging,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final paint = Paint()
      ..isAntiAlias = true
      ..strokeCap = StrokeCap.round;

    // Background track
    paint.color = secondaryColor.withValues(alpha: 0.24);
    paint.strokeWidth = size.height;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);

    // Buffered track
    paint.color = secondaryColor.withValues(alpha: 0.5);
    canvas.drawLine(Offset(0, y), Offset(size.width * buffered, y), paint);

    // Active progress track
    paint.color = primaryColor;
    canvas.drawLine(Offset(0, y), Offset(size.width * progress, y), paint);

    // Glow effect for thumb when dragging
    final thumbX = size.width * progress;
    if (isDragging) {
      final glowPaint = Paint()
        ..color = primaryColor.withValues(alpha: 0.3)
        ..isAntiAlias = true;
      canvas.drawCircle(Offset(thumbX, y), size.height * 2.5, glowPaint);
    }

    // Draw Thumb
    final thumbPaint = Paint()
      ..color = Colors.white
      ..isAntiAlias = true;
    canvas.drawCircle(Offset(thumbX, y), size.height * (isDragging ? 1.8 : 1.2), thumbPaint);

    // inner core for thumb
    final thumbCorePaint = Paint()
      ..color = primaryColor
      ..isAntiAlias = true;
    canvas.drawCircle(Offset(thumbX, y), size.height * (isDragging ? 0.9 : 0.6), thumbCorePaint);
  }

  @override
  bool shouldRepaint(covariant _ProgressBarPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.buffered != buffered ||
        oldDelegate.isDragging != isDragging ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
