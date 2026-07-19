import 'package:flutter_test/flutter_test.dart';
import 'package:universal_video_player/universal_video_player.dart';

void main() {
  group('YouTube URL Parser Tests', () {
    test('Parse standard desktop video URL', () {
      const url = 'https://www.youtube.com/watch?v=dQw4w9WgXcQ';
      final id = UniversalVideoSource.convertUrlToId(url);
      expect(id, 'dQw4w9WgXcQ');
    });

    test('Parse mobile video URL', () {
      const url = 'https://m.youtube.com/watch?v=dQw4w9WgXcQ';
      final id = UniversalVideoSource.convertUrlToId(url);
      expect(id, 'dQw4w9WgXcQ');
    });

    test('Parse embed video URL', () {
      const url = 'https://www.youtube.com/embed/dQw4w9WgXcQ';
      final id = UniversalVideoSource.convertUrlToId(url);
      expect(id, 'dQw4w9WgXcQ');
    });

    test('Parse short link URL', () {
      const url = 'https://youtu.be/dQw4w9WgXcQ';
      final id = UniversalVideoSource.convertUrlToId(url);
      expect(id, 'dQw4w9WgXcQ');
    });

    test('Parse youtube shorts URL', () {
      const url = 'https://youtube.com/shorts/dQw4w9WgXcQ';
      final id = UniversalVideoSource.convertUrlToId(url);
      expect(id, 'dQw4w9WgXcQ');
    });

    test('Parse raw video ID', () {
      const url = 'dQw4w9WgXcQ';
      final id = UniversalVideoSource.convertUrlToId(url);
      expect(id, 'dQw4w9WgXcQ');
    });

    test('Return null for invalid URLs', () {
      const url = 'https://google.com';
      final id = UniversalVideoSource.convertUrlToId(url);
      expect(id, isNull);
    });
  });

  group('UniversalVideoPlayerValue Calculations', () {
    test('Progress is 0.0 when duration is zero', () {
      const val = UniversalVideoPlayerValue(
        position: Duration(seconds: 5),
        duration: Duration.zero,
      );
      expect(val.progress, 0.0);
    });

    test('Progress is calculated correctly', () {
      const val = UniversalVideoPlayerValue(
        position: Duration(seconds: 15),
        duration: Duration(seconds: 60),
      );
      expect(val.progress, 0.25);
    });

    test('Buffered progress is 0.0 when list is empty', () {
      const val = UniversalVideoPlayerValue(
        duration: Duration(seconds: 60),
        buffered: [],
      );
      expect(val.bufferedProgress, 0.0);
    });

    test('Buffered progress is calculated correctly using maximum range end', () {
      const val = UniversalVideoPlayerValue(
        duration: Duration(seconds: 100),
        buffered: [
          DurationRange(Duration.zero, Duration(seconds: 30)),
          DurationRange(Duration(seconds: 40), Duration(seconds: 75)),
        ],
      );
      expect(val.bufferedProgress, 0.75);
    });
  });
}
