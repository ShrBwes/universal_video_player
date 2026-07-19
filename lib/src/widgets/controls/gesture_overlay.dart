import 'dart:async';
import 'package:flutter/material.dart';
import '../../controller/universal_video_player_controller.dart';
import '../../theme/universal_video_player_theme.dart';
import '../../models/video_player_value.dart';

/// A transparent gesture-capture overlay that sits ABOVE the video surface but
/// BELOW the controls, so it intercepts all raw touch events without competing
/// with controls buttons.
///
/// Handles:
/// - Single tap → toggle controls visibility
/// - Double-tap left/right → ±10 s seek
/// - Vertical drag right → volume
/// - Vertical drag left → brightness
/// - Horizontal drag → scrub seek
class GestureOverlay extends StatefulWidget {
  final UniversalVideoPlayerController controller;
  final UniversalVideoPlayerTheme theme;
  final VoidCallback onToggleControls;

  const GestureOverlay({
    Key? key,
    required this.controller,
    required this.theme,
    required this.onToggleControls,
  }) : super(key: key);

  @override
  State<GestureOverlay> createState() => _GestureOverlayState();
}

class _GestureOverlayState extends State<GestureOverlay> {
  bool _showRewindIndicator = false;
  bool _showForwardIndicator = false;
  bool _showVolumeIndicator = false;
  bool _showBrightnessIndicator = false;
  bool _showSeekOverlay = false;

  double _dragVolumeValue = 0.5;
  double _dragBrightnessValue = 0.5;
  Duration _dragSeekPosition = Duration.zero;
  Duration _dragSeekStartPos = Duration.zero;

  Timer? _volumeTimer;
  Timer? _brightnessTimer;
  Timer? _doubleTapTimer;

  @override
  void dispose() {
    _volumeTimer?.cancel();
    _brightnessTimer?.cancel();
    _doubleTapTimer?.cancel();
    super.dispose();
  }

  // ─────────────────────────── Double-tap seek ────────────────────────────

  void _onDoubleTapDown(TapDownDetails details, BoxConstraints constraints) {
    if (!widget.theme.enableDoubleTapToSeek) return;

    final isForward = details.localPosition.dx > constraints.maxWidth / 2;
    final currentPos = widget.controller.value.position;
    final duration = widget.controller.value.duration;
    const seekOffset = Duration(seconds: 10);

    final target = isForward
        ? (currentPos + seekOffset).clamp(Duration.zero, duration)
        : (currentPos - seekOffset).clamp(Duration.zero, duration);

    widget.controller.seekTo(target);
    _triggerDoubleTapIndicator(isForward);
  }

  void _triggerDoubleTapIndicator(bool isForward) {
    setState(() {
      _showForwardIndicator = isForward;
      _showRewindIndicator = !isForward;
    });
    _doubleTapTimer?.cancel();
    _doubleTapTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          _showForwardIndicator = false;
          _showRewindIndicator = false;
        });
      }
    });
  }

  // ──────────────────────── Vertical drag (vol / brightness) ──────────────

  void _onVerticalDragUpdate(
    DragUpdateDetails details,
    BoxConstraints constraints,
  ) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final x = details.localPosition.dx;
    final dy = details.primaryDelta ?? 0.0;

    final isVolume = x > width / 2;

    if (isVolume) {
      if (!widget.theme.enableVolumeGesture) return;
      _volumeTimer?.cancel();
      final newVol =
          (widget.controller.value.volume - dy / height).clamp(0.0, 1.0);
      widget.controller.setVolume(newVol);
      setState(() {
        _dragVolumeValue = newVol;
        _showVolumeIndicator = true;
      });
      _volumeTimer = Timer(const Duration(seconds: 1), () {
        if (mounted) setState(() => _showVolumeIndicator = false);
      });
    } else {
      if (!widget.theme.enableBrightnessGesture) return;
      _brightnessTimer?.cancel();
      final newBright =
          (widget.controller.value.brightness - dy / height).clamp(0.0, 1.0);
      widget.controller.setBrightness(newBright);
      setState(() {
        _dragBrightnessValue = newBright;
        _showBrightnessIndicator = true;
      });
      _brightnessTimer = Timer(const Duration(seconds: 1), () {
        if (mounted) setState(() => _showBrightnessIndicator = false);
      });
    }
  }

  // ──────────────────────── Horizontal drag (seek scrub) ──────────────────

  void _onHorizontalDragStart(DragStartDetails _) {
    if (!widget.theme.enableHorizontalDragToSeek) return;
    _dragSeekStartPos = widget.controller.value.position;
    setState(() {
      _dragSeekPosition = _dragSeekStartPos;
      _showSeekOverlay = true;
    });
  }

  void _onHorizontalDragUpdate(
    DragUpdateDetails details,
    BoxConstraints constraints,
  ) {
    if (!widget.theme.enableHorizontalDragToSeek) return;
    final dx = details.primaryDelta ?? 0.0;
    final total = widget.controller.value.duration;
    if (total == Duration.zero) return;
    // Full-width swipe = 90 seconds
    final shiftMs = (dx / constraints.maxWidth) * 90000;
    final nextMs =
        (_dragSeekPosition.inMilliseconds + shiftMs)
            .clamp(0.0, total.inMilliseconds.toDouble())
            .toInt();
    setState(() => _dragSeekPosition = Duration(milliseconds: nextMs));
  }

  void _onHorizontalDragEnd(DragEndDetails _) {
    if (!widget.theme.enableHorizontalDragToSeek) return;
    widget.controller.seekTo(_dragSeekPosition);
    setState(() => _showSeekOverlay = false);
  }

  // ─────────────────────────────── Helpers ────────────────────────────────

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          // opaque: ensures the overlay always captures touches, blocking the
          // WebView / VideoPlayer surface behind it from eating gestures.
          behavior: HitTestBehavior.opaque,
          onTap: widget.onToggleControls,
          onDoubleTapDown: (d) => _onDoubleTapDown(d, constraints),
          onVerticalDragUpdate: (d) =>
              _onVerticalDragUpdate(d, constraints),
          onHorizontalDragStart: _onHorizontalDragStart,
          onHorizontalDragUpdate: (d) =>
              _onHorizontalDragUpdate(d, constraints),
          onHorizontalDragEnd: _onHorizontalDragEnd,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ── Double-tap Rewind indicator ──────────────────────────────
              if (_showRewindIndicator)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: constraints.maxWidth / 2,
                  child: _DoubleTapRipple(
                    icon: widget.theme.rewindIcon,
                    label: '-10s',
                    fromLeft: true,
                    color: widget.theme.primaryColor,
                  ),
                ),

              // ── Double-tap Forward indicator ─────────────────────────────
              if (_showForwardIndicator)
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: constraints.maxWidth / 2,
                  child: _DoubleTapRipple(
                    icon: widget.theme.forwardIcon,
                    label: '+10s',
                    fromLeft: false,
                    color: widget.theme.primaryColor,
                  ),
                ),

              // ── Volume pill ───────────────────────────────────────────────
              if (_showVolumeIndicator)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 24.0),
                    child: _VerticalPill(
                      icon: _dragVolumeValue == 0
                          ? widget.theme.volumeMuteIcon
                          : widget.theme.volumeHighIcon,
                      value: _dragVolumeValue,
                      color: widget.theme.primaryColor,
                    ),
                  ),
                ),

              // ── Brightness pill ───────────────────────────────────────────
              if (_showBrightnessIndicator)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 24.0),
                    child: _VerticalPill(
                      icon: Icons.brightness_medium_rounded,
                      value: _dragBrightnessValue,
                      color: widget.theme.primaryColor,
                    ),
                  ),
                ),

              // ── Seek scrub HUD ────────────────────────────────────────────
              if (_showSeekOverlay)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 12.0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                        color: widget.theme.primaryColor.withValues(alpha: 0.4),
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _dragSeekPosition >= _dragSeekStartPos
                                  ? widget.theme.forwardIcon
                                  : widget.theme.rewindIcon,
                              color: widget.theme.primaryColor,
                              size: 24,
                            ),
                            const SizedBox(width: 8.0),
                            Text(
                              '${_fmt(_dragSeekPosition)} / ${_fmt(widget.controller.value.duration)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          '${_dragSeekPosition >= _dragSeekStartPos ? "+" : "-"}${_fmt(Duration(milliseconds: (_dragSeekPosition.inMilliseconds - _dragSeekStartPos.inMilliseconds).abs()))}',
                          style: TextStyle(
                            color: widget.theme.primaryColor,
                            fontSize: 12.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ──────────────────────────── Sub-widgets ────────────────────────────────────

class _DoubleTapRipple extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool fromLeft;
  final Color color;

  const _DoubleTapRipple({
    required this.icon,
    required this.label,
    required this.fromLeft,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: fromLeft
              ? [Colors.black38, Colors.transparent]
              : [Colors.transparent, Colors.black38],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Center(
        child: ClipOval(
          child: Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.white10,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 36.0),
                const SizedBox(height: 8.0),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VerticalPill extends StatelessWidget {
  final IconData icon;
  final double value;
  final Color color;

  const _VerticalPill({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48.0,
      height: 180.0,
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: Colors.white12, width: 1.0),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12.0),
          Icon(icon, color: Colors.white, size: 24.0),
          const SizedBox(height: 8.0),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: RotatedBox(
                quarterTurns: 3,
                child: LinearProgressIndicator(
                  value: value,
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 4.0,
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            '${(value * 100).toInt()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12.0),
        ],
      ),
    );
  }
}
