import 'package:flutter_test/flutter_test.dart';
import 'package:brain_superstorm/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('isWhitespaceOnly returns true for whitespace', () {
      expect(Validators.isWhitespaceOnly('   '), true);
      expect(Validators.isWhitespaceOnly('\t\n'), true);
      expect(Validators.isWhitespaceOnly('hello'), false);
    });

    test('isSpecialCharOrEmojiOnly returns true for special chars only', () {
      expect(Validators.isSpecialCharOrEmojiOnly('!!!'), true);
      expect(Validators.isSpecialCharOrEmojiOnly('...'), true);
      expect(Validators.isSpecialCharOrEmojiOnly('hello!'), false);
    });

    test('isLengthValid checks min and max', () {
      expect(Validators.isLengthValid('a'), false);
      expect(Validators.isLengthValid('ab'), true);
      expect(Validators.isLengthValid('a' * 500), true);
      expect(Validators.isLengthValid('a' * 501), false);
    });

    test('isDuplicate detects duplicates after normalization', () {
      final List<String> previous = ['Hello World'];
      expect(Validators.isDuplicate('helloworld', previous), true);
      expect(Validators.isDuplicate('Hello World', previous), true);
      expect(Validators.isDuplicate('Something else', previous), false);
    });

    test('validate returns null for valid input', () {
      expect(Validators.validate('This is a valid idea', []), null);
    });

    test('validate returns error key for invalid input', () {
      expect(Validators.validate('   ', []), 'whitespace_only');
      expect(Validators.validate('a', []), 'too_short');
      expect(
        Validators.validate('Hello', ['Hello']),
        'duplicate',
      );
    });
  });
}
