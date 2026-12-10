import 'package:chewie/chewie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';

enum _PlayerStatus { loading, ready, error }

/// Menampilkan video dari [controller].
///
/// Kepemilikan: [controller] dibuat dan di-dispose oleh provider. View ini
/// hanya meng-initialize-nya dan men-dispose ChewieController miliknya sendiri.
/// Video juga di-pause otomatis ketika aplikasi masuk background.
class VideoPlayerView extends StatefulWidget {
  const VideoPlayerView({
    super.key,
    required this.controller,
    required this.onRetry,
  });

  final VideoPlayerController controller;
  final VoidCallback onRetry;

  @override
  State<VideoPlayerView> createState() => _VideoPlayerViewState();
}

class _VideoPlayerViewState extends State<VideoPlayerView>
    with WidgetsBindingObserver {
  static const _loadError =
      'Video tidak dapat dimuat. Periksa koneksi internet Anda lalu coba lagi.';
  static const _playbackError =
      'Terjadi kesalahan saat memutar video. Silakan coba lagi.';

  ChewieController? _chewie;
  _PlayerStatus _status = _PlayerStatus.loading;
  String _errorMessage = _loadError;

  VideoPlayerController get _video => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _video.addListener(_onVideoChanged);
    _initialize();
  }

    Future<void> _initialize() async {
    try {
      // Controller milik provider bisa sudah ter-initialize jika view
      // dibuat ulang; jangan initialize lagi agar posisi tidak kembali ke 0.
      final alreadyInitialized = _video.value.isInitialized;
      if (!alreadyInitialized) await _video.initialize();
      if (!mounted) return;

      _chewie = ChewieController(
        videoPlayerController: _video,
        autoPlay: !alreadyInitialized,
        aspectRatio: _video.value.aspectRatio,
      );
      setState(() => _status = _PlayerStatus.ready);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _loadError;
        _status = _PlayerStatus.error;
      });
    }
  }

  /// Menangkap error saat video sedang diputar (mis. koneksi terputus).
  void _onVideoChanged() {
    if (_status == _PlayerStatus.ready && _video.value.hasError) {
      setState(() {
        _errorMessage = _playbackError;
        _status = _PlayerStatus.error;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused &&
        _status == _PlayerStatus.ready &&
        _video.value.isPlaying) {
      _video.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _video.removeListener(_onVideoChanged);
    _chewie?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    switch (_status) {
      case _PlayerStatus.loading:
        return const LoadingView(message: 'Memuat video...');
      case _PlayerStatus.error:
        return ErrorView(
          message: _errorMessage,
          icon: Icons.videocam_off_outlined,
          onRetry: widget.onRetry,
        );
      case _PlayerStatus.ready:
        return ColoredBox(
          color: Colors.black,
          child: Chewie(controller: _chewie!),
        );
    }
  }
}