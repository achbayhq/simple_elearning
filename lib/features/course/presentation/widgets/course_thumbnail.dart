import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Bernilai `false` hanya di widget test: cached_network_image membutuhkan
/// plugin platform yang tidak tersedia di `flutter test`.
final thumbnailEnabledProvider = Provider<bool>((ref) => true);

class CourseThumbnail extends ConsumerWidget {
  const CourseThumbnail({super.key, required this.url});
  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(color: scheme.surfaceContainerHighest);

    if (!ref.watch(thumbnailEnabledProvider)) return placeholder;

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => placeholder,
      errorWidget: (context, url, error) => ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Icon(Icons.image_not_supported_outlined, color: scheme.outline),
      ),
    );
  }
}