import '../database.dart';
import '../../models/episode.dart';

class EpisodeRepository {
  final PodcastDatabase db;

  EpisodeRepository(this.db);

  int create(Episode episode) {
    db.db.execute(
      'INSERT INTO episodes (title, duration_minutes, release_date, podcast_id) VALUES (?, ?, ?, ?)',
      [
        episode.title,
        episode.durationMinutes,
        episode.releaseDate.toIso8601String().split('T')[0],
        episode.podcastId,
      ],
    );
    final result = db.db.select('SELECT last_insert_rowid() as id');
    final episodeId = result.first['id'] as int;

    for (final guestId in episode.guestIds) {
      db.db.execute(
        'INSERT INTO episode_guests (episode_id, guest_id) VALUES (?, ?)',
        [episodeId, guestId],
      );
    }

    return episodeId;
  }

  List<Map<String, dynamic>> getAllWithDetails() {
    final episodes = db.db.select('''
      SELECT e.*, p.title as podcast_title 
      FROM episodes e
      LEFT JOIN podcasts p ON e.podcast_id = p.id
      ORDER BY e.id
    ''');

    for (var episode in episodes) {
      final guests = db.db.select('''
        SELECT g.name 
        FROM episode_guests eg
        JOIN guests g ON eg.guest_id = g.id
        WHERE eg.episode_id = ?
      ''', [episode['id']]);
      episode['guests'] = guests.map((g) => g['name']).join(', ');
    }

    return episodes;
  }

  Episode? getById(int id) {
    final result = db.db.select('SELECT * FROM episodes WHERE id = ?', [id]);
    if (result.isEmpty) return null;
    final row = result.first;

    final guests = db.db.select(
      'SELECT guest_id FROM episode_guests WHERE episode_id = ?',
      [id],
    );
    final guestIds = guests.map((g) => g['guest_id'] as int).toList();

    return Episode(
      id: row['id'],
      title: row['title'],
      durationMinutes: row['duration_minutes'],
      releaseDate: DateTime.parse(row['release_date']),
      podcastId: row['podcast_id'],
      guestIds: guestIds,
    );
  }

  bool update(Episode episode) {
    if (episode.id == null) return false;
    db.db.execute(
      'UPDATE episodes SET title = ?, duration_minutes = ?, release_date = ? WHERE id = ?',
      [
        episode.title,
        episode.durationMinutes,
        episode.releaseDate.toIso8601String().split('T')[0],
        episode.id,
      ],
    );

    db.db.execute('DELETE FROM episode_guests WHERE episode_id = ?', [episode.id]);
    for (final guestId in episode.guestIds) {
      db.db.execute(
        'INSERT INTO episode_guests (episode_id, guest_id) VALUES (?, ?)',
        [episode.id, guestId],
      );
    }

    return true;
  }

  bool delete(int id) {
    db.db.execute('DELETE FROM episodes WHERE id = ?', [id]);
    return true;
  }
}