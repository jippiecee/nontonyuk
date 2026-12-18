import 'package:flutter/material.dart';
import 'detail_page.dart';
import 'movie.dart';
import 'tmdb_service.dart';

final api = TmdbService();

void openDetail(BuildContext c, Movie m) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => DetailPage(movieId: m.id)));

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Movie>> trending = api.trending();
  late Future<List<Movie>> popular = api.popular();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Movie>>(
        future: trending,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Gagal memuat: ${snap.error}'));
          }
          final movies = snap.data!;
          return ListView(padding: EdgeInsets.zero, children: [
            _Hero(movie: movies.first),
            const _Title('Trending minggu ini'),
            _Row(movies: movies.skip(1).toList()),
            const _Title('Populer'),
            FutureBuilder<List<Movie>>(
              future: popular,
              builder: (c, s) => s.hasData
                  ? _Row(movies: s.data!)
                  : const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
            ),
            const SizedBox(height: 24),
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'This product uses the TMDB API but is not endorsed or certified by TMDB.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.white54),
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final Movie movie;
  const _Hero({required this.movie});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openDetail(context, movie),
      child: SizedBox(
        height: 460,
        child: Stack(fit: StackFit.expand, children: [
          Image.network(Movie.img(movie.backdropPath, size: 'w780'), fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.black26, Color(0xFF0B0B12)],
              ),
            ),
          ),
          Positioned(
            top: 48, left: 0, right: 0,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const SizedBox(width: 48),
              const Expanded(
                child: Text('NontonYuk', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ),
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => showSearch(context: context, delegate: _SearchDelegate()),
              ),
            ]),
          ),
          Positioned(
            left: 20, right: 20, bottom: 24,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(movie.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => openDetail(context, movie),
                icon: const Icon(Icons.info_outline),
                label: const Text('Lihat detail'),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  final String text;
  const _Title(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      );
}

class _Row extends StatelessWidget {
  final List<Movie> movies;
  const _Row({required this.movies});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 220,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: movies.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (c, i) => GestureDetector(
            onTap: () => openDetail(c, movies[i]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(Movie.img(movies[i].posterPath),
                  width: 140, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(width: 140, color: Colors.white10)),
            ),
          ),
        ),
      );
}

class _SearchDelegate extends SearchDelegate<void> {
  @override
  List<Widget> buildActions(BuildContext c) =>
      [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  @override
  Widget buildLeading(BuildContext c) =>
      IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(c, null));
  @override
  Widget buildSuggestions(BuildContext c) => const SizedBox();
  @override
  Widget buildResults(BuildContext c) {
    if (query.trim().isEmpty) return const SizedBox();
    return FutureBuilder<List<Movie>>(
      future: api.search(query),
      builder: (c, s) {
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        return ListView(
          children: s.data!
              .map((m) => ListTile(
                    leading: m.posterPath == null
                        ? null
                        : Image.network(Movie.img(m.posterPath, size: 'w92')),
                    title: Text(m.title),
                    subtitle: Text(m.year),
                    onTap: () => openDetail(c, m),
                  ))
              .toList(),
        );
      },
    );
  }
}
