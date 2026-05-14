import 'package:test/test.dart';
import '../lib/validators/validators.dart';

void main() {
  group('Validators', () {
    test('validateRequired - пустая строка', () {
      expect(Validators.validateRequired('', 'Имя'), isNotNull);
      expect(Validators.validateRequired('   ', 'Имя'), isNotNull);
    });

    test('validateRequired - непустая строка', () {
      expect(Validators.validateRequired('Иван', 'Имя'), isNull);
    });

    test('validatePositiveInt - корректное число > 0', () {
      expect(Validators.validatePositiveInt('10', 'Длительность'), isNull);
      expect(Validators.validatePositiveInt('0', 'Длительность'), isNotNull);
      expect(Validators.validatePositiveInt('-5', 'Длительность'), isNotNull);
      expect(Validators.validatePositiveInt('abc', 'Длительность'), isNotNull);
    });

    test('validateDate - корректная дата', () {
      expect(Validators.validateDate('2025-05-13', 'Дата'), isNull);
      expect(Validators.validateDate('13.05.2025', 'Дата'), isNotNull);
      expect(Validators.validateDate('2025-13-45', 'Дата'), isNotNull);
    });

    test('validateEmail - корректный email', () {
      expect(Validators.validateEmail('test@example.com', 'Email'), isNull);
      expect(Validators.validateEmail('test@', 'Email'), isNotNull);
      expect(Validators.validateEmail('test', 'Email'), isNotNull);
    });
  });
}