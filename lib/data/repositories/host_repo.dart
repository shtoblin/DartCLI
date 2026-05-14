import '../database.dart';
import '../../models/host.dart';

class HostRepository {
  final PodcastDatabase db;

  HostRepository(this.db);

  int create(Host host) {
    db.db.execute(
      'INSERT INTO hosts (name, email, bio) VALUES (?, ?, ?)',
      [host.name, host.email, host.bio],
    );
    // Получаем последний ID
    final result = db.db.select('SELECT last_insert_rowid() as id');
    return result.first['id'] as int;
  }

  List<Host> getAll() {
    final result = db.db.select('SELECT * FROM hosts ORDER BY id');
    return result.map((row) => Host.fromMap(row)).toList();
  }

  Host? getById(int id) {
    final result = db.db.select('SELECT * FROM hosts WHERE id = ?', [id]);
    if (result.isEmpty) return null;
    return Host.fromMap(result.first);
  }

  bool update(Host host) {
    if (host.id == null) return false;
    db.db.execute(
      'UPDATE hosts SET name = ?, email = ?, bio = ? WHERE id = ?',
      [host.name, host.email, host.bio, host.id],
    );
    return true;
  }

  bool delete(int id) {
    final check = db.db.select(
      'SELECT COUNT(*) as cnt FROM podcasts WHERE host_id = ?',
      [id],
    );
    if (check.first['cnt'] > 0) {
      return false;
    }
    db.db.execute('DELETE FROM hosts WHERE id = ?', [id]);
    return true;
  }
}