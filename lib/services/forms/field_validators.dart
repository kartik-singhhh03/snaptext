/// Format warnings for critical fields — never auto-correct.
abstract final class FieldValidators {
  static FieldWarning? inspect(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;

    // Digits with OCR letter confusions (O/I/l) still count as phone-like.
    final phoneLike = text.replaceAll(RegExp(r'[OoIl]'), '0');
    if (_looksLikePhone(text) || _looksLikePhone(phoneLike)) {
      final digits = phoneLike.replaceAll(RegExp(r'\D'), '');
      if (digits.length < 8 || digits.length > 15) {
        return FieldWarning(
          kind: FieldWarningKind.phone,
          message: 'Phone-like value has unusual digit count — review',
          raw: text,
        );
      }
      if (RegExp(r'[OoIl]').hasMatch(text)) {
        return FieldWarning(
          kind: FieldWarningKind.phone,
          message: 'Phone may confuse O/0 or I/1 — review, not auto-fixed',
          raw: text,
        );
      }
    }

    if (_looksLikeDate(text) && !_isPlausibleDate(text)) {
      return FieldWarning(
        kind: FieldWarningKind.date,
        message: 'Date-like text looks incomplete — review',
        raw: text,
      );
    }

    if (_looksLikeAmount(text) && RegExp(r'[OoIl]').hasMatch(text)) {
      return FieldWarning(
        kind: FieldWarningKind.amount,
        message: 'Amount may confuse letters with digits — review',
        raw: text,
      );
    }

    if (_looksLikeId(text) && RegExp(r'[OoIl]').hasMatch(text)) {
      return FieldWarning(
        kind: FieldWarningKind.id,
        message: 'ID/code may confuse O/0 or I/1 — review',
        raw: text,
      );
    }

    return null;
  }

  static bool _looksLikePhone(String text) =>
      RegExp(r'^[\d\s+\-()]{8,}$').hasMatch(text) &&
      RegExp(r'\d').allMatches(text).length >= 8;

  static bool _looksLikeDate(String text) =>
      RegExp(r'\d{1,4}[-/.]\d{1,2}[-/.]\d{1,4}').hasMatch(text) ||
      RegExp(r'\d{1,2}\s+[A-Za-z]{3,9}\s+\d{2,4}').hasMatch(text);

  static bool _isPlausibleDate(String text) {
    final m = RegExp(r'(\d{1,4})[-/.](\d{1,2})[-/.](\d{1,4})').firstMatch(text);
    if (m == null) return true;
    final a = int.tryParse(m.group(1)!);
    final b = int.tryParse(m.group(2)!);
    final c = int.tryParse(m.group(3)!);
    if (a == null || b == null || c == null) return false;
    // Basic bounds only — do not rewrite.
    if (b < 1 || b > 31) return false;
    return true;
  }

  static bool _looksLikeAmount(String text) =>
      RegExp(r'(₹|Rs\.?|INR|\$)\s*[\d,]+(\.\d{1,2})?', caseSensitive: false)
          .hasMatch(text) ||
      RegExp(r'^[\d,]+\.\d{2}$').hasMatch(text);

  static bool _looksLikeId(String text) =>
      RegExp(r'^[A-Za-z0-9][A-Za-z0-9\-/]{4,}$').hasMatch(text) &&
      RegExp(r'\d').hasMatch(text) &&
      RegExp(r'[A-Za-z]').hasMatch(text);
}

enum FieldWarningKind { phone, date, amount, id, other }

class FieldWarning {
  const FieldWarning({
    required this.kind,
    required this.message,
    required this.raw,
  });

  final FieldWarningKind kind;
  final String message;
  final String raw;
}
