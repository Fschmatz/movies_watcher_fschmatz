import 'package:flutter/material.dart';

import '../entity/movie.dart';
import '../service/api_service.dart';
import '../service/movie_service.dart';
import '../widget/movie_list_tab_view.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> with SingleTickerProviderStateMixin {
  bool _loadingTrending = true;
  List<Movie> _trendingMovies = [];
  bool _loadingNowPlaying = true;
  List<Movie> _nowPlayingMovies = [];
  bool _loadingUpcoming = true;
  List<Movie> _upcomingMovies = [];
  Set<int> _watchedTmdbIds = {};

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadWatchedTmdbIds();
    _loadInitialMovies();
  }

  Future<void> _loadWatchedTmdbIds() async {
    final ids = await MovieService().findAllWatchedTmdbIds();

    if (mounted) {
      setState(() {
        _watchedTmdbIds = ids;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadInitialMovies() {
    ApiService().getTrendingMovies().then((searchResult) {
      if (mounted) {
        setState(() {
          _trendingMovies = searchResult?.getSearch() ?? [];
          _loadingTrending = false;
        });
      }
    });

    ApiService().getNowPlayingMovies().then((searchResult) {
      if (mounted) {
        setState(() {
          _nowPlayingMovies = searchResult?.getSearch() ?? [];
          _loadingNowPlaying = false;
        });
      }
    });

    ApiService().getUpcomingMovies().then((searchResult) {
      if (mounted) {
        setState(() {
          _upcomingMovies = searchResult?.getSearch() ?? [];
          _loadingUpcoming = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text("Discover"),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          dividerColor: Colors.transparent,
          onTap: (index) {
            setState(() {});
          },
          tabs: const [
            Tab(text: "Trending"),
            Tab(text: "Now Playing"),
            Tab(text: "Upcoming"),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tabController.index,
        children: [
          MovieListTabView(
            key: const ValueKey(0),
            loading: _loadingTrending,
            movies: _trendingMovies,
            watchedTmdbIds: _watchedTmdbIds,
            onMovieSaved: _loadWatchedTmdbIds,
          ),
          MovieListTabView(
            key: const ValueKey(1),
            loading: _loadingNowPlaying,
            movies: _nowPlayingMovies,
            watchedTmdbIds: _watchedTmdbIds,
            onMovieSaved: _loadWatchedTmdbIds,
          ),
          MovieListTabView(
            key: const ValueKey(2),
            loading: _loadingUpcoming,
            movies: _upcomingMovies,
            watchedTmdbIds: _watchedTmdbIds,
            onMovieSaved: _loadWatchedTmdbIds,
          ),
        ],
      ),
    );
  }
}
