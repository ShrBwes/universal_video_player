import 'dart:async';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart' hide DurationRange;
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../models/video_source.dart';
import '../models/video_player_value.dart';

/// Controller for managing a [UniversalVideoPlayer] instance.
/// It wraps around both [VideoPlayerController] and [YoutubePlayerController]
/// to provide a unified API interface.
class UniversalVideoPlayerController extends ValueNotifier<UniversalVideoPlayerValue> {
  /// The video source configuration.
  final UniversalVideoSource source;

  VideoPlayerController? _nativeController;
  YoutubePlayerController? _youtubeController;

  StreamSubscription<YoutubePlayerValue>? _youtubeValueSubscription;
  StreamSubscription<YoutubeVideoState>? _youtubeStateSubscription;

  bool _isDisposed = false;
  bool _isInitializing = false;

  UniversalVideoPlayerController(this.source) : super(const UniversalVideoPlayerValue());

  /// Returns the underlying native video player controller if using native video.
  VideoPlayerController? get nativeController => _nativeController;

  /// Returns the underlying youtube video player controller if using YouTube.
  YoutubePlayerController? get youtubeController => _youtubeController;

  /// Returns whether the source is a YouTube video.
  bool get isYoutube => source.type == VideoSourceType.youtube;

  /// Initializes the video player (sets up listeners and mounts controllers).
  Future<void> initialize() async {
    if (value.isInitialized || _isInitializing) return;
    _isInitializing = true;

    try {
      if (isYoutube) {
        _youtubeController = YoutubePlayerController.fromVideoId(
          videoId: source.value,
          autoPlay: false,
          params: const YoutubePlayerParams(
            showControls: false, // Hide native controls
            showFullscreenButton: false, // We handle full screen ourselves
            mute: false,
            showVideoAnnotations: false,
            enableKeyboard: false,
          ),
        );

        // Listen to state changes (playing, buffering, initialized, completed, etc)
        _youtubeValueSubscription = _youtubeController!.stream.listen(_onYoutubeValueListener);

        // Listen to position and loading/buffering fraction updates
        _youtubeStateSubscription = _youtubeController!.videoStateStream.listen(_onYoutubeStateListener);

        value = value.copyWith(
          isInitialized: true,
          duration: _youtubeController!.metadata.duration,
          isPlaying: false,
        );
      } else {
        switch (source.type) {
          case VideoSourceType.network:
            _nativeController = VideoPlayerController.networkUrl(
              Uri.parse(source.value),
              httpHeaders: source.headers ?? const {},
            );
            break;
          case VideoSourceType.file:
            _nativeController = VideoPlayerController.file(
              File(source.value),
            );
            break;
          case VideoSourceType.asset:
            _nativeController = VideoPlayerController.asset(
              source.value,
              package: source.package,
            );
            break;
          default:
            throw Exception('Unsupported video source type: ${source.type}');
        }

        await _nativeController!.initialize();
        _nativeController!.addListener(_onNativeListener);

        value = value.copyWith(
          isInitialized: true,
          duration: _nativeController!.value.duration,
          position: _nativeController!.value.position,
          aspectRatio: _nativeController!.value.aspectRatio,
          isPlaying: _nativeController!.value.isPlaying,
          volume: _nativeController!.value.volume,
        );
      }
    } catch (e) {
      value = value.copyWith(
        hasError: true,
        errorMessage: e.toString(),
      );
    } finally {
      _isInitializing = false;
    }
  }

  void _onNativeListener() {
    if (_isDisposed || _nativeController == null) return;
    
    final val = _nativeController!.value;
    value = value.copyWith(
      position: val.position,
      duration: val.duration,
      isPlaying: val.isPlaying,
      isBuffering: val.isBuffering,
      isInitialized: val.isInitialized,
      hasError: val.hasError,
      errorMessage: val.errorDescription,
      aspectRatio: val.aspectRatio,
      isCompleted: val.position >= val.duration && val.duration > Duration.zero,
      buffered: val.buffered.map((r) => DurationRange(r.start, r.end)).toList(),
    );
  }

  void _onYoutubeValueListener(YoutubePlayerValue val) {
    if (_isDisposed) return;
    
    value = value.copyWith(
      isPlaying: val.playerState == PlayerState.playing,
      isBuffering: val.playerState == PlayerState.buffering,
      isInitialized: val.playerState != PlayerState.unknown,
      isCompleted: val.playerState == PlayerState.ended,
      isFullScreen: val.fullScreenOption.enabled,
      duration: val.metaData.duration,
    );
  }

  void _onYoutubeStateListener(YoutubeVideoState state) {
    if (_isDisposed) return;

    final duration = value.duration;
    final bufferedDuration = Duration(
      milliseconds: (duration.inMilliseconds * state.loadedFraction).toInt(),
    );

    value = value.copyWith(
      position: state.position,
      buffered: [DurationRange(Duration.zero, bufferedDuration)],
    );
  }

  /// Starts or resumes video playback.
  Future<void> play() async {
    if (!value.isInitialized) return;
    if (isYoutube) {
      _youtubeController?.playVideo();
    } else {
      await _nativeController?.play();
    }
    value = value.copyWith(isPlaying: true);
  }

  /// Pauses video playback.
  Future<void> pause() async {
    if (!value.isInitialized) return;
    if (isYoutube) {
      _youtubeController?.pauseVideo();
    } else {
      await _nativeController?.pause();
    }
    value = value.copyWith(isPlaying: false);
  }

  /// Seeks to a specific [position] in the video.
  Future<void> seekTo(Duration position) async {
    if (!value.isInitialized) return;
    final target = position.clamp(Duration.zero, value.duration);
    if (isYoutube) {
      _youtubeController?.seekTo(
        seconds: target.inMilliseconds / 1000.0,
        allowSeekAhead: true,
      );
    } else {
      await _nativeController?.seekTo(target);
    }
    value = value.copyWith(position: target);
  }

  /// Sets the audio volume level (from 0.0 to 1.0).
  Future<void> setVolume(double volume) async {
    final target = volume.clamp(0.0, 1.0);
    if (isYoutube) {
      _youtubeController?.setVolume((target * 100).toInt());
    } else {
      await _nativeController?.setVolume(target);
    }
    value = value.copyWith(volume: target);
  }

  /// Sets the screen brightness level (from 0.0 to 1.0).
  void setBrightness(double brightness) {
    final target = brightness.clamp(0.0, 1.0);
    value = value.copyWith(brightness: target);
  }

  /// Sets the video playback speed (e.g. 1.0, 1.5, 2.0).
  Future<void> setPlaybackSpeed(double speed) async {
    if (!value.isInitialized) return;
    if (isYoutube) {
      _youtubeController?.setPlaybackRate(speed);
    } else {
      await _nativeController?.setPlaybackSpeed(speed);
    }
    value = value.copyWith(playbackSpeed: speed);
  }

  /// Sets the fullscreen state directly.
  void setFullScreen(bool isFullScreen) {
    if (isFullScreen != value.isFullScreen) {
      value = value.copyWith(isFullScreen: isFullScreen);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _nativeController?.removeListener(_onNativeListener);
    _nativeController?.dispose();
    _youtubeValueSubscription?.cancel();
    _youtubeStateSubscription?.cancel();
    _youtubeController?.close();
    super.dispose();
  }
}
