import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class CourseThumbnail extends StatelessWidget {
  const CourseThumbnail({super.key, required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) =>
          ColoredBox(color: scheme.surfaceContainerHighest),
      errorWidget: (context, url, error) => ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Icon(Icons.image_not_supported_outlined, color: scheme.outline),
      ),
    );
  }
}