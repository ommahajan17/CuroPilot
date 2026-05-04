/// Form Validation Utilities - Professional Grade Validation
/// Handles: Email, Phone, Password, and general field validation
library;

class FormValidators {
  // Email Regex Pattern - RFC 5322 simplified
  static const String _emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

  // Phone Regex - Exactly 10 digits
  static const String _phonePattern = r'^[0-9]{10}$';


  // ✅ EMAIL VALIDATION
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final email = value.trim().toLowerCase();
    final emailRegex = RegExp(_emailPattern);

    if (!emailRegex.hasMatch(email)) {
      return 'Invalid email format (e.g., user@gmail.com)';
    }

    // Check for common email domains (optional but recommended)
    if (!email.contains('@')) {
      return 'Email must contain @';
    }

    final domain = email.split('@').last;
    if (!domain.contains('.')) {
      return 'Email domain must have extension (.com, .org, etc.)';
    }

    return null; // ✅ Valid
  }

  // ✅ PHONE VALIDATION
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    final phone = value.trim().replaceAll(RegExp(r'[^0-9]'), '');

    if (phone.length != 10) {
      return 'Phone must be exactly 10 digits';
    }

    final phoneRegex = RegExp(_phonePattern);
    if (!phoneRegex.hasMatch(phone)) {
      return 'Phone can contain only numbers (0-9)';
    }

    // Additional validation: first digit should not be 0 or 1
    if (phone.startsWith('0') || phone.startsWith('1')) {
      return 'Invalid phone number';
    }

    return null; // ✅ Valid
  }

  // ✅ PASSWORD VALIDATION
  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (value.length > 32) {
      return 'Password must not exceed 32 characters';
    }

    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(value);
    final hasNumber = RegExp(r'[0-9]').hasMatch(value);
    final specialChars = '!@#\$%^&*()_+-=[]{};\'",./<>?|`~';
    final hasSpecialChar = specialChars.split('').any((char) => value.contains(char));

    if (!hasLetter) {
      return 'Password must contain at least 1 letter (A-Z, a-z)';
    }

    if (!hasNumber) {
      return 'Password must contain at least 1 number (0-9)';
    }

    if (!hasSpecialChar) {
      return 'Password must contain 1 special character';
    }

    return null; // ✅ Valid
  }

  // ✅ GENERAL TEXT VALIDATION
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }

    if (value.trim().length < 3) {
      return 'Name must be at least 3 characters';
    }

    if (value.trim().length > 50) {
      return 'Name must not exceed 50 characters';
    }

    // Only letters, spaces, and hyphens
    if (!RegExp(r"^[a-zA-Z\s'-]+$").hasMatch(value.trim())) {
      return 'Name can only contain letters, spaces, and hyphens';
    }

    return null; // ✅ Valid
  }

  // ✅ LICENSE VALIDATION
  static String? validateLicense(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Medical license is required';
    }

    if (value.trim().length < 5) {
      return 'Invalid license format (minimum 5 characters)';
    }

    if (value.trim().length > 20) {
      return 'Invalid license format (maximum 20 characters)';
    }

    return null; // ✅ Valid
  }

  // ✅ GET PASSWORD STRENGTH INDICATOR
  static Map<String, dynamic> getPasswordStrength(String password) {
    if (password.isEmpty) {
      return {
        'strength': 'None',
        'color': 0xFFCCCCCC, // Gray
        'percent': 0.0,
      };
    }

    int strengthScore = 0;
    String strength = 'Weak';
    int color = 0xFFD32F2F; // Red

    // Check length
    if (password.length >= 8) strengthScore++;
    if (password.length >= 12) strengthScore++;
    if (password.length >= 16) strengthScore++;

    // Check character types
    if (RegExp(r'[a-z]').hasMatch(password)) strengthScore++;
    if (RegExp(r'[A-Z]').hasMatch(password)) strengthScore++;
    if (RegExp(r'[0-9]').hasMatch(password)) strengthScore++;
    // Check for special characters
    const specialChars = '!@#\$%^&*()_+-=[]{};\'",./<>?|`~';
    if (specialChars.split('').any((char) => password.contains(char))) strengthScore++;

    // Determine strength
    if (strengthScore <= 3) {
      strength = 'Weak';
      color = 0xFFD32F2F; // Red
    } else if (strengthScore <= 5) {
      strength = 'Fair';
      color = 0xFFFFA500; // Orange
    } else if (strengthScore <= 7) {
      strength = 'Good';
      color = 0xFFFFC107; // Yellow
    } else {
      strength = 'Strong';
      color = 0xFF4CAF50; // Green
    }

    return {
      'strength': strength,
      'color': color,
      'percent': (strengthScore / 7).clamp(0.0, 1.0),
    };
  }

  // ✅ VALIDATE MULTIPLE FIELDS AT ONCE
  static Map<String, String> validateRegistration({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String license,
    required String gender,
    required String hospitalId,
    required String role,
  }) {
    Map<String, String> errors = {};

    final nameError = validateName(name);
    if (nameError != null) errors['name'] = nameError;

    final emailError = validateEmail(email);
    if (emailError != null) errors['email'] = emailError;

    final phoneError = validatePhoneNumber(phone);
    if (phoneError != null) errors['phone'] = phoneError;

    final passwordError = validatePassword(password);
    if (passwordError != null) errors['password'] = passwordError;

    final licenseError = validateLicense(license);
    if (licenseError != null) errors['license'] = licenseError;

    if (gender.trim().isEmpty) {
      errors['gender'] = 'Gender selection is required';
    }

    if (hospitalId.trim().isEmpty) {
      errors['hospital'] = 'Hospital selection is required';
    }

    if (role.trim().isEmpty) {
      errors['role'] = 'Role selection is required';
    }

    return errors;
  }

  // ✅ VALIDATE LOGIN
  static Map<String, String> validateLogin({
    required String email,
    required String password,
  }) {
    Map<String, String> errors = {};

    final emailError = validateEmail(email);
    if (emailError != null) errors['email'] = emailError;

    if (password.trim().isEmpty) {
      errors['password'] = 'Password is required';
    }

    return errors;
  }

  // ✅ GET FIELD HELPER TEXT
  static String getPhoneHelper() =>
      'Enter 10-digit mobile number (0-9 only)\nFirst digit cannot be 0 or 1';

  static String getEmailHelper() =>
      'Valid email format required (e.g., user@gmail.com)\nMust contain @ and valid domain';

  static String getPasswordHelper() =>
      'Min 8 characters • Must include letter, number, and symbol';


  static String getNameHelper() =>
      'Full name (3-50 characters)\nLetters, spaces, and hyphens only';

  static String getLicenseHelper() =>
      'Medical license (5-20 characters)';
}
