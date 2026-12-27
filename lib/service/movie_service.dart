import 'package:movies_watcher_fschmatz/enum/no_yes.dart';
import 'package:movies_watcher_fschmatz/service/store_service.dart';

import '../dao/movie_dao.dart';
import '../entity/movie.dart';

class MovieService extends StoreService {
  final dbMovies = MovieDAO.instance;

  Future<void> insertMovie(Movie movie) async {
    Map<String, dynamic> row = {
      MovieDAO.columnTitle: movie.getTitle(),
      MovieDAO.columnYear: movie.getYear(),
      MovieDAO.columnReleased: movie.getReleased(),
      MovieDAO.columnRuntime: movie.getRuntime(),
      MovieDAO.columnDirector: movie.getDirector(),
      MovieDAO.columnPlot: movie.getPlot(),
      MovieDAO.columnCountry: movie.getCountry(),
      MovieDAO.columnPoster: movie.getPoster(),
      MovieDAO.columnRating: movie.getRating(),
      MovieDAO.columnTmdbID: movie.getTmdbID(),
      MovieDAO.columnWatched: movie.getWatched()?.id,
      MovieDAO.columnDateAdded: DateTime.now().toString(),
      MovieDAO.columnDateWatched: movie.isMovieWatched() ? DateTime.now().toString() : null,
      MovieDAO.columnFavorite: movie.isFavorite() ? 1 : 0,
    };

    await dbMovies.insert(row);
    await loadWatchList();
  }

  Future<void> deleteMovie(Movie movie) async {
    if (movie.isMovieWatched()) {
      await removeMovieFromWatchedListAction(movie);
    } else {
      await removeMovieFromWatchListAction(movie);
    }

    await dbMovies.delete(movie.getId()!);
  }

  Future<void> updateMovie(Movie movie) async {
    Map<String, dynamic> row = {
      MovieDAO.columnId: movie.getId(),
      MovieDAO.columnTitle: movie.getTitle(),
      MovieDAO.columnYear: movie.getYear(),
      MovieDAO.columnReleased: movie.getReleased(),
      MovieDAO.columnRuntime: movie.getRuntime(),
      MovieDAO.columnDirector: movie.getDirector(),
      MovieDAO.columnPlot: movie.getPlot(),
      MovieDAO.columnCountry: movie.getCountry(),
      MovieDAO.columnPoster: movie.getPoster(),
      MovieDAO.columnRating: movie.getRating(),
      MovieDAO.columnTmdbID: movie.getTmdbID(),
      MovieDAO.columnWatched: movie.getWatched()!.id,
      MovieDAO.columnDateAdded: DateTime.now().toString(),
      MovieDAO.columnDateWatched: movie.getDateWatched(),
      MovieDAO.columnFavorite: movie.isFavorite() ? 1 : 0,
    };

    await dbMovies.update(row);

    if (movie.isMovieWatched()) {
      await loadWatchedList();
    } else {
      await loadWatchList();
    }
  }

  Future<void> setWatched(Movie movie) async {
    Map<String, dynamic> row = {
      MovieDAO.columnId: movie.getId(),
      MovieDAO.columnWatched: NoYes.yes.id,
      MovieDAO.columnDateWatched: DateTime.now().toString(),
      MovieDAO.columnFavorite: 0,
    };

    await dbMovies.update(row);
    await removeMovieFromWatchListAction(movie);
  }

  Future<void> setNotWatched(Movie movie) async {
    Map<String, dynamic> row = {MovieDAO.columnId: movie.getId(), MovieDAO.columnWatched: NoYes.no.id, MovieDAO.columnDateWatched: null};

    await dbMovies.update(row);
    await removeMovieFromWatchedListAction(movie);
    await loadWatchList();
  }

  Future<void> toggleFavorite(Movie movie) async {
    final newFavorite = !movie.isFavorite();
    movie.setFavorite(newFavorite);

    Map<String, dynamic> row = {
      MovieDAO.columnId: movie.getId(),
      MovieDAO.columnFavorite: newFavorite ? 1 : 0,
    };

    await dbMovies.update(row);

    if (movie.isMovieWatched()) {
      await loadWatchedList();
    } else {
      await loadWatchList();
    }
  }

  Future<void> insertMoviesFromRestoreBackup(List<dynamic> jsonData) async {
    List<Map<String, dynamic>> listToInsert = jsonData.map((item) {
      return Movie.fromMap(item).toMap();
    }).toList();

    await dbMovies.insertBatchForBackup(listToInsert);
    await loadWatchList();
  }

  Future<Movie?> getMovieById(int id) async {
    var row = await dbMovies.queryById(id);
    return row != null ? Movie.fromMap(row) : null;
  }

  Future<List<Map<String, dynamic>>> loadAllMovies() {
    return dbMovies.queryAllRows();
  }

  Future<void> deleteAllMovies() async {
    await dbMovies.deleteAll();
  }

  Future<List<Movie>> queryAllByWatchedNoYesAndConvertToList(NoYes noYes) async {
    var resp = await dbMovies.queryAllByWatchedNoYes(noYes);

    return resp.isNotEmpty ? resp.map((map) => Movie.fromMap(map)).toList() : [];
  }

  Future<List<Movie>> queryAllByWatchedNoYesAndOrderByAndConvertToList(NoYes noYes, String optionSelected) async {
    var resp = await dbMovies.queryAllByWatchedNoYesAndOrderBy(noYes, optionSelected);

    return resp.isNotEmpty ? resp.map((map) => Movie.fromMap(map)).toList() : [];
  }

  Future<List<Movie>> findWatchedByYear(String year) async {
    var resp = await dbMovies.findWatchedByYear(year);

    return resp.isNotEmpty ? resp.map((map) => Movie.fromMap(map)).toList() : [];
  }

  Future<List<String>> findAllYearsWithWatchedMovies() async {
    var resp = await dbMovies.findAllYearsWithWatchedMovies();

    return resp.isNotEmpty ? resp : [];
  }

  Future<bool> existsByTmdbId(int tmdbID) async {
    return await dbMovies.existsByTmdbId(tmdbID);
  }

  Future<Set<int>> findAllWatchedTmdbIds() async {
    return await dbMovies.queryAllWatchedTmdbIds();
  }

  Future<List<Movie>> queryAllByWatchedForStatsPage(NoYes noYes) async {
    var resp = await dbMovies.queryAllByWatchedForStatsPage(noYes);

    return resp.isNotEmpty ? resp.map((map) => Movie.fromMap(map)).toList() : [];
  }
}
