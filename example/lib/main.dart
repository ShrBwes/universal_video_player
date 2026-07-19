import 'package:flutter/material.dart';
import 'package:universal_video_player/universal_video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Universal Video Player Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE50914),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        useMaterial3: true,
      ),
      home: const VideoDashboardScreen(),
    );
  }
}

class VideoDashboardScreen extends StatefulWidget {
  const VideoDashboardScreen({super.key});

  @override
  State<VideoDashboardScreen> createState() => _VideoDashboardScreenState();
}

class _VideoDashboardScreenState extends State<VideoDashboardScreen> {
  // Video Sources
  static final _youtubeSource = UniversalVideoSource.youtube(
    'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
  );
  static final _networkSource = UniversalVideoSource.network(
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  );
  static final _assetSource = UniversalVideoSource.asset(
    'assets/videos/sample.mp4',
  );

  late UniversalVideoPlayerController _controller;
  UniversalVideoSource _selectedSource = _youtubeSource;
  String _videoTitle = 'Rick Astley - Never Gonna Give You Up (YouTube)';

  // Theme State
  UniversalVideoPlayerTheme _playerTheme = const UniversalVideoPlayerTheme();
  String _themeName = 'Cyberpunk Red';

  double _currentBrightness = 0.5;

  @override
  void initState() {
    super.initState();
    _controller = UniversalVideoPlayerController(_selectedSource);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _switchSource(UniversalVideoSource source, String title) {
    if (_selectedSource.value == source.value) return;

    setState(() {
      _selectedSource = source;
      _videoTitle = title;

      // Dispose old controller and create a new one
      _controller.dispose();
      _controller = UniversalVideoPlayerController(source);
    });
  }

  void _updateTheme(String themeName) {
    setState(() {
      _themeName = themeName;
      switch (themeName) {
        case 'Cyberpunk Red':
          _playerTheme = const UniversalVideoPlayerTheme(
            primaryColor: Color(0xFFE50914),
            secondaryColor: Color(0x80FFFFFF),
          );
          break;
        case 'Neon Blue':
          _playerTheme = const UniversalVideoPlayerTheme(
            primaryColor: Color(0xFF00D2FF),
            secondaryColor: Color(0x6600D2FF),
          );
          break;
        case 'Sleek Minimalist':
          _playerTheme = const UniversalVideoPlayerTheme(
            primaryColor: Colors.white,
            secondaryColor: Colors.white38,
          );
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Universal Video Player',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF131722),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Video Player Container
            Container(
              color: Colors.black,
              child: UniversalVideoPlayer(
                key: ValueKey(_selectedSource.value),
                controller: _controller,
                theme: _playerTheme,
                title: _videoTitle,
                initialBrightness: _currentBrightness,
                onBrightnessChanged: (brightness) {
                  setState(() {
                    _currentBrightness = brightness;
                  });
                },
              ),
            ),

            // Controls and Customizer Dashboard
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title and metadata
                  Text(
                    _videoTitle,
                    style: const TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    'Source Type: ${_selectedSource.type.name.toUpperCase()}',
                    style: const TextStyle(
                      fontSize: 12.0,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 20.0),

                  // Source switcher card
                  _buildSectionHeader('SELECT VIDEO SOURCE'),
                  const SizedBox(height: 10.0),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSourceCard(
                          title: 'Rickroll (YouTube)',
                          icon: Icons.video_library_rounded,
                          isSelected: _selectedSource == _youtubeSource,
                          onTap: () => _switchSource(
                            _youtubeSource,
                            'Rick Astley - Never Gonna Give You Up (YouTube)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: _buildSourceCard(
                          title: 'Butterfly (Network)',
                          icon: Icons.cloud_queue_rounded,
                          isSelected: _selectedSource == _networkSource,
                          onTap: () => _switchSource(
                            _networkSource,
                            'Butterfly Demo (Network MP4 Video)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: _buildSourceCard(
                          title: 'Sample (Asset)',
                          icon: Icons.folder_rounded,
                          isSelected: _selectedSource == _assetSource,
                          onTap: () => _switchSource(
                            _assetSource,
                            'Sample Video (Bundled Asset)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24.0),

                  // Theme Selector card
                  _buildSectionHeader('CHOOSE STYLE & THEME'),
                  const SizedBox(height: 10.0),
                  Row(
                    children: [
                      Expanded(
                        child: _buildThemeButton(
                          'Cyberpunk Red',
                          const Color(0xFFE50914),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: _buildThemeButton(
                          'Neon Blue',
                          const Color(0xFF00D2FF),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: _buildThemeButton(
                          'Sleek Minimalist',
                          Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32.0),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.bold,
        color: Colors.white38,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildSourceCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE50914).withValues(alpha: 0.15)
              : const Color(0xFF131722),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFE50914)
                : Colors.white10,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFFE50914) : Colors.white38,
              size: 24.0,
            ),
            const SizedBox(height: 6.0),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 11.0,
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeButton(String name, Color color) {
    final isSelected = _themeName == name;
    return InkWell(
      onTap: () => _updateTheme(name),
      borderRadius: BorderRadius.circular(8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white12 : Colors.transparent,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(
            color: isSelected ? color : Colors.white10,
            width: 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 12.0,
              height: 12.0,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8.0),
            Text(
              name.split(' ').last,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white60,
                fontSize: 12.0,
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
