// Client-side application firewall: input sanitization, XSS/injection blocking,
// strict URL protocol allowlisting, and form submission rate limiting.

class SecurityValidationException implements Exception {
  final String message;
  const SecurityValidationException(this.message);

  @override
  String toString() => message;
}

class SecurityGuard {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phoneAllowedRegex = RegExp(r'^[0-9+\-\s()]{7,25}$');
  static final RegExp _xssPattern = RegExp(
    r'(<\s*(script|iframe|object|embed|svg|img|style|link)|javascript\s*:|vbscript\s*:|data\s*:text/html|on[a-z]+\s*=)',
    caseSensitive: false,
  );
  static final RegExp _controlChars = RegExp(
    r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F\u200B-\u200D\uFEFF]',
  );

  /// Only allow safe external protocols (`https`, `tel`, `mailto`) to prevent
  /// `javascript:`, `data:`, or `file:` injection from dynamic backend fields.
  static bool isSafeExternalUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty || trimmed == '#') return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return false;
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'https' || scheme == 'tel' || scheme == 'mailto';
  }

  /// Only permit HTTPS image URLs for network images.
  static bool isSafeImageUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null && uri.scheme.toLowerCase() == 'https' && uri.host.isNotEmpty;
  }

  /// Strips invisible control / zero-width spoofing characters and trims.
  static String sanitizeText(String input, {int maxLength = 500}) {
    final cleaned = input.replaceAll(_controlChars, '').trim();
    if (cleaned.length <= maxLength) return cleaned;
    return cleaned.substring(0, maxLength);
  }

  /// Detects common XSS / HTML injection attempts.
  static bool containsSuspiciousPayload(String input) {
    return _xssPattern.hasMatch(input);
  }

  static String? validateName(String? value) {
    final clean = sanitizeText(value ?? '', maxLength: 120);
    if (clean.length < 2) return 'Please enter your full name';
    if (containsSuspiciousPayload(clean)) return 'Invalid characters detected';
    return null;
  }

  static String? validatePhone(String? value) {
    final clean = sanitizeText(value ?? '', maxLength: 25);
    if (clean.isEmpty) return 'Phone number is required';
    if (!_phoneAllowedRegex.hasMatch(clean)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final clean = sanitizeText(value ?? '', maxLength: 160).toLowerCase();
    if (clean.isEmpty) return 'Email address is required';
    if (!_emailRegex.hasMatch(clean)) return 'Enter a valid email address';
    return null;
  }

  static String? validateMessage(
    String? value, {
    required bool requiredField,
    int minLength = 5,
    int maxLength = 500,
  }) {
    final clean = sanitizeText(value ?? '', maxLength: maxLength);
    if (requiredField && clean.length < minLength) {
      return 'Please share at least $minLength characters';
    }
    if (containsSuspiciousPayload(clean)) {
      return 'HTML or script tags are not allowed';
    }
    return null;
  }
}

/// Client-side anti-spam rate limiter & bot-speed check for public forms.
/// Works alongside the PostgreSQL server-side rate-limit trigger.
class FormRateLimiter {
  static final Map<String, List<DateTime>> _history = {};

  /// Throws [SecurityValidationException] if the form is being spammed or
  /// submitted faster than humanly possible (< 1.2s after screen open).
  static void checkAndRecord({
    required String formKey,
    DateTime? formMountedAt,
    int maxAttempts = 3,
    Duration window = const Duration(minutes: 5),
    Duration minInterval = const Duration(seconds: 15),
  }) {
    final now = DateTime.now();

    if (formMountedAt != null &&
        now.difference(formMountedAt) < const Duration(milliseconds: 1200)) {
      throw const SecurityValidationException(
        'Please wait a moment before submitting the form.',
      );
    }

    final timestamps = _history.putIfAbsent(formKey, () => <DateTime>[]);
    timestamps.removeWhere((t) => now.difference(t) > window);

    if (timestamps.isNotEmpty &&
        now.difference(timestamps.last) < minInterval) {
      throw const SecurityValidationException(
        'Please wait a few seconds before sending another request.',
      );
    }

    if (timestamps.length >= maxAttempts) {
      throw const SecurityValidationException(
        'Too many submissions. Please try again in a few minutes.',
      );
    }

    timestamps.add(now);
  }

  static void resetForTest() => _history.clear();
}
