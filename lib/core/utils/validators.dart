abstract final class Validators {
  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email wajib diisi';
    final pattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return pattern.hasMatch(text) ? null : 'Format email tidak valid';
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Password wajib diisi';
    }
    if (text.length < 8) {
      return 'Password minimal 8 karakter';
    }
    return null;
  }

  static String? passwordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    return value == password ? null : 'Konfirmasi password tidak sama';
  }

  static String? phoneIndonesia(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Nomor telepon wajib diisi';
    final pattern = RegExp(r'^(\+62|62|0)8[0-9]{8,11}$');
    return pattern.hasMatch(text)
        ? null
        : 'Gunakan format nomor Indonesia yang valid';
  }

  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi';
    }
    return null;
  }
}
