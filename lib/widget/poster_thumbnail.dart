import 'package:flutter/material.dart';

class PosterThumbnail extends StatelessWidget {
  final String? posterUrl;

  const PosterThumbnail({
    super.key,
    required this.posterUrl,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasValidUrl = posterUrl != null && posterUrl!.isNotEmpty && posterUrl != 'N/A';

    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: SizedBox(
        width: 85,
        height: 128,
        child: hasValidUrl
            ? Image.network(
                posterUrl!,
                width: 85,
                height: 128,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded) {
                    return child;
                  }
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: Icon(
                          Icons.movie_outlined,
                          size: 28,
                          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: frame == null ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        child: child,
                      ),
                    ],
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: colorScheme.onSurfaceVariant,
                      size: 28,
                    ),
                  );
                },
              )
            : Center(
                child: Icon(
                  Icons.movie_outlined,
                  size: 28,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }
}
