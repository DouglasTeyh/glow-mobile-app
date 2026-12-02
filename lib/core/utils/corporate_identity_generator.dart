class CorporateIdentityGenerator {
  static String generateCorporateEmail({
    required String fullName,
    required String birthDate,
    required String establishmentName,
    Set<String> existingEmails = const {},
  }) {
    var cleanFullName = fullName.trim();
    if (cleanFullName.isEmpty) {
      cleanFullName = 'usuario';
    }

    final firstToken = cleanFullName.split(RegExp(r'\s+')).first;
    var firstNameNormalized = normalizeSlug(firstToken);
    if (firstNameNormalized.isEmpty) {
      firstNameNormalized = 'user';
    }

    var day2Digits = '01';
    var year4Digits = '2000';

    final trimmedDate = birthDate.trim();
    if (trimmedDate.contains('/')) {
      final parts = trimmedDate.split('/');
      if (parts.length >= 3) {
        day2Digits = _parseLeadingInt(parts[0], 1).toString().padLeft(2, '0');
        year4Digits = _parseLeadingInt(parts[2], 2000).toString().padLeft(4, '0');
      }
    } else if (trimmedDate.contains('-')) {
      final parts = trimmedDate.split('-');
      if (parts.length >= 3) {
        if (parts[0].length == 4) {
          year4Digits = _parseLeadingInt(parts[0], 2000).toString().padLeft(4, '0');
          day2Digits = _parseLeadingInt(parts[2], 1).toString().padLeft(2, '0');
        } else {
          day2Digits = _parseLeadingInt(parts[0], 1).toString().padLeft(2, '0');
          year4Digits = _parseLeadingInt(parts[2], 2000).toString().padLeft(4, '0');
        }
      }
    } else {
      final digits = trimmedDate.replaceAll(RegExp(r'\D'), '');
      if (digits.length == 8) {
        day2Digits = digits.substring(0, 2);
        year4Digits = digits.substring(4, 8);
      }
    }

    var establishmentSlug = normalizeSlug(establishmentName);
    if (establishmentSlug.isEmpty) {
      establishmentSlug = 'glowsalon';
    }

    final basePrefix = '$firstNameNormalized$day2Digits$year4Digits.$establishmentSlug';
    final candidate = '$basePrefix@glow.com'.toLowerCase();

    if (!existingEmails.contains(candidate)) {
      return candidate;
    }

    var suffix = 1;
    while (existingEmails.contains('$basePrefix$suffix@glow.com'.toLowerCase())) {
      suffix++;
    }
    return '$basePrefix$suffix@glow.com'.toLowerCase();
  }

  static String normalizeSlug(String input) {
    var text = input.trim().toLowerCase();
    const withDia = 'ÀÁÂÃÄÅàáâãäåÒÓÔÕÖØòóôõöøÈÉÊËèéêëÇçÌÍÎÏìíîïÙÚÛÜùúûüÿÑñ';
    const withoutDia = 'AAAAAAaaaaaaOOOOOOooooooEEEEeeeeCcIIIIiiiiUUUUuuuuyNn';

    for (var i = 0; i < withDia.length; i++) {
      text = text.replaceAll(withDia[i], withoutDia[i]);
    }
    return text.replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  static int _parseLeadingInt(String val, int fallback) {
    final digits = val.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? fallback : (int.tryParse(digits) ?? fallback);
  }
}

