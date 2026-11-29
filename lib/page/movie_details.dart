import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../entity/movie.dart';
import '../redux/app_state.dart';
import '../redux/build_context_extension.dart';
import '../redux/selectors.dart';
import '../service/movie_service.dart';
import '../util/app_constants.dart';
import '../util/utils_functions.dart';
import '../util/widget/section_segmented_widget_list.dart';
import '../widget/info_chip_movie_details.dart';
import '../widget/movie_detail_tile.dart';
import 'store_movie.dart';

class MovieDetails extends StatefulWidget {
  final Movie movie;
  final bool? isFromWatched;

  const MovieDetails({
    super.key,
    required this.movie,
    this.isFromWatched,
  });

  @override
  State<MovieDetails> createState() => _MovieDetailsState();
}

class _MovieDetailsState extends State<MovieDetails> {
  late Movie movie;
  ImageProvider? _posterProvider;
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    movie = widget.movie;
    _initPosterProvider();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final scrolled = _scrollController.hasClients && _scrollController.offset > 20;
    if (scrolled != _isScrolled) {
      setState(() {
        _isScrolled = scrolled;
      });
    }
  }

  void _initPosterProvider() {
    final posterUrl = movie.getPoster();
    if (posterUrl != null && posterUrl.isNotEmpty) {
      if (posterUrl.startsWith('http')) {
        _posterProvider = NetworkImage(posterUrl);
      } else {
        try {
          _posterProvider = MemoryImage(base64Decode(posterUrl));
        } catch (e) {
          _posterProvider = null;
        }
      }
    } else {
      _posterProvider = null;
    }
  }

  Future<void> _delete() async {
    await MovieService().deleteMovie(movie);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _markWatched() async {
    await MovieService().setWatched(movie);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _markNotWatched() async {
    await MovieService().setNotWatched(movie);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _toggleFavorite() async {
    await MovieService().toggleFavorite(movie);
    if (mounted) setState(() {});
  }

  Future<void> _openEditPage(BuildContext context) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (BuildContext context) => StoreMovie(
            movie: movie,
            isUpdate: true,
            isFromSearch: false,
          ),
        ));

    if (mounted) {
      Movie? updatedMovie = await MovieService().getMovieById(movie.getId()!);
      if (updatedMovie != null) {
        setState(() {
          movie = updatedMovie;
          _initPosterProvider();
        });
      }
    }
  }

  List<Widget> _buildDetailTiles() {
    final tiles = [
      (title: "Director", value: movie.getDirector(), icon: Icons.person_outline),
      (title: "Released", value: movie.getReleased(), icon: Icons.calendar_month_outlined),
      (title: "Country", value: movie.getCountry(), icon: Icons.public_outlined),
      (title: "Added", value: movie.formattedDateAdded, icon: Icons.library_add_outlined),
      if (movie.isMovieWatched()) (title: "Watched", value: movie.formattedDateWatched, icon: Icons.visibility_outlined),
    ];

    return tiles
        .map((tile) => MovieDetailTile(
              title: tile.title,
              value: tile.value,
              icon: tile.icon,
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final posterProvider = _posterProvider;
    final formatRuntime = context.select((AppState state) => selectParameterValueByKeyAsBoolean(state, AppConstants.formatRuntimeAppParameter));
    final showBlurredBackground = context.select(
      (AppState state) => selectParameterValueByKeyAsBoolean(state, AppConstants.showBlurredBackgroundOnDetailsAppParameter, defaultValue: true),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: AnimatedOpacity(
          opacity: _isScrolled ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Text(
            movie.getTitle() ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        backgroundColor: _isScrolled ? theme.colorScheme.surfaceContainer : Colors.transparent,
        elevation: _isScrolled ? 2 : 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          if (!movie.isMovieWatched()) ...[
            IconButton(
              tooltip: movie.isFavorite() ? 'Remove from Favorites' : 'Add to Favorites',
              icon: Icon(
                movie.isFavorite() ? Icons.star_outlined : Icons.star_border_outlined,
                color: movie.isFavorite() ? colorScheme.primary : null,
              ),
              onPressed: _toggleFavorite,
            ),
          ],
          PopupMenuButton<int>(
            icon: const Icon(Icons.more_vert_outlined),
            itemBuilder: (BuildContext context) => <PopupMenuItem<int>>[
              PopupMenuItem<int>(
                value: 0,
                child: Row(
                  children: const [
                    Icon(Icons.edit_outlined),
                    SizedBox(width: 12),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem<int>(
                value: 1,
                child: Row(
                  children: const [
                    Icon(Icons.delete_outline),
                    SizedBox(width: 12),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
            onSelected: (int value) {
              switch (value) {
                case 0:
                  _openEditPage(context);
                case 1:
                  _delete();
              }
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Blurred full-page background
          if (showBlurredBackground) ...[
            if (posterProvider != null)
              Transform.scale(
                scale: 1.25,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 30.0, sigmaY: 30.0),
                  child: Image(
                    image: posterProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(color: colorScheme.surfaceContainerHighest),

            // Semi-transparent overlay
            Container(
              color: theme.scaffoldBackgroundColor.withValues(alpha: 0.75),
            ),
          ],

          // Scrollable content
          SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
              bottom: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Poster + Title & Chips
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (posterProvider != null)
                        Hero(
                          tag: 'poster_${movie.getId()}',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppConstants.posterBorderRadius),
                            child: Image(
                              image: posterProvider,
                              height: 200,
                              width: 130,
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                            ),
                          ),
                        )
                      else
                        Container(
                          height: 200,
                          width: 130,
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(AppConstants.posterBorderRadius),
                          ),
                          child: Icon(Icons.movie_outlined, size: 48, color: colorScheme.onSurfaceVariant),
                        ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              movie.getTitle() ?? '',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (movie.getRuntime() != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: InfoChipMovieDetails(
                                  icon: Icons.schedule_outlined,
                                  label: UtilsFunctions.formatRuntime(movie.getRuntime()!, formatRuntime),
                                  backgroundColor: colorScheme.tertiaryContainer,
                                  foregroundColor: colorScheme.onTertiaryContainer,
                                ),
                              ),
                            Row(
                              children: [
                                if (movie.getYear() != null && movie.getYear()!.isNotEmpty)
                                  InfoChipMovieDetails(
                                    icon: Icons.calendar_month_outlined,
                                    label: movie.getYear()!,
                                    backgroundColor: colorScheme.secondaryContainer,
                                    foregroundColor: colorScheme.onSecondaryContainer,
                                  ),
                                if (movie.getYear() != null &&
                                    movie.getYear()!.isNotEmpty &&
                                    movie.getRating() != null &&
                                    movie.getRating()!.isNotEmpty)
                                  const SizedBox(width: 8),
                                if (movie.getRating() != null && movie.getRating()!.isNotEmpty)
                                  InfoChipMovieDetails(
                                    icon: Icons.star_border_outlined,
                                    label: movie.getRating()!,
                                    backgroundColor: colorScheme.surfaceContainerHighest,
                                    foregroundColor: colorScheme.onSurfaceVariant,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (movie.getPlot() != null && movie.getPlot()!.isNotEmpty)
                  SectionSegmentedWidgetList(
                    title: "Plot",
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          movie.getPlot()!,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.5,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                SectionSegmentedWidgetList(
                  title: "Details",
                  children: _buildDetailTiles(),
                ),
                const SizedBox(height: 125),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: movie.isMovieWatched() ? _markNotWatched : _markWatched,
        icon: Icon(
          movie.isMovieWatched() ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
        label: Text(
          movie.isMovieWatched() ? "Remove from Watched" : "Mark as Watched",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
