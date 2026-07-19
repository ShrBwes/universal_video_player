import 'package:flutter/material.dart';

/// Styling configuration for [UniversalVideoPlayer] controls and layout.
class UniversalVideoPlayerTheme {
  /// The color used for active elements (e.g. played progress bar, selected items).
  final Color primaryColor;

  /// The color used for secondary elements (e.g. buffered progress bar, sliders background).
  final Color secondaryColor;

  /// The background overlay scrim color when controls are visible.
  final Color overlayBackgroundColor;

  /// Default icon color.
  final Color iconColor;

  /// Text style for timers, labels, and settings buttons.
  final TextStyle textStyle;

  /// Icon for starting playback.
  final IconData playIcon;

  /// Icon for pausing playback.
  final IconData pauseIcon;

  /// Icon for replaying the video.
  final IconData replayIcon;

  /// Icon for going into full screen mode.
  final IconData fullscreenIcon;

  /// Icon for exiting full screen mode.
  final IconData exitFullscreenIcon;

  /// Icon for normal volume indicator.
  final IconData volumeHighIcon;

  /// Icon for muted/low volume indicator.
  final IconData volumeMuteIcon;

  /// Icon for setting/playback speed button.
  final IconData settingsIcon;

  /// Icon for forward double-tap seek animation.
  final IconData forwardIcon;

  /// Icon for rewind double-tap seek animation.
  final IconData rewindIcon;

  /// Duration of idle time before the controls auto-hide.
  final Duration autoHideControlsDuration;

  /// Whether double tap on the sides of the video triggers seek forward/rewind.
  final bool enableDoubleTapToSeek;

  /// Whether vertical drag on the right side of the screen changes volume.
  final bool enableVolumeGesture;

  /// Whether vertical drag on the left side of the screen changes brightness.
  final bool enableBrightnessGesture;

  /// Whether horizontal drag on the screen performs seek.
  final bool enableHorizontalDragToSeek;

  const UniversalVideoPlayerTheme({
    this.primaryColor = const Color(0xFFE50914), // Premium Netflix Red
    this.secondaryColor = const Color(0x80FFFFFF), // Semi-transparent white
    this.overlayBackgroundColor = const Color(0x66000000), // Elegant dark shade
    this.iconColor = Colors.white,
    this.textStyle = const TextStyle(
      color: Colors.white,
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
    ),
    this.playIcon = Icons.play_arrow_rounded,
    this.pauseIcon = Icons.pause_rounded,
    this.replayIcon = Icons.replay_rounded,
    this.fullscreenIcon = Icons.fullscreen_rounded,
    this.exitFullscreenIcon = Icons.fullscreen_exit_rounded,
    this.volumeHighIcon = Icons.volume_up_rounded,
    this.volumeMuteIcon = Icons.volume_off_rounded,
    this.settingsIcon = Icons.settings_rounded,
    this.forwardIcon = Icons.fast_forward_rounded,
    this.rewindIcon = Icons.fast_rewind_rounded,
    this.autoHideControlsDuration = const Duration(seconds: 3),
    this.enableDoubleTapToSeek = true,
    this.enableVolumeGesture = true,
    this.enableBrightnessGesture = true,
    this.enableHorizontalDragToSeek = true,
  });

  /// Factory constructor for a premium dark neon blue theme.
  factory UniversalVideoPlayerTheme.neonBlue() {
    return const UniversalVideoPlayerTheme(
      primaryColor: Color(0xFF00D2FF),
      secondaryColor: Color(0x6600D2FF),
    );
  }

  /// Factory constructor for a premium minimalist white theme.
  factory UniversalVideoPlayerTheme.minimalist() {
    return const UniversalVideoPlayerTheme(
      primaryColor: Colors.white,
      secondaryColor: Colors.white38,
    );
  }
}
