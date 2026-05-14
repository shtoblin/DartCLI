class Validators {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Поле "$fieldName" обязательно для заполнения';
    }
    return null;
  }

  static String? validatePositiveInt(String value, String fieldName) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Поле "$fieldName" обязательно';
    }
    final number = int.tryParse(trimmed);
    if (number == null) {
      return 'Поле "$fieldName" должно быть целым числом';
    }
    if (number <= 0) {
      return 'Поле "$fieldName" должно быть больше 0';
    }
    return null;
  }

  static String? validateDate(String value, String fieldName) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Поле "$fieldName" обязательно';
    }
    final date = DateTime.tryParse(trimmed);
    if (date == null) {
      return 'Поле "$fieldName" должно быть в формате ГГГГ-ММ-ДД';
    }
    return null;
  }

  static String? validateEmail(String value, String fieldName) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Поле "$fieldName" обязательно';
    }
    if (!trimmed.contains('@') || !trimmed.contains('.')) {
      return 'Поле "$fieldName" должно быть корректным email';
    }
    return null;
  }
}