class Movie {
  final int id;
  final String title, overview, tagline, status, language;
  final String? posterPath, backdropPath, trailerKey, collectionName, collectionPoster;
  final double rating;
  final int votes, runtime, budget, revenue;
  final String year;
  final List<String> genres;

  Movie({
    required this.id, required this.title, required this.overview,
    this.tagline = '', this.status = '', this.language = '',
    this.posterPath, this.backdropPath, this.trailerKey,
    this.collectionName, this.collectionPoster,
    this.rating = 0, this.votes = 0, this.runtime = 0,
    this.budget = 0, this.revenue = 0, this.year = '', this.genres = const [],
  });

  factory Movie.fromJson(Map<String, dynamic> j) {
    final videos = (j['videos']?['results'] as List?) ?? [];
    final trailer = videos.cast<Map<String, dynamic>>().where(
        (v) => v['site'] == 'YouTube' && v['type'] == 'Trailer');
    final col = j['belongs_to_collection'];
    final date = (j['release_date'] ?? '') as String;
    return Movie(
      id: j['id'],
      title: j['title'] ?? '',
      overview: j['overview'] ?? '',
      tagline: j['tagline'] ?? '',
      status: j['status'] ?? '',
      language: (j['original_language'] ?? '').toString().toUpperCase(),
      posterPath: j['poster_path'],
      backdropPath: j['backdrop_path'],
      trailerKey: trailer.isEmpty ? null : trailer.first['key'],
      collectionName: col?['name'],
      collectionPoster: col?['poster_path'],
      rating: (j['vote_average'] ?? 0).toDouble(),
      votes: j['vote_count'] ?? 0,
      runtime: j['runtime'] ?? 0,
      budget: j['budget'] ?? 0,
      revenue: j['revenue'] ?? 0,
      year: date.length >= 4 ? date.substring(0, 4) : '',
      genres: ((j['genres'] as List?) ?? []).map((g) => g['name'] as String).toList(),
    );
  }

  static String img(String? path, {String size = 'w500'}) =>
      path == null ? '' : 'https://image.tmdb.org/t/p/$size$path';
}
