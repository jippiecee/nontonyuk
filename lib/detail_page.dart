import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'home_page.dart' show api;
import 'movie.dart';

class DetailPage extends StatelessWidget {
  final int movieId;
  const DetailPage({super.key, required this.movieId});

  String _money(int v) => v == 0 ? '-' : '\$${(v / 1e6).toStringAsFixed(1)}M';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Movie>(
        future: api.detail(movieId),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Gagal memuat: ${snap.error}'));
          final m = snap.data!;
          final dur = m.runtime == 0 ? '-' : '${m.runtime ~/ 60}h ${m.runtime % 60}m';
          return ListView(padding: EdgeInsets.zero, children: [
            Stack(children: [
              SizedBox(
                height: 320, width: double.infinity,
                child: Image.network(Movie.img(m.backdropPath, size: 'w780'), fit: BoxFit.cover),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.black26, Color(0xFF0B0B12)],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 44, left: 8,
                child: BackButton(onPressed: () => Navigator.pop(context)),
              ),
              Positioned(
                left: 20, right: 20, bottom: 0,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(Movie.img(m.posterPath), width: 110),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(m.title,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      if (m.trailerKey != null)
                        FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () => launchUrl(
                            Uri.parse('https://www.youtube.com/watch?v=${m.trailerKey}'),
                            mode: LaunchMode.externalApplication,
                          ),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Watch Trailer'),
                        ),
                    ]),
                  ),
                ]),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (m.tagline.isNotEmpty)
                  Text('"${m.tagline}"',
                      style: const TextStyle(
                          color: Colors.amber, fontStyle: FontStyle.italic, fontSize: 15)),
                const SizedBox(height: 14),
                Row(children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  Text(' ${m.rating.toStringAsFixed(1)} (${m.votes})   '),
                  const Icon(Icons.schedule, size: 18),
                  Text(' $dur   '),
                  const Icon(Icons.calendar_today, size: 16),
                  Text(' ${m.year}'),
                ]),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: m.genres.map((g) => Chip(label: Text(g))).toList(),
                ),
                const SizedBox(height: 16),
                const Text('Synopsis',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(m.overview, style: const TextStyle(color: Colors.white70, height: 1.5)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14141F),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    _Info('Status', m.status),
                    _Info('Language', m.language),
                    _Info('Budget', _money(m.budget)),
                    _Info('Revenue', _money(m.revenue)),
                  ]),
                ),
                if (m.collectionName != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14141F),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(children: [
                      if (m.collectionPoster != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(Movie.img(m.collectionPoster, size: 'w185'),
                              width: 60),
                        ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('PART OF COLLECTION',
                              style: TextStyle(color: Colors.amber, fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(m.collectionName!,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    ]),
                  ),
                ],
              ]),
            ),
          ]);
        },
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final String label, value;
  const _Info(this.label, this.value);
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]);
}
