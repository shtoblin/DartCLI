import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import 'package:path/path.dart' as path;

class PodcastDatabase {
  late final Database db;

  PodcastDatabase() {
    final dbPath = path.join(Directory.current.path, 'podcast_studio.db');
    db = sqlite3.open(dbPath);
    _createTables();
    print('✅ БД подключена: $dbPath');
  }

  void _createTables() {
    db.execute('''
      CREATE TABLE IF NOT EXISTS hosts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        bio TEXT NOT NULL
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS podcasts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        host_id INTEGER NOT NULL,
        FOREIGN KEY (host_id) REFERENCES hosts(id) ON DELETE RESTRICT
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS guests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        profession TEXT NOT NULL,
        contact_info TEXT NOT NULL
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS episodes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL CHECK(duration_minutes > 0),
        release_date TEXT NOT NULL,
        podcast_id INTEGER NOT NULL,
        FOREIGN KEY (podcast_id) REFERENCES podcasts(id) ON DELETE CASCADE
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS episode_guests (
        episode_id INTEGER NOT NULL,
        guest_id INTEGER NOT NULL,
        PRIMARY KEY (episode_id, guest_id),
        FOREIGN KEY (episode_id) REFERENCES episodes(id) ON DELETE CASCADE,
        FOREIGN KEY (guest_id) REFERENCES guests(id) ON DELETE CASCADE
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS platforms (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        url TEXT NOT NULL,
        podcast_id INTEGER NOT NULL,
        FOREIGN KEY (podcast_id) REFERENCES podcasts(id) ON DELETE CASCADE
      )
    ''');
  }

  void showAll() {
    print('\n========== ВСЕ ДАННЫЕ БАЗЫ ==========');

    final hostsResult = db.select('SELECT * FROM hosts');
    print('\n--- Ведущие (${hostsResult.length}) ---');
    for (final row in hostsResult) {
      print('ID: ${row['id']} | Имя: ${row['name']} | Email: ${row['email']}');
    }

    final podcastsResult = db.select('''
      SELECT p.*, h.name as host_name 
      FROM podcasts p
      LEFT JOIN hosts h ON p.host_id = h.id
    ''');
    print('\n--- Подкасты (${podcastsResult.length}) ---');
    for (final row in podcastsResult) {
      print('ID: ${row['id']} | Название: ${row['title']} | Категория: ${row['category']} | Ведущий: ${row['host_name']}');
    }

    final guestsResult = db.select('SELECT * FROM guests');
    print('\n--- Гости (${guestsResult.length}) ---');
    for (final row in guestsResult) {
      print('ID: ${row['id']} | Имя: ${row['name']} | Профессия: ${row['profession']}');
    }

    final episodesResult = db.select('''
      SELECT e.*, p.title as podcast_title 
      FROM episodes e
      LEFT JOIN podcasts p ON e.podcast_id = p.id
    ''');
    print('\n--- Выпуски (${episodesResult.length}) ---');
    for (final row in episodesResult) {
      print('ID: ${row['id']} | ${row['title']} | ${row['duration_minutes']}мин | ${row['release_date']} | Подкаст: ${row['podcast_title']}');
    }

    final platformsResult = db.select('''
      SELECT pl.*, p.title as podcast_title 
      FROM platforms pl
      LEFT JOIN podcasts p ON pl.podcast_id = p.id
    ''');
    print('\n--- Платформы (${platformsResult.length}) ---');
    for (final row in platformsResult) {
      print('ID: ${row['id']} | ${row['name']} | ${row['url']} | Подкаст: ${row['podcast_title']}');
    }

    print('\n=====================================\n');
  }

  void close() => db.dispose();
}