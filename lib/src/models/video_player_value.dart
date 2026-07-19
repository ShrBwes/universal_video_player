/// The duration range of buffered video.
class DurationRange {
  /// The start position of this buffered range.
  final Duration start;

  /// The end position of this buffered range.
  final Duration end;

  const DurationRange(this.start, this.end);

  @override
  String toString() => 'DurationRange(start: $start, end: $end)';
}

/// Represents the state of a [UniversalVideoPlayerController].
class UniversalVideoPlayerValue {
  /// The current playback position.
  final Duration position;

  /// The total duration of the video.
  final Duration duration;

  /// Whether the video is currently playing.
  final bool isPlaying;

  /// Whether the video is currently buffering.
  final bool isBuffering;

  /// Whether the video has finished playing.
  final bool isCompleted;

  /// Whether the player is initialized and ready for playback.
  final bool isInitialized;

  /// Whether playback has encountered an error.
  final bool hasError;

  /// The error description if [hasError] is true.
  final String? errorMessage;

  /// The current volume level (0.0 to 1.0).
  final double volume;

  /// The current brightness level (0.0 to 1.0).
  final double brightness;

  /// The current playback speed multiplier (e.g. 1.0, 1.5, 2.0).
  final double playbackSpeed;

  /// Whether the video is currently in full-screen mode.
  final bool isFullScreen;

  /// The list of buffered duration ranges.
  final List<DurationRange> buffered;

  /// The aspect ratio of the video (width / height).
  final double aspectRatio;

  const UniversalVideoPlayerValue({
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isPlaying = false,
    this.isBuffering = false,
    this.isCompleted = false,
    this.isInitialized = false,
    this.hasError = false,
    this.errorMessage,
    this.volume = 1.0,
    this.brightness = 0.5,
    this.playbackSpeed = 1.0,
    this.isFullScreen = false,
    this.buffered = const [],
    this.aspectRatio = 16 / 9,
  });

  /// Returns the progress of the video from 0.0 to 1.0.
  double get progress {
    if (duration == Duration.zero) return 0.0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  /// Returns the latest buffered progress from 0.0 to 1.0.
  double get bufferedProgress {
    if (duration == Duration.zero || buffered.isEmpty) return 0.0;
    // Get the maximum end duration in the list of buffered ranges
    final maxBuffered = buffered.fold<Duration>(
      Duration.zero,
      (max, range) => range.end > max ? range.end : max,
    );
    return maxBuffered.inMilliseconds / duration.inMilliseconds;
  }

  UniversalVideoPlayerValue copyWith({
    Duration? position,
    Duration? duration,
    bool? isPlaying,
    bool? isBuffering,
    bool? isCompleted,
    bool? isInitialized,
    bool? hasError,
    String? errorMessage,
    double? volume,
    double? brightness,
    double? playbackSpeed,
    bool? isFullScreen,
    List<DurationRange>? buffered,
    double? aspectRatio,
  }) {
    return UniversalVideoPlayerValue(
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      isCompleted: isCompleted ?? this.isCompleted,
      isInitialized: isInitialized ?? this.isInitialized,
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
      volume: volume ?? this.volume,
      brightness: brightness ?? this.brightness,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      isFullScreen: isFullScreen ?? this.isFullScreen,
      buffered: buffered ?? this.buffered,
      aspectRatio: aspectRatio ?? this.aspectRatio,
    );
  }

  @override
  String toString() {
    return 'UniversalVideoPlayerValue(position: $position, duration: $duration, isPlaying: $isPlaying, isBuffering: $isBuffering, isInitialized: $isInitialized, hasError: $hasError, isFullScreen: $isFullScreen)';
  }
}

/// Helper extension to add clamp functionality to [Duration].
extension DurationClamp on Duration {
  Duration clamp(Duration min, Duration max) {
    if (this < min) return min;
    if (this > max) return max;
    return this;
  }
}
