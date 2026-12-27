import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../entity/movie.dart';
import 'search_result_tile.dart';

class MovieListTabView extends StatelessWidget {
  final bool loading;
  final List<Movie> movies;
  final Set<int> watchedTmdbIds;
  final VoidCallback? onMovieSaved;

  const MovieListTabView({
    super.key,
    required this.loading,
    required this.movies,
    this.watchedTmdbIds = const {},
    this.onMovieSaved,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (movies.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.builder(
      primary: false,
      scrollCacheExtent: const ScrollCacheExtent.pixels(800),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return SearchResultTile(
          key: ValueKey(movie.getTmdbID()),
          movie: movie,
          isWatched: watchedTmdbIds.contains(movie.getTmdbID()),
          onReturn: onMovieSaved,
        );
      },
    );
  }
}
