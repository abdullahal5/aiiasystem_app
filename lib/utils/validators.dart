abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static const passwordRule = 'Use 8+ characters, a capital and a number';

  static String? name(String? value) =>
      (value ?? '').trim().isEmpty ? 'Enter your name' : null;

  static String? email(String? value) =>
      _email.hasMatch((value ?? '').trim()) ? null : 'Enter a valid email';

  static String? requiredPassword(String? value) =>
      (value ?? '').isEmpty ? 'Enter your password' : null;

  static String? newPassword(String? value) {
    final text = value ?? '';
    final valid =
        text.length >= 8 &&
        text.contains(RegExp('[A-Z]')) &&
        text.contains(RegExp('[0-9]'));
    return valid ? null : passwordRule;
  }
}
