// lib/widgets/feed_video_widget.dart
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/feed.dart';

class FeedVideoWidget extends StatefulWidget {
  final Feed feed;
  final bool play;
  final VoidCallback onPlay;

  const FeedVideoWidget({
    required this.feed,
    required this.play,
    required this.onPlay,
    Key? key,
  }) : super(key: key);

  @override
  State<FeedVideoWidget> createState() => _FeedVideoWidgetState();
}

class _FeedVideoWidgetState extends State<FeedVideoWidget> {
  VideoPlayerController? _controller;
  Future<void>? _initializeFuture;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    // Dispose previous controller if any
    await _controller?.dispose();

    _controller = VideoPlayerController.network(widget.feed.videoUrl);
    _initializeFuture = _controller!.initialize().then((_) {
      // If this feed should be playing right after initialize, play it.
      if (mounted && widget.play) {
        _controller!.play();
      }
      setState(() {}); // update after initialize so aspect ratio is available
    }).catchError((e) {
      // handle init errors quietly
      debugPrint('Video init error: $e');
    });
  }

  @override
  void didUpdateWidget(covariant FeedVideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // If video source changed, re-init controller
    if (oldWidget.feed.videoUrl != widget.feed.videoUrl) {
      _initController();
      return;
    }

    // Play / pause based on play flag
    if (widget.play && !oldWidget.play) {
      _controller?.play();
    } else if (!widget.play && oldWidget.play) {
      _controller?.pause();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _buildLoadingOrThumbnail() {
    if ((widget.feed.thumbnail ?? '').isNotEmpty) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Image.network(
          widget.feed.thumbnail!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image)),
        ),
      );
    } else {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(child: CircularProgressIndicator()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // If controller not yet initialized, show thumbnail or loader
    if (_controller == null || _initializeFuture == null) {
      return GestureDetector(
        onTap: widget.onPlay,
        child: _buildLoadingOrThumbnail(),
      );
    }

    return FutureBuilder(
      future: _initializeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return GestureDetector(
            onTap: widget.onPlay,
            child: _buildLoadingOrThumbnail(),
          );
        }

        // controller is initialized
        final controller = _controller!;
        final aspect = controller.value.aspectRatio > 0
            ? controller.value.aspectRatio
            : 16 / 9;

        return GestureDetector(
          onTap: widget.onPlay,
          child: AspectRatio(
            aspectRatio: aspect,
            child: Stack(
              fit: StackFit.expand,
              children: [
                VideoPlayer(controller),
                // Show a translucent overlay + play icon when paused
                if (!controller.value.isPlaying)
                  Container(
                    color: Colors.black45,
                    child: const Center(
                      child: Icon(Icons.play_circle_outline,
                          size: 64, color: Colors.white),
                    ),
                  ),
                // small control button (play/pause)
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: IconButton(
                    icon: Icon(controller.value.isPlaying
                        ? Icons.pause_circle
                        : Icons.play_circle),
                    color: Colors.white,
                    iconSize: 36,
                    onPressed: () {
                      if (controller.value.isPlaying) {
                        controller.pause();
                      } else {
                        // when user presses here, call widget.onPlay so HomeController sets currentlyPlaying
                        widget.onPlay();
                        controller.play();
                      }
                    },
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
