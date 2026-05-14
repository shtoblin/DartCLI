import '../database.dart';
import '../../models/podcast.dart';

class PodcastRepository {
  final PodcastDatabase db;

  PodcastRepository(this.db);

  int create(Podcast podcast) {
    db.db.execute(
      'INSERT INTO podcasts (title, description, category, host_id) VALUES (?, ?, ?, ?)',
      [podcast.title, podcast.description, podcast.category, podcast.hostId],
    );
    final result = db.db.select('SELECT last_insert_rowid() as id');
    return result.first['id'] as int;
  }

  List<Map<String, dynamic>> getAllWithHost() {
    return db.db.select('''
      SELECT p.*, h.name as host_name 
      FROM podcasts p
      LEFT JOIN hosts h ON p.host_id = h.id
      ORDER BY p.id
    ''');
  }

  Podcast? getById(int id) {
    final result = db.db.select('SELECT * FROM podcasts WHERE id = ?', [id]);
    if (result.isEmpty) return null;
    final row = result.first;
    return Podcast(
      id: row['id'],
      title: row['title'],
      description: row['description'],
      category: row['category'],
      hostId: row['host_id'],
    );
  }

  bool update(Podcast podcast) {
    if (podcast.id == null) return false;
    db.db.execute(
      'UPDATE podcasts SET title = ?, description = ?, category = ? WHERE id = ?',
      [podcast.title, podcast.description, podcast.category, podcast.id],
    );
    return true;
  }

  bool delete(int id) {
    db.db.execute('DELETE FROM podcasts WHERE id = ?', [id]);
    return true;
  }
}