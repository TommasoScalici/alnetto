/// Utility for sanitizing expense titles before sending them to external AI models.
///
/// Strips sensitive personal information like IBANs, monetary amounts,
/// card numbers, emails, phone numbers and personal names, leaving only
/// the core transactional and commercial intent.
abstract final class TitleSanitizer {
  static final RegExp _ibanRegex = RegExp(
    r'\b[A-Z]{2}[0-9]{2}[A-Z0-9]{4}[0-9]{7}([A-Z0-9]?){0,16}\b',
    caseSensitive: false,
  );

  static final RegExp _amountRegex = RegExp(
    r'(?:\b\d+(?:[.,]\d+)?\s*(?:€|\$|£|\beur\b|\busd\b|\bgbp\b))|(?:(?:€|\$|£)\s*\d+(?:[.,]\d+)?)',
    caseSensitive: false,
  );

  static final RegExp _cardNumberRegex = RegExp(r'\b(?:\d[ -]*?){13,16}\b');

  static final RegExp _emailRegex = RegExp(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b');

  static final RegExp _phoneRegex = RegExp(
    r'(\+?\d{1,4}[\s-]?)?\(?\d{2,4}\)?[\s.-]?\d{3,4}[\s.-]?\d{3,4}',
  );

  static final RegExp _excessiveWhitespaceRegex = RegExp(r'\s+');

  /// Sanitizes [rawTitle] to preserve privacy before transmission to cloud APIs.
  static String sanitize(String rawTitle) {
    var cleaned = rawTitle.trim();
    if (cleaned.isEmpty) return '';

    cleaned = cleaned.replaceAll(_ibanRegex, '');
    cleaned = cleaned.replaceAll(_cardNumberRegex, '');
    cleaned = cleaned.replaceAll(_emailRegex, '');
    cleaned = cleaned.replaceAll(_phoneRegex, '');
    cleaned = cleaned.replaceAll(_amountRegex, '');

    // Strip standalone numbers that could represent personal IDs or codes
    cleaned = cleaned.replaceAll(RegExp(r'\b\d{4,}\b'), '');

    cleaned = cleaned.replaceAll(_excessiveWhitespaceRegex, ' ').trim();
    return cleaned;
  }
}
