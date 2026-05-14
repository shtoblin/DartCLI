import 'dart:io';
import '../lib/data/database.dart';
import '../lib/data/repositories/host_repo.dart';
import '../lib/data/repositories/podcast_repo.dart';
import '../lib/data/repositories/episode_repo.dart';
import '../lib/data/repositories/guest_repo.dart';
import '../lib/data/repositories/platform_repo.dart';
import '../lib/models/host.dart';
import '../lib/models/podcast.dart';
import '../lib/models/episode.dart';
import '../lib/models/guest.dart';
import '../lib/models/platform.dart';
import '../lib/validators/validators.dart';

void main() {
  final db = PodcastDatabase();
  final hostRepo = HostRepository(db);
  final podcastRepo = PodcastRepository(db);
  final episodeRepo = EpisodeRepository(db);
  final guestRepo = GuestRepository(db);
  final platformRepo = PlatformRepository(db);

  print('\x1B[36m========================================\x1B[0m');
  print('\x1B[36m   🎙️  ПОДКАСТ-СТУДИЯ CLI   \x1B[0m');
  print('\x1B[36m========================================\x1B[0m');

  while (true) {
    print('\n========== ГЛАВНОЕ МЕНЮ ==========');
    print('1. Управление ведущими');
    print('2. Управление подкастами');
    print('3. Управление выпусками');
    print('4. Управление гостями');
    print('5. Управление платформами');
    print('6. Показать всё из БД');
    print('0. Выход');
    print('==================================');
    stdout.write('Выберите пункт: ');

    final choice = stdin.readLineSync()?.trim() ?? '';

    switch (choice) {
      case '1':
        manageHosts(hostRepo, db);
        break;
      case '2':
        managePodcasts(podcastRepo, hostRepo, db);
        break;
      case '3':
        manageEpisodes(episodeRepo, podcastRepo, guestRepo, db);
        break;
      case '4':
        manageGuests(guestRepo, db);
        break;
      case '5':
        managePlatforms(platformRepo, podcastRepo, db);
        break;
      case '6':
        db.showAll();
        break;
      case '0':
        db.close();
        print('\x1B[36mДо свидания! 👋\x1B[0m');
        return;
      default:
        print('\x1B[31mНеверный выбор\x1B[0m');
    }
  }
}

void manageHosts(HostRepository repo, PodcastDatabase db) {
  while (true) {
    print('\n--- УПРАВЛЕНИЕ ВЕДУЩИМИ ---');
    print('1. Добавить ведущего');
    print('2. Список ведущих');
    print('3. Редактировать ведущего');
    print('4. Удалить ведущего');
    print('5. Назад');
    stdout.write('Выберите: ');

    final choice = stdin.readLineSync()?.trim() ?? '';

    switch (choice) {
      case '1':
        print('\n--- Новый ведущий ---');
        stdout.write('Имя: ');
        final name = stdin.readLineSync()?.trim() ?? '';
        stdout.write('Email: ');
        final email = stdin.readLineSync()?.trim() ?? '';
        stdout.write('Биография: ');
        final bio = stdin.readLineSync()?.trim() ?? '';

        final nameError = Validators.validateRequired(name, 'Имя');
        final emailError = Validators.validateEmail(email, 'Email');

        if (nameError != null || emailError != null) {
          print('\x1B[31m$nameError${emailError != null ? "\n$emailError" : ""}\x1B[0m');
          break;
        }

        final id = repo.create(Host(name: name, email: email, bio: bio));
        print('\x1B[32m✓ Ведущий добавлен! ID: $id\x1B[0m');
        break;

      case '2':
        final hosts = repo.getAll();
        if (hosts.isEmpty) {
          print('Нет ведущих');
        } else {
          for (final h in hosts) print(h);
        }
        break;

      case '3':
        final hosts = repo.getAll();
        if (hosts.isEmpty) {
          print('Нет ведущих для редактирования');
          break;
        }
        print('Список ведущих:');
        for (final h in hosts) print(h);
        stdout.write('Введите ID для редактирования: ');
        final idStr = stdin.readLineSync()?.trim() ?? '';
        final id = int.tryParse(idStr);
        if (id == null) {
          print('\x1B[31mНеверный ID\x1B[0m');
          break;
        }
        final old = repo.getById(id);
        if (old == null) {
          print('\x1B[31mВедущий не найден\x1B[0m');
          break;
        }
        print('Оставьте пустым, чтобы не менять');
        stdout.write('Новое имя (${old.name}): ');
        final name = stdin.readLineSync()?.trim();
        stdout.write('Новый email (${old.email}): ');
        final email = stdin.readLineSync()?.trim();
        stdout.write('Новая биография (${old.bio}): ');
        final bio = stdin.readLineSync()?.trim();

        final updated = Host(
          id: id,
          name: (name?.isEmpty ?? true) ? old.name : name!,
          email: (email?.isEmpty ?? true) ? old.email : email!,
          bio: (bio?.isEmpty ?? true) ? old.bio : bio!,
        );
        repo.update(updated);
        print('\x1B[32m✓ Ведущий обновлён\x1B[0m');
        break;

      case '4':
        final hosts = repo.getAll();
        if (hosts.isEmpty) {
          print('Нет ведущих для удаления');
          break;
        }
        for (final h in hosts) print(h);
        stdout.write('Введите ID для удаления: ');
        final idStr = stdin.readLineSync()?.trim() ?? '';
        final id = int.tryParse(idStr);
        if (id == null) {
          print('\x1B[31mНеверный ID\x1B[0m');
          break;
        }
        if (repo.delete(id)) {
          print('\x1B[32m✓ Ведущий удалён\x1B[0m');
        } else {
          print('\x1B[31mНельзя удалить — у ведущего есть подкасты!\x1B[0m');
        }
        break;

      case '5':
        return;
    }
  }
}

void managePodcasts(PodcastRepository repo, HostRepository hostRepo, PodcastDatabase db) {
  while (true) {
    print('\n--- УПРАВЛЕНИЕ ПОДКАСТАМИ ---');
    print('1. Добавить подкаст');
    print('2. Список подкастов');
    print('3. Редактировать подкаст');
    print('4. Удалить подкаст');
    print('5. Назад');
    stdout.write('Выберите: ');

    final choice = stdin.readLineSync()?.trim() ?? '';

    switch (choice) {
      case '1':
        final hosts = hostRepo.getAll();
        if (hosts.isEmpty) {
          print('\x1B[31mСначала добавьте ведущего!\x1B[0m');
          break;
        }
        print('Доступные ведущие:');
        for (final h in hosts) print('${h.id}: ${h.name}');
        stdout.write('ID ведущего: ');
        final hostIdStr = stdin.readLineSync()?.trim() ?? '';
        final hostId = int.tryParse(hostIdStr);
        if (hostId == null || hostRepo.getById(hostId) == null) {
          print('\x1B[31mНеверный ID ведущего\x1B[0m');
          break;
        }

        stdout.write('Название подкаста: ');
        final title = stdin.readLineSync()?.trim() ?? '';
        stdout.write('Описание: ');
        final description = stdin.readLineSync()?.trim() ?? '';
        stdout.write('Категория: ');
        final category = stdin.readLineSync()?.trim() ?? '';

        final titleError = Validators.validateRequired(title, 'Название');
        if (titleError != null) {
          print('\x1B[31m$titleError\x1B[0m');
          break;
        }

        final id = repo.create(Podcast(
          title: title,
          description: description,
          category: category,
          hostId: hostId,
        ));
        print('\x1B[32m✓ Подкаст добавлен! ID: $id\x1B[0m');
        break;

      case '2':
        final podcasts = repo.getAllWithHost();
        if (podcasts.isEmpty) {
          print('Нет подкастов');
        } else {
          for (final p in podcasts) {
            print('ID: ${p['id']} | ${p['title']} | Категория: ${p['category']} | Ведущий: ${p['host_name']}');
          }
        }
        break;

      case '3':
        final podcasts = repo.getAllWithHost();
        if (podcasts.isEmpty) {
          print('Нет подкастов для редактирования');
          break;
        }
        for (final p in podcasts) {
          print('ID: ${p['id']} | ${p['title']} | Ведущий: ${p['host_name']}');
        }
        stdout.write('Введите ID подкаста для редактирования: ');
        final idStr = stdin.readLineSync()?.trim() ?? '';
        final id = int.tryParse(idStr);
        if (id == null) {
          print('\x1B[31mНеверный ID\x1B[0m');
          break;
        }
        final old = repo.getById(id);
        if (old == null) {
          print('\x1B[31mПодкаст не найден\x1B[0m');
          break;
        }
        print('Оставьте пустым, чтобы не менять');
        stdout.write('Новое название (${old.title}): ');
        final title = stdin.readLineSync()?.trim();
        stdout.write('Новое описание (${old.description}): ');
        final description = stdin.readLineSync()?.trim();
        stdout.write('Новая категория (${old.category}): ');
        final category = stdin.readLineSync()?.trim();

        final updated = Podcast(
          id: id,
          title: (title?.isEmpty ?? true) ? old.title : title!,
          description: (description?.isEmpty ?? true) ? old.description : description!,
          category: (category?.isEmpty ?? true) ? old.category : category!,
          hostId: old.hostId,
        );
        repo.update(updated);
        print('\x1B[32m✓ Подкаст обновлён\x1B[0m');
        break;

      case '4':
        final podcasts = repo.getAllWithHost();
        if (podcasts.isEmpty) {
          print('Нет подкастов для удаления');
          break;
        }
        for (final p in podcasts) {
          print('ID: ${p['id']} | ${p['title']}');
        }
        stdout.write('Введите ID подкаста для удаления: ');
        final idStr = stdin.readLineSync()?.trim() ?? '';
        final id = int.tryParse(idStr);
        if (id == null) {
          print('\x1B[31mНеверный ID\x1B[0m');
          break;
        }
        if (repo.delete(id)) {
          print('\x1B[32m✓ Подкаст удалён (выпуски и платформы тоже)\x1B[0m');
        } else {
          print('\x1B[31mОшибка удаления\x1B[0m');
        }
        break;

      case '5':
        return;
    }
  }
}

void manageEpisodes(EpisodeRepository repo, PodcastRepository podcastRepo, GuestRepository guestRepo, PodcastDatabase db) {
  while (true) {
    print('\n--- УПРАВЛЕНИЕ ВЫПУСКАМИ ---');
    print('1. Добавить выпуск');
    print('2. Список выпусков');
    print('3. Редактировать выпуск');
    print('4. Удалить выпуск');
    print('5. Назад');
    stdout.write('Выберите: ');

    final choice = stdin.readLineSync()?.trim() ?? '';

    switch (choice) {
      case '1':
        final podcasts = podcastRepo.getAllWithHost();
        if (podcasts.isEmpty) {
          print('\x1B[31mСначала добавьте подкаст!\x1B[0m');
          break;
        }
        print('Доступные подкасты:');
        for (final p in podcasts) {
          print('${p['id']}: ${p['title']}');
        }
        stdout.write('ID подкаста: ');
        final podcastIdStr = stdin.readLineSync()?.trim() ?? '';
        final podcastId = int.tryParse(podcastIdStr);
        if (podcastId == null || podcastRepo.getById(podcastId) == null) {
          print('\x1B[31mНеверный ID подкаста\x1B[0m');
          break;
        }

        stdout.write('Название выпуска: ');
        final title = stdin.readLineSync()?.trim() ?? '';
        stdout.write('Длительность (минуты): ');
        final durationStr = stdin.readLineSync()?.trim() ?? '';
        stdout.write('Дата выпуска (ГГГГ-ММ-ДД): ');
        final dateStr = stdin.readLineSync()?.trim() ?? '';

        final titleError = Validators.validateRequired(title, 'Название');
        final durationError = Validators.validatePositiveInt(durationStr, 'Длительность');
        final dateError = Validators.validateDate(dateStr, 'Дата');

        if (titleError != null || durationError != null || dateError != null) {
          print('\x1B[31m$titleError${durationError != null ? "\n$durationError" : ""}${dateError != null ? "\n$dateError" : ""}\x1B[0m');
          break;
        }

        // Выбор гостей
        List<int> guestIds = [];
        final guests = guestRepo.getAll();
        if (guests.isNotEmpty) {
          print('\nДоступные гости:');
          for (final g in guests) print('${g.id}: ${g.name}');
          print('Введите ID гостей через запятую (или Enter):');
          final guestInput = stdin.readLineSync()?.trim() ?? '';
          if (guestInput.isNotEmpty) {
            guestIds = guestInput.split(',').map((e) => int.tryParse(e.trim())).whereType<int>().toList();
          }
        }

        final id = repo.create(Episode(
          title: title,
          durationMinutes: int.parse(durationStr),
          releaseDate: DateTime.parse(dateStr),
          podcastId: podcastId,
          guestIds: guestIds,
        ));
        print('\x1B[32m✓ Выпуск добавлен! ID: $id\x1B[0m');
        break;

      case '2':
        final episodes = repo.getAllWithDetails();
        if (episodes.isEmpty) {
          print('Нет выпусков');
        } else {
          for (final e in episodes) {
            print('ID: ${e['id']} | ${e['title']} | ${e['duration_minutes']}мин | ${e['release_date']} | Подкаст: ${e['podcast_title']}');
            if ((e['guests'] as String).isNotEmpty) {
              print('  Гости: ${e['guests']}');
            }
          }
        }
        break;

      case '3':
        print('В разработке...');
        break;

      case '4':
        final episodes = repo.getAllWithDetails();
        if (episodes.isEmpty) {
          print('Нет выпусков для удаления');
          break;
        }
        for (final e in episodes) {
          print('ID: ${e['id']} | ${e['title']}');
        }
        stdout.write('Введите ID выпуска для удаления: ');
        final idStr = stdin.readLineSync()?.trim() ?? '';
        final id = int.tryParse(idStr);
        if (id == null) {
          print('\x1B[31mНеверный ID\x1B[0m');
          break;
        }
        if (repo.delete(id)) {
          print('\x1B[32m✓ Выпуск удалён\x1B[0m');
        } else {
          print('\x1B[31mОшибка удаления\x1B[0m');
        }
        break;

      case '5':
        return;
    }
  }
}

void manageGuests(GuestRepository repo, PodcastDatabase db) {
  while (true) {
    print('\n--- УПРАВЛЕНИЕ ГОСТЯМИ ---');
    print('1. Добавить гостя');
    print('2. Список гостей');
    print('3. Редактировать гостя');
    print('4. Удалить гостя');
    print('5. Назад');
    stdout.write('Выберите: ');

    final choice = stdin.readLineSync()?.trim() ?? '';

    switch (choice) {
      case '1':
        print('\n--- Новый гость ---');
        stdout.write('Имя: ');
        final name = stdin.readLineSync()?.trim() ?? '';
        stdout.write('Профессия: ');
        final profession = stdin.readLineSync()?.trim() ?? '';
        stdout.write('Контакты: ');
        final contactInfo = stdin.readLineSync()?.trim() ?? '';

        final nameError = Validators.validateRequired(name, 'Имя');
        if (nameError != null) {
          print('\x1B[31m$nameError\x1B[0m');
          break;
        }

        final id = repo.create(Guest(name: name, profession: profession, contactInfo: contactInfo));
        print('\x1B[32m✓ Гость добавлен! ID: $id\x1B[0m');
        break;

      case '2':
        final guests = repo.getAll();
        if (guests.isEmpty) {
          print('Нет гостей');
        } else {
          for (final g in guests) print(g);
        }
        break;

      case '3':
        final guests = repo.getAll();
        if (guests.isEmpty) {
          print('Нет гостей для редактирования');
          break;
        }
        for (final g in guests) print(g);
        stdout.write('Введите ID для редактирования: ');
        final idStr = stdin.readLineSync()?.trim() ?? '';
        final id = int.tryParse(idStr);
        if (id == null) {
          print('\x1B[31mНеверный ID\x1B[0m');
          break;
        }
        final old = repo.getById(id);
        if (old == null) {
          print('\x1B[31mГость не найден\x1B[0m');
          break;
        }
        print('Оставьте пустым, чтобы не менять');
        stdout.write('Новое имя (${old.name}): ');
        final name = stdin.readLineSync()?.trim();
        stdout.write('Новая профессия (${old.profession}): ');
        final profession = stdin.readLineSync()?.trim();
        stdout.write('Новые контакты (${old.contactInfo}): ');
        final contactInfo = stdin.readLineSync()?.trim();

        final updated = Guest(
          id: id,
          name: (name?.isEmpty ?? true) ? old.name : name!,
          profession: (profession?.isEmpty ?? true) ? old.profession : profession!,
          contactInfo: (contactInfo?.isEmpty ?? true) ? old.contactInfo : contactInfo!,
        );
        repo.update(updated);
        print('\x1B[32m✓ Гость обновлён\x1B[0m');
        break;

      case '4':
        final guests = repo.getAll();
        if (guests.isEmpty) {
          print('Нет гостей для удаления');
          break;
        }
        for (final g in guests) print(g);
        stdout.write('Введите ID для удаления: ');
        final idStr = stdin.readLineSync()?.trim() ?? '';
        final id = int.tryParse(idStr);
        if (id == null) {
          print('\x1B[31mНеверный ID\x1B[0m');
          break;
        }
        if (repo.delete(id)) {
          print('\x1B[32m✓ Гость удалён\x1B[0m');
        } else {
          print('\x1B[31mОшибка удаления\x1B[0m');
        }
        break;

      case '5':
        return;
    }
  }
}

void managePlatforms(PlatformRepository repo, PodcastRepository podcastRepo, PodcastDatabase db) {
  while (true) {
    print('\n--- УПРАВЛЕНИЕ ПЛАТФОРМАМИ ---');
    print('1. Добавить платформу');
    print('2. Список платформ');
    print('3. Редактировать платформу');
    print('4. Удалить платформу');
    print('5. Назад');
    stdout.write('Выберите: ');

    final choice = stdin.readLineSync()?.trim() ?? '';

    switch (choice) {
      case '1':
        final podcasts = podcastRepo.getAllWithHost();
        if (podcasts.isEmpty) {
          print('\x1B[31mСначала добавьте подкаст!\x1B[0m');
          break;
        }
        print('Доступные подкасты:');
        for (final p in podcasts) {
          print('${p['id']}: ${p['title']}');
        }
        stdout.write('ID подкаста: ');
        final podcastIdStr = stdin.readLineSync()?.trim() ?? '';
        final podcastId = int.tryParse(podcastIdStr);
        if (podcastId == null || podcastRepo.getById(podcastId) == null) {
          print('\x1B[31mНеверный ID подкаста\x1B[0m');
          break;
        }

        stdout.write('Название платформы: ');
        final name = stdin.readLineSync()?.trim() ?? '';
        stdout.write('URL: ');
        final url = stdin.readLineSync()?.trim() ?? '';

        final nameError = Validators.validateRequired(name, 'Название');
        if (nameError != null) {
          print('\x1B[31m$nameError\x1B[0m');
          break;
        }

        final id = repo.create(Platform(name: name, url: url, podcastId: podcastId));
        print('\x1B[32m✓ Платформа добавлена! ID: $id\x1B[0m');
        break;

      case '2':
        final platforms = repo.getAllWithPodcast();
        if (platforms.isEmpty) {
          print('Нет платформ');
        } else {
          for (final p in platforms) {
            print('ID: ${p['id']} | ${p['name']} | ${p['url']} | Подкаст: ${p['podcast_title']}');
          }
        }
        break;

      case '3':
        print('В разработке...');
        break;

      case '4':
        final platforms = repo.getAllWithPodcast();
        if (platforms.isEmpty) {
          print('Нет платформ для удаления');
          break;
        }
        for (final p in platforms) {
          print('ID: ${p['id']} | ${p['name']}');
        }
        stdout.write('Введите ID платформы для удаления: ');
        final idStr = stdin.readLineSync()?.trim() ?? '';
        final id = int.tryParse(idStr);
        if (id == null) {
          print('\x1B[31mНеверный ID\x1B[0m');
          break;
        }
        if (repo.delete(id)) {
          print('\x1B[32m✓ Платформа удалена\x1B[0m');
        } else {
          print('\x1B[31mОшибка удаления\x1B[0m');
        }
        break;

      case '5':
        return;
    }
  }
}