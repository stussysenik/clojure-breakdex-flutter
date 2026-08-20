import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class MoveVideoPlayer extends StatefulWidget {
  const MoveVideoPlayer({
    required this.videoPath,
    this.aspectRatio = 16 / 9,
    super.key,
  });

  final String videoPath;
  final double aspectRatio;

  @override
  State<MoveVideoPlayer> createState() => _MoveVideoPlayerState();
}

class _MoveVideoPlayerState extends State<MoveVideoPlayer> {
  VideoPlayerController? _controller;
  Object? _error;
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didUpdateWidget(covariant MoveVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoPath != widget.videoPath) {
      _disposeController();
      _initializeController();
    }
  }

  Future<void> _initializeController() async {
    setState(() {
      _error = null;
      _initializing = true;
    });

    try {
      final controller = _buildController(widget.videoPath);
      _controller = controller;
      await controller.setLooping(true);
      await controller.initialize();
      if (!mounted || _controller != controller) {
        controller.dispose();
        return;
      }
      setState(() {
        _initializing = false;
      });
    } catch (error) {
      final controller = _controller;
      _controller = null;
      controller?.dispose();
      if (!mounted) return;
      setState(() {
        _error = error;
        _initializing = false;
      });
    }
  }

  VideoPlayerController _buildController(String path) {
    if (path.startsWith('assets/')) {
      return VideoPlayerController.asset(path);
    }

    final uri = Uri.tryParse(path);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      return VideoPlayerController.networkUrl(uri);
    }

    final file = File(path);
    if (!file.existsSync()) {
      throw ArgumentError.value(path, 'videoPath', 'Video file was not found.');
    }
    return VideoPlayerController.file(file);
  }

  void _togglePlayback() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
    setState(() {});
  }

  void _disposeController() {
    final controller = _controller;
    _controller = null;
    controller?.dispose();
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(20);
    final controller = _controller;

    return ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: borderRadius,
        ),
        child: AspectRatio(
          // The tile always honors the declared frame ratio (16:9 by default)
          // and cover-crops the video inside it (sibling video_player_widget
          // pattern). A portrait source must not stretch the tile to its own
          // aspect: beyond looking wrong, the Texture would cover the card's
          // controls and the iOS semantics tree drops the covered nodes.
          aspectRatio: widget.aspectRatio,
          child: controller?.value.isInitialized == true
              ? AnimatedBuilder(
                  animation: controller!,
                  builder: (context, _) {
                    final size = controller.value.size;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRect(
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: size.width,
                              height: size.height,
                              child: VideoPlayer(controller),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _togglePlayback,
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: FilledButton.tonalIcon(
                            key: const Key('move-video-toggle'),
                            onPressed: _togglePlayback,
                            icon: Icon(
                              controller.value.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(
                              controller.value.isPlaying ? 'Pause' : 'Play',
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                )
              : _VideoPlaceholder(
                  initializing: _initializing,
                  hasError: _error != null,
                ),
        ),
      ),
    );
  }
}

class _VideoPlaceholder extends StatelessWidget {
  const _VideoPlaceholder({
    required this.initializing,
    required this.hasError,
  });

  final bool initializing;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (initializing)
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.6),
              )
            else
              Icon(
                Icons.video_library_outlined,
                size: 30,
                color: colorScheme.primary,
              ),
            const SizedBox(height: 12),
            Text(
              initializing ? 'Loading video...' : 'Video unavailable here.',
              key: hasError ? const Key('move-video-error') : null,
              style: Theme.of(context).textTheme.titleSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
