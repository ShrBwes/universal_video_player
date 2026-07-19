import 'dart:io';

/// Enum representing the origin of the video source.
enum VideoSourceType {
  network,
  file,
  asset,
  youtube,
}

/// Represents a source configuration for [UniversalVideoPlayer].
class UniversalVideoSource {
  /// The path, URL, or identifier for the video.
  final String value;

  /// The type of video source.
  final VideoSourceType type;

  /// Optional HTTP headers for network video sources.
  final Map<String, String>? headers;

  /// Optional package name if loading asset from a package.
  final String? package;

  const UniversalVideoSource._({
    required this.value,
    required this.type,
    this.headers,
    this.package,
  });

  /// Creates a source from a network URL.
  factory UniversalVideoSource.network(
    String url, {
    Map<String, String>? headers,
  }) {
    return UniversalVideoSource._(
      value: url,
      type: VideoSourceType.network,
      headers: headers,
    );
  }

  /// Creates a source from a local file.
  factory UniversalVideoSource.file(File file) {
    return UniversalVideoSource._(
      value: file.path,
      type: VideoSourceType.file,
    );
  }

  /// Creates a source from an asset path.
  factory UniversalVideoSource.asset(
    String assetPath, {
    String? package,
  }) {
    return UniversalVideoSource._(
      value: assetPath,
      type: VideoSourceType.asset,
      package: package,
    );
  }

  /// Creates a source from a YouTube URL or video ID.
  factory UniversalVideoSource.youtube(String urlOrId) {
    final videoId = convertUrlToId(urlOrId) ?? urlOrId;
    return UniversalVideoSource._(
      value: videoId,
      type: VideoSourceType.youtube,
    );
  }

  /// Helper utility to convert a YouTube video URL into its corresponding ID.
  /// Returns null if the URL cannot be parsed.
  static String? convertUrlToId(String url, {bool trimWhitespaces = true}) {
    if (trimWhitespaces) {
      url = url.trim();
    }
    
    if (url.length == 11) {
      return url; // Already an ID
    }

    for (final regex in [
      RegExp(r'https?:\/\/(?:www\.|m\.)?youtube\.com\/watch\?v=([a-zA-Z0-9_-]{11})'),
      RegExp(r'https?:\/\/(?:www\.|m\.)?youtube\.com\/embed\/([a-zA-Z0-9_-]{11})'),
      RegExp(r'https?:\/\/youtu\.be\/([a-zA-Z0-9_-]{11})'),
      RegExp(r'https?:\/\/(?:www\.)?youtube-nocookie\.com\/embed\/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com\/shorts\/([a-zA-Z0-9_-]{11})'),
    ]) {
      final match = regex.firstMatch(url);
      if (match != null && match.groupCount >= 1) {
        return match.group(1);
      }
    }
    return null;
  }
}
