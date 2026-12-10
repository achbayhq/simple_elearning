import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../../course/domain/entities/lesson.dart';

/// Satu controller per lesson. Di-dispose otomatis ketika tidak ada lagi
/// yang memakainya (halaman ditutup atau lesson diganti).
final videoControllerProvider =
    Provider.autoDispose.family<VideoPlayerController, Lesson>((ref, lesson) {
  final controller = VideoPlayerController.networkUrl(
    Uri.parse(lesson.videoUrl),
  );
  ref.onDispose(controller.dispose);
  return controller;
});