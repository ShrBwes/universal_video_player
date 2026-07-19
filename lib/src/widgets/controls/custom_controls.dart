import 'package:flutter/material.dart';
import 'dart:ui';
import '../../controller/universal_video_player_controller.dart';
import '../../theme/universal_video_player_theme.dart';
import 'progress_bar.dart';

/// Floating overlay containing the play/pause buttons, timers, progress bar,
/// speed selector, title, and fullscreen toggle. Uses glassmorphism styling.
///
/// Visibility is controlled externally via [isVisible]. Button interactions
/// notify the parent via [onInteract] so it can reset the auto-hide timer.
class CustomControls extends StatefulWidget {
  final UniversalVideoPlayerController controller;
  final UniversalVideoPlayerTheme theme;
  final String? title;
  final VoidCallback onToggleFullScreen;

  /// Whether the controls overlay should be shown. Managed by the parent.
  final bool isVisible;

  /// Called whenever the user interacts with a control button so the parent
  /// can reset its auto-hide timer.
  final VoidCallback? onInteract;

  const CustomControls({
    super.key,
    required this.controller,
    required this.theme,
    this.title,
    required this.onToggleFullScreen,
    required this.isVisible,
    this.onInteract,
  });

  @override
  State<CustomControls> createState() => _CustomControlsState();
}

class _CustomControlsState extends State<CustomControls> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onStateChanged);
  }

  @override
  void didUpdateWidget(covariant CustomControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onStateChanged);
      widget.controller.addListener(_onStateChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    // When video ends or errors, notify parent so it can show controls.
    if (widget.controller.value.isCompleted ||
        widget.controller.value.hasError) {
      widget.onInteract?.call();
    }
  }

  String _formatDuration(Duration duration) {
    final minutes =
        duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds =
        duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _showSpeedSelector(BuildContext context) {
    widget.onInteract?.call();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0),
                ),
                border: Border.all(color: Colors.white10, width: 1.0),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Text(
                        'Playback Speed',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Divider(color: Colors.white10, height: 1.0),
                    ...[0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0].map(
                      (speed) {
                        final isSelected =
                            widget.controller.value.playbackSpeed == speed;
                        return ListTile(
                          title: Text(
                            speed == 1.0 ? 'Normal' : '${speed}x',
                            style: TextStyle(
                              color: isSelected
                                  ? widget.theme.primaryColor
                                  : Colors.white70,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          onTap: () {
                            widget.controller.setPlaybackSpeed(speed);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ).then((_) => widget.onInteract?.call());
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.controller,
      builder: (context, value, child) {
        // Animated controls overlay — no full-screen toggle GestureDetector.
        // Toggling is handled by GestureOverlay above the video surface.
        return AnimatedOpacity(
          opacity: widget.isVisible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: IgnorePointer(
            ignoring: !widget.isVisible,
            child: Stack(
              children: [
                // Backdrop Shadow
                Container(
                  decoration: BoxDecoration(
                    color: widget.theme.overlayBackgroundColor,
                  ),
                ),

                // Top Bar (Title + Options)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 12.0),
                    child: SafeArea(
                      bottom: false,
                      child: Row(
                        children: [
                          if (widget.title != null)
                            Expanded(
                              child: Text(
                                widget.title!,
                                style: widget.theme.textStyle.copyWith(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w600,
                                  shadows: const [
                                    Shadow(
                                      offset: Offset(1.0, 1.0),
                                      blurRadius: 4.0,
                                      color: Colors.black,
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          else
                            const Spacer(),
                          IconButton(
                            icon: Icon(widget.theme.settingsIcon,
                                color: widget.theme.iconColor),
                            onPressed: () => _showSpeedSelector(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Center Control Buttons (Rewind, Play/Pause/Replay, Forward)
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Skip Rewind 10s
                      if (widget.theme.enableDoubleTapToSeek) ...[
                        IconButton(
                          iconSize: 32.0,
                          icon: Icon(widget.theme.rewindIcon,
                              color: widget.theme.iconColor),
                          onPressed: () {
                            widget.onInteract?.call();
                            widget.controller.seekTo(
                                value.position - const Duration(seconds: 10));
                          },
                        ),
                        const SizedBox(width: 24.0),
                      ],

                      // Play / Pause / Replay
                      GestureDetector(
                        onTap: () {
                          widget.onInteract?.call();
                          if (value.isCompleted) {
                            widget.controller.seekTo(Duration.zero);
                            widget.controller.play();
                          } else if (value.isPlaying) {
                            widget.controller.pause();
                          } else {
                            widget.controller.play();
                          }
                        },
                        child: Container(
                          width: 64.0,
                          height: 64.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.theme.primaryColor,
                            boxShadow: [
                              BoxShadow(
                                color: widget.theme.primaryColor
                                    .withValues(alpha: 0.5),
                                blurRadius: 16.0,
                                spreadRadius: 2.0,
                              ),
                            ],
                          ),
                          child: Icon(
                            value.isCompleted
                                ? widget.theme.replayIcon
                                : (value.isPlaying
                                    ? widget.theme.pauseIcon
                                    : widget.theme.playIcon),
                            color: Colors.white,
                            size: 36.0,
                          ),
                        ),
                      ),

                      // Skip Forward 10s
                      if (widget.theme.enableDoubleTapToSeek) ...[
                        const SizedBox(width: 24.0),
                        IconButton(
                          iconSize: 32.0,
                          icon: Icon(widget.theme.forwardIcon,
                              color: widget.theme.iconColor),
                          onPressed: () {
                            widget.onInteract?.call();
                            widget.controller.seekTo(
                                value.position + const Duration(seconds: 10));
                          },
                        ),
                      ],
                    ],
                  ),
                ),

                // Bottom Bar (Progress slider + Timers + Fullscreen)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 12.0),
                    child: SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Progress slider
                          UniversalProgressBar(
                            controller: widget.controller,
                            theme: widget.theme,
                            onDragStart: (_) {
                              // Timer paused while user scrubs progress
                            },
                            onDragEnd: (_) {
                              widget.onInteract?.call();
                            },
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            children: [
                              // Time counter
                              Text(
                                '${_formatDuration(value.position)} / ${_formatDuration(value.duration)}',
                                style: widget.theme.textStyle.copyWith(
                                  fontSize: 12.0,
                                  shadows: const [
                                    Shadow(
                                      offset: Offset(1.0, 1.0),
                                      blurRadius: 2.0,
                                      color: Colors.black,
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),

                              // Brightness button
                              IconButton(
                                icon: Icon(
                                  Icons.brightness_medium_rounded,
                                  color: widget.theme.iconColor,
                                  size: 20.0,
                                ),
                                onPressed: () {
                                  widget.onInteract?.call();
                                  final current = value.brightness;
                                  double next;
                                  if (current < 0.35) {
                                    next = 0.5;
                                  } else if (current < 0.65) {
                                    next = 0.8;
                                  } else if (current < 0.9) {
                                    next = 1.0;
                                  } else {
                                    next = 0.2;
                                  }
                                  widget.controller.setBrightness(next);
                                },
                              ),

                              // Mute/Volume button
                              IconButton(
                                icon: Icon(
                                  value.volume == 0.0
                                      ? widget.theme.volumeMuteIcon
                                      : widget.theme.volumeHighIcon,
                                  color: widget.theme.iconColor,
                                  size: 20.0,
                                ),
                                onPressed: () {
                                  widget.onInteract?.call();
                                  if (value.volume > 0.0) {
                                    widget.controller.setVolume(0.0);
                                  } else {
                                    widget.controller.setVolume(1.0);
                                  }
                                },
                              ),

                              // Full Screen Toggle
                              IconButton(
                                icon: Icon(
                                  value.isFullScreen
                                      ? widget.theme.exitFullscreenIcon
                                      : widget.theme.fullscreenIcon,
                                  color: widget.theme.iconColor,
                                  size: 22.0,
                                ),
                                onPressed: () {
                                  widget.onInteract?.call();
                                  widget.onToggleFullScreen();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
