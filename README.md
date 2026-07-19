# Universal Video Player

A premium, highly customizable, and unified video player package for Flutter. It supports playing videos from YouTube, network links, local files, and assets using a single unified controller and interface, complete with native controls, volume/brightness/seeking gesture overlays, and glassmorphic premium UI designs.

## Supported Platforms 📱

| Platform | Supported | Min. SDK / OS Version |
|---|---|---|
| **Android** | ✅ | API 21+ |
| **iOS** | ✅ | iOS 12.0+ |
| **Web** | ✅ | Chrome, Safari, Firefox, Edge |

---

## Features

- **Unified Controller & UI**: Streamline YouTube and native/file video players under a single interface (`UniversalVideoPlayerController`).
- **Flexible Sources**: Support YouTube links (standard, mobile, embeds, shorts, raw IDs), remote network files, local filesystem files, and bundled app assets.
- **Glassmorphic HUD controls**: A premium dark-mode controls overlay with standard and custom buttons (play/pause/replay, skip backward/forward 10s, progress indicator bar, playback speed selector, volume/mute button, and brightness toggles).
- **Advanced Gestures**:
  - Double tap left/right edges to skip backward/forward 10s.
  - Horizontal drag anywhere on screen to scrub through the video.
  - Vertical drag on left side to adjust screen brightness.
  - Vertical drag on right side to adjust volume.
- **Fully Customizable Themes**: Easily customize primary/secondary colors, text styles, icons, animations, and auto-hide overlay durations.

---

## Installation

Add `universal_video_player` to your `pubspec.yaml` dependencies:

```yaml
dependencies:
  universal_video_player: ^0.0.1
```

or run `flutter pub add universal_video_player`. A single import exposes every controller, model, theme, and widget:

```dart
import 'package:universal_video_player/universal_video_player.dart';
```

---

## Quick Start

Initialize and play any video in a few lines of code:

```dart
import 'package:flutter/material.dart';
import 'package:universal_video_player/universal_video_player.dart';

Widget build(BuildContext context) {
  return UniversalVideoPlayer(
    source: UniversalVideoSource.youtube('https://youtu.be/dQw4w9WgXcQ'),
    title: 'Rick Astley - Never Gonna Give You Up',
  );
}
```

---

## Getting Started

### Platform Configuration

#### Android
To support local file paths, make sure your app requests storage permissions if reading from user directories.

#### iOS
To play network videos on iOS, allow arbitrary loads in your `ios/Runner/Info.plist`:
```xml
<key>NSAppTransportSecurity</key>
<dict>
  <key>NSAllowsArbitraryLoads</key>
  <true/>
</dict>
```

---

## Usage

Here is a basic example showing how to initialize the player with different sources:

```dart
import 'package:flutter/material.dart';
import 'package:universal_video_player/universal_video_player.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late UniversalVideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    // Initialize with a YouTube link, Network URL, Asset path, or File path
    _controller = UniversalVideoPlayerController(
      UniversalVideoSource.youtube('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Universal Video Player')),
      body: Center(
        child: UniversalVideoPlayer(
          controller: _controller,
          title: 'Never Gonna Give You Up (Rickroll)',
        ),
      ),
    );
  }
}
```

---

## Configuration API

### Video Sources
Create sources using the factory constructors of `UniversalVideoSource`:

```dart
// YouTube Source (Accepts all standard URL formats, shorts, embeds, and raw IDs)
final youtube = UniversalVideoSource.youtube('https://youtu.be/dQw4w9WgXcQ');

// Network Video Stream Source
final network = UniversalVideoSource.network('https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4');

// Local Asset Source
final asset = UniversalVideoSource.asset('assets/videos/sample.mp4');

// Local Storage File Source
final file = UniversalVideoSource.file('/storage/emulated/0/Download/video.mp4');
```

### Unified Controller API
Manage video state and playback programmatically with `UniversalVideoPlayerController`:

```dart
// Play, Pause, and Replay controls
_controller.play();
_controller.pause();
_controller.seekTo(const Duration(seconds: 45));

// Volume & Brightness adjustments
_controller.setVolume(0.8);      // 0.0 to 1.0
_controller.setBrightness(0.6);  // 0.0 to 1.0

// Playback Speed
_controller.setPlaybackSpeed(1.5); // 0.25x to 2.0x
```

### Premium Visual Customization
Change colors, icons, and behavior settings by passing a `UniversalVideoPlayerTheme`:

```dart
UniversalVideoPlayer(
  controller: _controller,
  theme: const UniversalVideoPlayerTheme(
    primaryColor: Color(0xFF00D2FF), // Neon Blue
    secondaryColor: Color(0x6600D2FF),
    iconColor: Colors.white,
    autoHideControlsDuration: Duration(seconds: 4),
    // Customize icons
    playIcon: Icons.play_arrow_rounded,
    pauseIcon: Icons.pause_rounded,
    volumeHighIcon: Icons.volume_up_rounded,
    volumeMuteIcon: Icons.volume_off_rounded,
  ),
)
```
