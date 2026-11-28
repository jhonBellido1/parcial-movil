import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class VideoPost {
  const VideoPost({
    required this.author,
    required this.caption,
    required this.videoUrl,
    required this.likes,
    required this.comments,
  });

  final String author;
  final String caption;
  final String videoUrl;
  final int likes;
  final int comments;
}

const demoVideoPosts = [
  VideoPost(
    author: 'luna.crea',
    caption: 'Un instante de calma entre flores. 🌼',
    videoUrl:
        'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
    likes: 1243,
    comments: 86,
  ),
  VideoPost(
    author: 'viernes.visual',
    caption: 'Un viernes para desconectar y disfrutar. ✨',
    videoUrl:
        'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/friday.mp4',
    likes: 982,
    comments: 42,
  ),
  VideoPost(
    author: 'cine.abierto',
    caption: 'Pequeños pasos, grandes aventuras. 🎬',
    videoUrl:
        'https://raw.githubusercontent.com/mdn/shared-assets/main/videos/sintel-short.mp4',
    likes: 2361,
    comments: 117,
  ),
  VideoPost(
    author: 'blender.studio',
    caption: 'Una mirada al futuro. 🤖',
    videoUrl:
        'https://raw.githubusercontent.com/mdn/shared-assets/main/videos/tears-of-steel-battle-clip-medium.mp4',
    likes: 3104,
    comments: 203,
  ),
];

class VideoFeedPage extends StatefulWidget {
  const VideoFeedPage({
    required this.post,
    required this.isActive,
    super.key,
  });

  final VideoPost post;
  final bool isActive;

  @override
  State<VideoFeedPage> createState() => _VideoFeedPageState();
}

class _VideoFeedPageState extends State<VideoFeedPage> {
  late final VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _hasError = false;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.post.videoUrl),
    );
    unawaited(_initializeVideo());
  }

  @override
  void didUpdateWidget(covariant VideoFeedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      unawaited(_synchronizePlayback());
    }
  }

  Future<void> _initializeVideo() async {
    try {
      await _controller.initialize();
      await _controller.setLooping(true);
      if (!mounted) return;
      setState(() => _isInitialized = true);
      await _synchronizePlayback();
    } on PlatformException {
      if (mounted) setState(() => _hasError = true);
    }
  }

  Future<void> _synchronizePlayback() async {
    if (!_isInitialized) return;
    try {
      if (widget.isActive) {
        await _controller.play();
      } else {
        await _controller.pause();
      }
      if (mounted) {
        setState(() => _isPlaying = widget.isActive);
      }
    } on PlatformException {
      if (mounted) setState(() => _hasError = true);
    }
  }

  Future<void> _togglePlayback() async {
    if (!_isInitialized || !widget.isActive) return;
    try {
      if (_controller.value.isPlaying) {
        await _controller.pause();
      } else {
        await _controller.play();
      }
      if (mounted) {
        setState(() => _isPlaying = _controller.value.isPlaying);
      }
    } on PlatformException {
      if (mounted) setState(() => _hasError = true);
    }
  }

  void _showComments() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF171717),
      builder: (context) => SafeArea(
        child: SizedBox(
          height: 220,
          width: double.infinity,
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text(
                '${widget.post.comments} comentarios',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(color: Colors.white24, height: 28),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Los comentarios de este video aparecerán aquí.',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareVideo() async {
    await Clipboard.setData(ClipboardData(text: widget.post.videoUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Enlace del video copiado.')),
    );
  }

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: _togglePlayback,
          child: ColoredBox(
            color: const Color(0xFF111111),
            child: _buildVideo(),
          ),
        ),
        if (!_isPlaying && _isInitialized && !_hasError)
          const Center(
            child: Icon(
              Icons.play_arrow_rounded,
              size: 88,
              color: Colors.white70,
            ),
          ),
        if (_isPlaying)
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent, Colors.black26],
                    stops: [0, 0.48, 1],
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          left: 16,
          right: 88,
          bottom: 34,
          child: _buildCaption(context),
        ),
        Positioned(
          right: 12,
          bottom: 28,
          child: _buildActions(),
        ),
      ],
    );
  }

  Widget _buildVideo() {
    if (_hasError) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 44, color: Colors.white),
              SizedBox(height: 8),
              Text(
                'No se pudo cargar el video. Revisa tu conexión.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    }
    if (!_isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final size = _controller.value.size;
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: VideoPlayer(_controller),
      ),
    );
  }

  Widget _buildCaption(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '@${widget.post.author}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            shadows: const [Shadow(blurRadius: 8, color: Colors.black)],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.post.caption,
          style: const TextStyle(
            color: Colors.white,
            shadows: [Shadow(blurRadius: 8, color: Colors.black)],
          ),
        ),
        const SizedBox(height: 10),
        const Row(
          children: [
            Icon(Icons.music_note, size: 16, color: Colors.white),
            SizedBox(width: 6),
            Text(
              'Sonido original',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _VideoAction(
          icon: _isLiked ? Icons.favorite : Icons.favorite_border,
          label: '${widget.post.likes + (_isLiked ? 1 : 0)}',
          color: _isLiked ? Colors.pinkAccent : Colors.white,
          onPressed: () => setState(() => _isLiked = !_isLiked),
        ),
        const SizedBox(height: 20),
        _VideoAction(
          icon: Icons.mode_comment_outlined,
          label: '${widget.post.comments}',
          onPressed: _showComments,
        ),
        const SizedBox(height: 20),
        _VideoAction(
          icon: Icons.share_outlined,
          label: 'Compartir',
          onPressed: _shareVideo,
        ),
      ],
    );
  }
}

class _VideoAction extends StatelessWidget {
  const _VideoAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = Colors.white,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          onPressed: onPressed,
          icon: Icon(icon, color: color, size: 34),
          tooltip: label,
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            shadows: [Shadow(blurRadius: 8, color: Colors.black)],
          ),
        ),
      ],
    );
  }
}
