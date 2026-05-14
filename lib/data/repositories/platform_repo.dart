import '../database.dart';
import '../../models/platform.dart';

class PlatformRepository {
  final PodcastDatabase db;

  PlatformRepository(this.db);

  int create(Platform platform) {
    db.db.execute(
      'INSERT INTO platforms (name, url, podcast_id) VALUES (?, ?, ?)',
      [platform.name, platform.url, platform.podcastId],
    );
    final result = db.db.select('SELECT last_insert_rowid() as id');
    return result.first['id'] as int;
  }

  List<Map<String, dynamic>> getAllWithPodcast() {
    return db.db.select('''
      SELECT pl.*, p.title as podcast_title 
      FROM platforms pl
      LEFT JOIN podcasts p ON pl.podcast_id = p.id
      ORDER BY pl.id
    ''');
  }

  Platform? getById(int id) {
    final result = db.db.select('SELECT * FROM platforms WHERE id = ?', [id]);
    if (result.isEmpty) return null;
    final row = result.first;
    return Platform(
      id: row['id'],
      name: row['name'],
      url: row['url'],
      podcastId: row['podcast_id'],
    );
  }

  bool update(Platform platform) {
    if (platform.id == null) return false;
    db.db.execute(
      'UPDATE platforms SET name = ?, url = ? WHERE id = ?',
      [platform.name, platform.url, platform.id],
    );
    return true;
  }

  bool delete(int id) {
    db.db.execute('DELETE FROM platforms WHERE id = ?', [id]);
    return true;
  }
}