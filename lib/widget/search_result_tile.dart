import 'package:flutter/material.dart';

import '../entity/movie.dart';
import '../page/store_movie.dart';
import '../redux/app_state.dart';
import '../redux/build_context_extension.dart';
import '../redux/selectors.dart';
import 'poster_thumbnail.dart';

class SearchResultTile extends StatelessWidget {
  final Movie movie;
  final bool isWatched;
  final VoidCallback? onReturn;

  const SearchResultTile({
    super.key,
    required this.movie,
    this.isWatched = false,
    this.onReturn,
  });

  Future<void> _openStoreMoviePage(BuildContext context) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (BuildContext context) => StoreMovie(
            key: UniqueKey(),
            movie: movie,
            isUpdate: false,
            isFromSearch: true,
          ),
        ));

    onReturn?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isSaved = context.select((AppState state) => selectIsMovieSaved(state, movie.getTmdbID()));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        color: isWatched ? colorScheme.surfaceContainerLow : colorScheme.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openStoreMoviePage(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              PosterThumbnail(posterUrl: movie.getPoster()),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.getTitle() ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            (movie.getReleased() != null && movie.getReleased()!.isNotEmpty) ? movie.getReleased()! : movie.getYear() ?? '',
                            style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                      if (movie.getRating() != null && movie.getRating()!.isNotEmpty && movie.getRating() != '0.0') ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.star_outlined,
                              size: 14,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              movie.getRating()!,
                              style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (isSaved || isWatched)
                Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isSaved)
                        Tooltip(
                          message: 'In Watchlist',
                          child: Icon(
                            Icons.bookmark_added_outlined,
                            color: colorScheme.primary,
                          ),
                        ),
                      if (isSaved && isWatched) const SizedBox(height: 8),
                      if (isWatched)
                        Tooltip(
                          message: 'Watched',
                          child: Icon(
                            Icons.visibility_outlined,
                            color: colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ));
  }
}
