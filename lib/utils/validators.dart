/// Form validators. Each returns an error message, or null when the value
/// is valid (the format Flutter's TextFormField expects).
class Validators {
  Validators._();

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your name';
    if (v.length < 2) return 'Name must be at least 2 characters';
    if (v.length > 60) return 'Name must be 60 characters or less';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email';
    if (!_email.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  /// Used on login: only checks that a password was typed.
  static String? requiredPassword(String? value) =>
      (value == null || value.isEmpty) ? 'Please enter your password' : null;

  /// Used on register: at least 8 characters with letters and numbers.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please choose a password';
    if (v.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Use both letters and numbers';
    }
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) =>
      (value) => value != original() ? 'Passwords do not match' : null;

  /// Whole number between [min] and [max].
  static String? Function(String?) intRange(String label, int min, int max) => (value) {
        final v = value?.trim() ?? '';
        if (v.isEmpty) return 'Please enter $label';
        final n = int.tryParse(v);
        if (n == null) return '$label must be a whole number';
        if (n < min || n > max) return '$label must be between $min and $max';
        return null;
      };

  static String? Function(String?) text(String label, {int min = 1, int max = 500, bool required = true}) =>
      (value) {
        final v = value?.trim() ?? '';
        if (v.isEmpty) return required ? 'Please enter $label' : null;
        if (v.length < min) return '$label must be at least $min characters';
        if (v.length > max) return '$label must be $max characters or less';
        return null;
      };
}
