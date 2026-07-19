import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../controller/universal_video_player_controller.dart';
import '../theme/universal_video_player_theme.dart';
import '../models/video_source.dart';
import 'controls/custom_controls.dart';
import 'controls/gesture_overlay.dart';

/// A customizable, unified video player widget for YouTube and standard video formats.
class UniversalVideoPlayer extends StatefulWidget {
  /// An optional controller to manage state. If null, a controller is created
  /// internally using [source].
  final UniversalVideoPlayerController? controller;

  /// The video source. Required if [controller] is null.
  final UniversalVideoSource? source;

  /// The visual theme configuration for the player.
  final UniversalVideoPlayerTheme theme;

  /// Optional title displayed in the controls HUD.
  final String? title;

  /// Callback triggered when the brightness changes.
  final ValueChanged<double>? onBrightnessChanged;

  /// Initial brightness level (from 0.0 to 1.0).
  final double initialBrightness;

  const UniversalVideoPlayer({
    super.key,
    this.controller,
    this.source,
    this.theme = const UniversalVideoPlayerTheme(),
    this.title,
    this.onBrightnessChanged,
    this.initialBrightness = 0.5,
  })  : assert(controller != null || source != null,
            'Either a controller or a source must be provided.');

  @override
  State<UniversalVideoPlayer> createState() => _UniversalVideoPlayerState();
}

class _UniversalVideoPlayerState extends State<UniversalVideoPlayer> {
  UniversalVideoPlayerController? _internalController;

  UniversalVideoPlayerController get _controller =>
      widget.controller ?? _internalController!;

  late double _lastBrightness;

  // ── Controls visibility ───────────────────────────────────────────────────
  bool _controlsVisible = true;
  Timer? _controlsTimer;

  void _toggleControls() {
    if (_controlsVisible) {
      _controlsTimer?.cancel();
      setState(() => _controlsVisible = false);
    } else {
      setState(() => _controlsVisible = true);
      _resetHideTimer();
    }
  }

  /// Called by buttons inside CustomControls to reset the auto-hide countdown.
  void _onUserInteract() {
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    _resetHideTimer();
  }

  void _resetHideTimer() {
    _controlsTimer?.cancel();
    _controlsTimer = Timer(widget.theme.autoHideControlsDuration, () {
      if (mounted && _controller.value.isPlaying) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = UniversalVideoPlayerController(widget.source!);
    }
    _lastBrightness = widget.initialBrightness;
    _controller.initialize().then((_) {
      if (mounted) {
        _controller.setBrightness(widget.initialBrightness);
        _resetHideTimer();
      }
    });
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    final b = _controller.value.brightness;
    if (b != _lastBrightness) {
      _lastBrightness = b;
      widget.onBrightnessChanged?.call(b);
    }
    // Always show controls on error or video completion
    final val = _controller.value;
    if (val.isCompleted || val.hasError) {
      if (!_controlsVisible && mounted) {
        setState(() => _controlsVisible = true);
      }
      _controlsTimer?.cancel();
    }
    // Auto-hide when playback resumes
    if (val.isPlaying && _controlsVisible) {
      _resetHideTimer();
    }
  }

  @override
  void dispose() {
    _controlsTimer?.cancel();
    _controller.removeListener(_onControllerChanged);
    _internalController?.dispose();
    super.dispose();
  }

  void _toggleFullScreen() {
    if (_controller.value.isFullScreen) {
      Navigator.pop(context);
    } else {
      _enterFullScreen();
    }
  }

  void _enterFullScreen() {
    _controller.setFullScreen(true);

    // Hide Status Bars & set landscape
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return _FullscreenPlayerPage(
            controller: _controller,
            theme: widget.theme,
            title: widget.title,
            onBrightnessChanged: widget.onBrightnessChanged,
            initialBrightness: widget.initialBrightness,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ).then((_) {
      // Restore Portrait & System UI
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      _controller.setFullScreen(false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, value, child) {
        if (value.hasError) {
          return AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black87,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: Colors.red, size: 42.0),
                    const SizedBox(height: 12.0),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        value.errorMessage ??
                            'An error occurred during video playback.',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13.0),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (!value.isInitialized) {
          return AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                      widget.theme.primaryColor),
                ),
              ),
            ),
          );
        }

        // ── Render Player ──────────────────────────────────────────────────
        return AspectRatio(
          aspectRatio: value.aspectRatio,
          child: ClipRRect(
            borderRadius:
                BorderRadius.circular(value.isFullScreen ? 0.0 : 8.0),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1 ─ Video surface (bottom-most, receives NO direct touches
                //      because GestureOverlay above it uses opaque hit testing)
                Center(
                  child: _controller.isYoutube
                      ? YoutubePlayer(
                          controller: _controller.youtubeController!,
                          enableFullScreenOnVerticalDrag: false,
                          autoFullScreen: false,
                        )
                      : VideoPlayer(_controller.nativeController!),
                ),

                // 2 ─ Gesture overlay: uses HitTestBehavior.opaque so it
                //      intercepts ALL touches before they reach the video
                //      surface (WebView or VideoPlayer). Handles double-tap,
                //      drag-for-volume/brightness, scrub-to-seek, and
                //      tap-to-toggle-controls.
                GestureOverlay(
                  controller: _controller,
                  theme: widget.theme,
                  onToggleControls: _toggleControls,
                ),

                // 3 ─ Buffering spinner
                if (value.isBuffering && !value.isCompleted)
                  Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                          widget.theme.primaryColor),
                    ),
                  ),

                // 4 ─ Controls HUD (top-most). Individual buttons absorb their
                //      own taps; transparent empty areas fall through to
                //      GestureOverlay below.
                CustomControls(
                  controller: _controller,
                  theme: widget.theme,
                  title: widget.title,
                  onToggleFullScreen: _toggleFullScreen,
                  isVisible: _controlsVisible,
                  onInteract: _onUserInteract,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Standalone Fullscreen page container.
class _FullscreenPlayerPage extends StatelessWidget {
  final UniversalVideoPlayerController controller;
  final UniversalVideoPlayerTheme theme;
  final String? title;
  final ValueChanged<double>? onBrightnessChanged;
  final double initialBrightness;

  const _FullscreenPlayerPage({
    required this.controller,
    required this.theme,
    this.title,
    this.onBrightnessChanged,
    this.initialBrightness = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        // PopScope handles exiting fullscreen cleanup via then() callback on page push
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: UniversalVideoPlayer(
            controller: controller,
            theme: theme,
            title: title,
            onBrightnessChanged: onBrightnessChanged,
            initialBrightness: initialBrightness,
          ),
        ),
      ),
    );
  }
}
