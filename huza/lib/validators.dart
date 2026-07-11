class Validators {
  Validators._();

  static const String aluEmailDomain = 'alustudent.com';
  static const String adminEmail = 'mamengisele@gmail.com';

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final trimmed = value.trim();
    final pattern = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    if (!pattern.hasMatch(trimmed)) return 'Enter a valid email';
    return null;
  }

  static String? aluStudentEmail(String? value) {
    final base = email(value);
    if (base != null) return base;
    final domain = value!.trim().split('@').last.toLowerCase();
    if (domain != aluEmailDomain) {
      return 'Students must use an @$aluEmailDomain email';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Minimum 8 characters';
    return null;
  }

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static bool isAdmin(String email) => email.trim().toLowerCase() == adminEmail;
}
