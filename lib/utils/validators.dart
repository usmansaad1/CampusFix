import 'constants.dart';

/// Form validation rules used by every input form in the app.
class Validators {
  static final RegExp _emailRegex =
      RegExp(r'^[\w.+-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$');

  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Sign up only accepts university emails.
  static String? universityEmail(String? value) {
    final error = email(value);
    if (error != null) return error;
    final domain = '@${AppConfig.universityDomain}';
    if (!value!.trim().toLowerCase().endsWith(domain)) {
      return 'Use your university email (ending with $domain)';
    }
    return null;
  }

  /// Password rules for new accounts.
  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Password must contain letters and numbers';
    }
    return null;
  }

  /// Login only checks that a password was typed.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != original) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 3) {
      return 'Name must be at least 3 characters';
    }
    if (!RegExp(r"^[a-zA-Z .'-]+$").hasMatch(value.trim())) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  static String? title(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Title is required';
    }
    if (value.trim().length < 5) {
      return 'Title must be at least 5 characters';
    }
    if (value.trim().length > 60) {
      return 'Title must be 60 characters or less';
    }
    return null;
  }

  static String? description(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Description is required';
    }
    if (value.trim().length < 10) {
      return 'Please describe the problem in at least 10 characters';
    }
    return null;
  }

  static String? room(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Room is required';
    }
    if (value.trim().length > 20) {
      return 'Room must be 20 characters or less';
    }
    return null;
  }

  static String? remark(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please add a short remark for the students';
    }
    if (value.trim().length < 5) {
      return 'Remark must be at least 5 characters';
    }
    return null;
  }

  /// Phone is optional, but if typed it must be a valid Pakistani number.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^03\d{9}$').hasMatch(value.trim())) {
      return 'Enter a valid number like 03001234567';
    }
    return null;
  }
}
