import 'package:brain_superstorm/core/constants/app_constants.dart';

class Validators {
  Validators._();

  static bool isWhitespaceOnly(String text) {
    return text.trim().isEmpty;
  }

  static bool isSpecialCharOrEmojiOnly(String text) {
    final String stripped = text.replaceAll(
      RegExp(
        r'[\s\p{P}\p{S}\p{So}\p{Sk}\p{Sc}\p{Sm}]',
        unicode: true,
      ),
      '',
    );
    return stripped.isEmpty;
  }

  static bool isLengthValid(String text) {
    return text.length >= AppConstants.kMinInputLength &&
        text.length <= AppConstants.kMaxInputLength;
  }

  static bool isDuplicate(String text, List<String> previousTexts) {
    final String normalized = _normalize(text);
    return previousTexts.any(
      (String previous) => _normalize(previous) == normalized,
    );
  }

  static String _normalize(String text) {
    return text.replaceAll(RegExp(r'[\s\p{P}\p{S}]', unicode: true), '').toLowerCase();
  }

  static String? validate(String text, List<String> previousTexts) {
    if (isWhitespaceOnly(text)) {
      return 'whitespace_only';
    }
    if (isSpecialCharOrEmojiOnly(text)) {
      return 'special_char_only';
    }
    if (!isLengthValid(text)) {
      if (text.length < AppConstants.kMinInputLength) {
        return 'too_short';
      }
      return 'too_long';
    }
    if (isDuplicate(text, previousTexts)) {
      return 'duplicate';
    }
    return null;
  }
}
