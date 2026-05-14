import '../database.dart';
import '../../models/guest.dart';

class GuestRepository {
  final PodcastDatabase db;

  GuestRepository(this.db);

  int create(Guest guest) {
    db.db.execute(
      'INSERT INTO guests (name, profession, contact_info) VALUES (?, ?, ?)',
      [guest.name, guest.profession, guest.contactInfo],
    );
    final result = db.db.select('SELECT last_insert_rowid() as id');
    return result.first['id'] as int;
  }

  List<Guest> getAll() {
    final result = db.db.select('SELECT * FROM guests ORDER BY id');
    return result.map((row) => Guest.fromMap(row)).toList();
  }

  Guest? getById(int id) {
    final result = db.db.select('SELECT * FROM guests WHERE id = ?', [id]);
    if (result.isEmpty) return null;
    return Guest.fromMap(result.first);
  }

  bool update(Guest guest) {
    if (guest.id == null) return false;
    db.db.execute(
      'UPDATE guests SET name = ?, profession = ?, contact_info = ? WHERE id = ?',
      [guest.name, guest.profession, guest.contactInfo, guest.id],
    );
    return true;
  }

  bool delete(int id) {
    db.db.execute('DELETE FROM guests WHERE id = ?', [id]);
    return true;
  }
}