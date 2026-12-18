import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';
import 'movie.dart';

class TmdbService {
  static const _base = 'https://api.themoviedb.org/3';

  Future<Map<String, dynamic>> _get(String path, [Map<String, String> q = const {}]) async {
    final uri = Uri.parse('$_base$path')
        .replace(queryParameters: {'api_key': tmdbApiKey, ...q});
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('TMDB error ${res.statusCode}');
    return jsonDecode(res.body);
  }

  List<Movie> _list(Map<String, dynamic> j) =>
      (j['results'] as List).map((e) => Movie.fromJson(e)).toList();

  Future<List<Movie>> trending() async => _list(await _get('/trending/movie/week'));
  Future<List<Movie>> popular() async => _list(await _get('/movie/popular'));
  Future<List<Movie>> search(String q) async => _list(await _get('/search/movie', {'query': q}));

  /// Detail + video (trailer) dalam satu request.
  Future<Movie> detail(int id) async =>
      Movie.fromJson(await _get('/movie/$id', {'append_to_response': 'videos'}));
}
