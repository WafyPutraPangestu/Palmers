class StringUtil {
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  static String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) => capitalize(word)).join(' ');
  }

  static String truncate(
    String text,
    int maxLength, {
    String ellipsis = '...',
  }) {
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength - ellipsis.length) + ellipsis;
  }

  static String removeHtmlTags(String htmlText) {
    final RegExp htmlTagRegExp = RegExp(r'<[^>]*>');
    return htmlText.replaceAll(htmlTagRegExp, '');
  }

  static bool isValidEmail(String email) {
    final RegExp emailRegExp = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegExp.hasMatch(email);
  }

  static bool isValidPhoneNumber(String phoneNumber) {
    final RegExp phoneRegExp = RegExp(r'^(\+62|62|0)8[1-9][0-9]{6,9}$');
    return phoneRegExp.hasMatch(
      phoneNumber.replaceAll(' ', '').replaceAll('-', ''),
    );
  }

  static String formatPhoneNumber(String phoneNumber) {
    String cleaned = phoneNumber.replaceAll(' ', '').replaceAll('-', '');

    if (cleaned.startsWith('+62')) {
      cleaned = cleaned.substring(3);
    } else if (cleaned.startsWith('62')) {
      cleaned = cleaned.substring(2);
    } else if (cleaned.startsWith('0')) {
      cleaned = cleaned.substring(1);
    }

    if (cleaned.length >= 9) {
      return '+62 ${cleaned.substring(0, 3)} ${cleaned.substring(3, 7)} ${cleaned.substring(7)}';
    }

    return phoneNumber;
  }

  static String getInitials(String name) {
    if (name.isEmpty) return '';

    final List<String> words = name.trim().split(' ');
    if (words.length == 1) {
      return words[0].substring(0, 1).toUpperCase();
    }

    return words
        .take(2)
        .map((word) => word.substring(0, 1).toUpperCase())
        .join();
  }

  static String maskString(
    String text, {
    int visibleStart = 2,
    int visibleEnd = 2,
    String maskChar = '*',
  }) {
    if (text.length <= visibleStart + visibleEnd) {
      return text;
    }

    final start = text.substring(0, visibleStart);
    final end = text.substring(text.length - visibleEnd);
    final maskLength = text.length - visibleStart - visibleEnd;

    return start + maskChar * maskLength + end;
  }

  static String maskEmail(String email) {
    if (!isValidEmail(email)) return email;

    final parts = email.split('@');
    final username = parts[0];
    final domain = parts[1];

    final maskedUsername = maskString(username, visibleStart: 2, visibleEnd: 0);
    return '$maskedUsername@$domain';
  }

  static String maskPhoneNumber(String phoneNumber) {
    final formatted = formatPhoneNumber(phoneNumber);
    final parts = formatted.split(' ');

    if (parts.length >= 4) {
      return '${parts[0]} ${parts[1]} **** ****';
    }

    return maskString(phoneNumber, visibleStart: 4, visibleEnd: 0);
  }

  static String generateRandomString(
    int length, {
    bool includeNumbers = true,
    bool includeSymbols = false,
  }) {
    const String letters =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const String numbers = '0123456789';
    const String symbols = '!@#\$%^&*()_+-=[]{}|;:,.<>?';

    String chars = letters;
    if (includeNumbers) chars += numbers;
    if (includeSymbols) chars += symbols;

    return List.generate(
      length,
      (index) =>
          chars[(DateTime.now().millisecondsSinceEpoch + index) % chars.length],
    ).join();
  }

  static String slugify(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }

  static bool isNullOrEmpty(String? text) {
    return text == null || text.trim().isEmpty;
  }

  static bool isNotNullOrEmpty(String? text) {
    return !isNullOrEmpty(text);
  }
}
