import 'dart:io';
import 'dart:math';

String generateId() {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final random = Random();
  return String.fromCharCodes(
    Iterable.generate(8, (_) => chars.codeUnitAt(random.nextInt(chars.length))),
  );
}

String? readLineWithValidation(String prompt, String? Function(String) validator) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync() ?? '';
    final error = validator(input);
    if (error == null) {
      return input.trim();
    }
    print('\x1B[31mОшибка: $error\x1B[0m');
  }
}

void printMenu() {
  print('\n========== ПОДКАСТ-СТУДИЯ CLI ==========');
  print('1. Управление ведущими (Hosts)');
  print('2. Управление подкастами (Podcasts)');
  print('3. Управление выпусками (Episodes)');
  print('4. Управление гостями (Guests)');
  print('5. Управление платформами (Platforms)');
  print('6. Показать всё из БД');
  print('0. Выход');
  print('========================================');
  stdout.write('Выберите пункт: ');
}