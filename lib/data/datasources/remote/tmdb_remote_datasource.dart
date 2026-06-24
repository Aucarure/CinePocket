import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_constants.dart';
import '../../models/movie_model.dart';

class TmdbRemoteDatasource {
  final http.Client _client;

  TmdbRemoteDatasource({http.Client? client})
      : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Authorization': 'Bearer ${AppConstants.tmdbBearerToken}',
        'accept': 'application/json',
      };

  Future<List<MovieModel>> searchMovies(String query, {int page = 1}) async {
    final uri = Uri.parse('${AppConstants.tmdbBaseUrl}/search/movie')
        .replace(queryParameters: {
      'query': query,
      'page': page.toString(),
      'language': 'es-ES',
    });
    final res = await _client.get(uri, headers: _headers);
    _checkStatus(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(MovieModel.fromTmdbSearch)
        .toList();
  }

  Future<MovieModel> getMovieDetail(int tmdbId) async {
    final uri =
        Uri.parse('${AppConstants.tmdbBaseUrl}/movie/$tmdbId').replace(
      queryParameters: {'language': 'es-ES'},
    );
    final res = await _client.get(uri, headers: _headers);
    _checkStatus(res);
    return MovieModel.fromTmdbDetail(
        jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<MovieModel>> getPopularMovies({int page = 1}) async {
    final uri =
        Uri.parse('${AppConstants.tmdbBaseUrl}/movie/popular').replace(
      queryParameters: {'page': page.toString(), 'language': 'es-ES'},
    );
    final res = await _client.get(uri, headers: _headers);
    _checkStatus(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['results'] as List)
        .cast<Map<String, dynamic>>()
        .map(MovieModel.fromTmdbSearch)
        .toList();
  }

  void _checkStatus(http.Response res) {
    if (res.statusCode != 200) {
      throw Exception('TMDB error ${res.statusCode}: ${res.body}');
    }
  }
}
