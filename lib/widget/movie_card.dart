import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:movies_watcher_fschmatz/widget/runtime_chip.dart';

import '../entity/movie.dart';
import '../page/movie_details.dart';
import '../service/movie_service.dart';
import '../util/app_constants.dart';
import 'favorite_chip.dart';

class MovieCard extends StatefulWidget {
  @override
  State<MovieCard> createState() => _MovieCardState();

  final Movie movie;
  final bool? isFromWatched;
  final bool showMovieName;
  final bool showRuntimeChip;
  final bool formatRuntime;
  final int gridSize;

  const MovieCard({
    super.key,
    required this.movie,
    this.isFromWatched,
    required this.showMovieName,
    required this.showRuntimeChip,
    this.formatRuntime = false,
    this.gridSize = 3,
  });
}

class _MovieCardState extends State<MovieCard> {
  MovieService movieService = MovieService();
  Movie movie = Movie();
  late BorderRadius posterBorder;
  BorderRadius cardBorder = BorderRadius.circular(AppConstants.posterBorderRadius);
  late Uint8List? imageBytes;
  Image? posterImage;

  @override
  void initState() {
    super.initState();

    movie = widget.movie;
    _loadPosterImage();
    _loadBorders();
  }

  @override
  void didUpdateWidget(MovieCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.movie != widget.movie) {
      movie = widget.movie;
      if (oldWidget.movie.getPoster() != widget.movie.getPoster()) {
        _loadPosterImage();
      }
    }

    if (oldWidget.showMovieName != widget.showMovieName) {
      _loadBorders();
    }
  }

  void _loadBorders() {
    bool showName = widget.showMovieName;
    Radius bottomWithName = Radius.circular(2);

    posterBorder = showName
        ? BorderRadius.only(
            topLeft: Radius.circular(AppConstants.posterBorderRadius),
            topRight: Radius.circular(AppConstants.posterBorderRadius),
            bottomLeft: bottomWithName,
            bottomRight: bottomWithName)
        : BorderRadius.circular(AppConstants.posterBorderRadius);
  }

  void _loadPosterImage() {
    imageBytes = movie.posterBytes;
    posterImage = imageBytes != null
        ? Image.memory(
            imageBytes!,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            cacheWidth: 350,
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
                      size: 30,
                      color: Theme.of(context).hintColor.withValues(alpha: 0.4),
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
                  Icons.movie_outlined,
                  size: 30,
                  color: Theme.of(context).hintColor,
                ),
              );
            },
          )
        : null;
  }

  void navigateToDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovieDetails(
          movie: movie,
          isFromWatched: widget.isFromWatched,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = widget.gridSize > 3 ? theme.textTheme.labelSmall : theme.textTheme.labelMedium;
    final double topNamePadding = widget.gridSize > 3 ? 6 : 8;
    final double leftNamePadding = widget.gridSize > 3 ? 8 : 10;

    return Card.filled(
      margin: const EdgeInsets.all(4),
      shape: RoundedRectangleBorder(
        borderRadius: cardBorder,
        side: widget.showMovieName ? BorderSide.none : BorderSide(color: theme.colorScheme.outlineVariant.withAlpha(150), width: 0),
      ),
      color: theme.colorScheme.surfaceContainerHighest,
      child: InkWell(
        borderRadius: cardBorder,
        onTap: navigateToDetails,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 2 / 3,
                  child: (posterImage == null)
                      ? SizedBox(
                          width: double.infinity,
                          child: Icon(
                            Icons.movie_outlined,
                            size: 30,
                            color: theme.hintColor,
                          ),
                        )
                      : SizedBox(
                          width: double.infinity,
                          child: ClipRRect(
                            borderRadius: posterBorder,
                            child: posterImage,
                          ),
                        ),
                ),
                if (movie.getRuntime() != null && widget.showRuntimeChip)
                  RuntimeChip(
                    runtime: movie.getRuntime()!,
                    showMovieName: widget.showMovieName,
                    formatRuntime: widget.formatRuntime,
                    gridSize: widget.gridSize,
                  ),
                if (movie.isFavorite() && !(widget.isFromWatched ?? false)) FavoriteChip(gridSize: widget.gridSize),
              ],
            ),
            if (widget.showMovieName)
              Flexible(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(leftNamePadding, topNamePadding, 8, 0),
                  child: Text(
                    movie.getTitle()!,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: labelStyle?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
