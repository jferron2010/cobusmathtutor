// A video screen for one topic: the curated YouTube video
// playing inside the app, with its title and channel. Videos
// need internet. Everything else in the app works without it,
// so when a video cannot load this screen says so plainly and
// offers another try instead of leaving a broken player.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../content/videos.dart';
import '../models.dart';

/// Builds the player area for a video. The real builder makes
/// the YouTube player. Tests pass a stub so they never touch
/// the network. The builder reports back through [onReady]
/// when the player can play and through [onError] when it
/// cannot load.
typedef VideoPlayerBuilder = Widget Function({
  Key? key,
  required TopicVideo video,
  required VoidCallback onReady,
  required VoidCallback onError,
});

/// The real player builder, used everywhere outside tests.
Widget youtubeVideoPlayer({
  Key? key,
  required TopicVideo video,
  required VoidCallback onReady,
  required VoidCallback onError,
}) {
  return YoutubeVideoPlayer(
    key: key,
    video: video,
    onReady: onReady,
    onError: onError,
  );
}

/// The YouTube player for one video. Owns its controller and
/// closes it on the way out, so sound never keeps playing
/// after the screen is gone.
class YoutubeVideoPlayer extends StatefulWidget {
  final TopicVideo video;
  final VoidCallback onReady;
  final VoidCallback onError;

  const YoutubeVideoPlayer({
    super.key,
    required this.video,
    required this.onReady,
    required this.onError,
  });

  @override
  State<YoutubeVideoPlayer> createState() => _YoutubeVideoPlayerState();
}

class _YoutubeVideoPlayerState extends State<YoutubeVideoPlayer> {
  late final YoutubePlayerController _controller;
  StreamSubscription<YoutubePlayerValue>? _subscription;
  bool _reportedReady = false;
  bool _reportedError = false;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.video.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(mute: false),
      onLoadError: (_) => _reportError(),
    );
    _subscription = _controller.stream.listen(_onValue);
  }

  void _onValue(YoutubePlayerValue value) {
    if (value.hasError || value.loadError != null) {
      _reportError();
    } else if (value.isReady) {
      _reportReady();
    }
  }

  void _reportReady() {
    if (_reportedReady || _reportedError) return;
    _reportedReady = true;
    widget.onReady();
  }

  void _reportError() {
    if (_reportedError) return;
    _reportedError = true;
    widget.onError();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayer(controller: _controller);
  }
}

/// Shows the video for one lesson topic.
class VideoScreen extends StatefulWidget {
  final Lesson lesson;
  final TopicVideo video;

  /// Test seam. Null means the real YouTube player.
  final VideoPlayerBuilder? playerBuilder;

  /// How long to wait for the player before offering the
  /// offline message. A player that never becomes ready is
  /// almost always a connection problem.
  final Duration loadTimeout;

  const VideoScreen({
    super.key,
    required this.lesson,
    required this.video,
    this.playerBuilder,
    this.loadTimeout = const Duration(seconds: 25),
  });

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  bool _ready = false;
  bool _failed = false;
  int _attempt = 0;
  Timer? _timeout;

  @override
  void initState() {
    super.initState();
    _startTimeout();
  }

  void _startTimeout() {
    _timeout?.cancel();
    _timeout = Timer(widget.loadTimeout, () {
      if (mounted && !_ready && !_failed) {
        setState(() => _failed = true);
      }
    });
  }

  void _onReady() {
    _timeout?.cancel();
    if (mounted && !_ready) {
      setState(() => _ready = true);
    }
  }

  void _onError() {
    _timeout?.cancel();
    if (mounted && !_failed) {
      setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() {
      _ready = false;
      _failed = false;
      _attempt++;
    });
    _startTimeout();
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final builder = widget.playerBuilder ?? youtubeVideoPlayer;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.topic),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _failed
                ? _OfflineCard(onRetry: _retry)
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      builder(
                        key: ValueKey(_attempt),
                        video: video,
                        onReady: _onReady,
                        onError: _onError,
                      ),
                      if (!_ready)
                        const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 12),
                              Text('Loading the video'),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            video.displayTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '${video.displayChannel} on YouTube',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          const Text(
            'This video plays from YouTube and needs internet.',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}

/// Shown when a video cannot load, usually because there is
/// no connection. Points back to the parts of the app that
/// work offline and offers another try.
class _OfflineCard extends StatelessWidget {
  final VoidCallback onRetry;

  const _OfflineCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48),
            const SizedBox(height: 12),
            const Text(
              'This video needs internet.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'The lesson and the worked examples work without it.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
