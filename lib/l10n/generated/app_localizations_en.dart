// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BrainSuperstorm';

  @override
  String get homeTab => 'Home';

  @override
  String get archiveTab => 'Archive';

  @override
  String get inputHint => 'Enter your idea...';

  @override
  String get connectButton => 'Connect';

  @override
  String resultSectionHeader(String content) {
    return 'Results for my idea: $content';
  }

  @override
  String get noMatchesMessage =>
      'No similar ideas exist yet. You\'ve come up with a creative idea!';

  @override
  String get linkAction => 'Link';

  @override
  String get unlinkAction => 'Unlink';

  @override
  String get linkedToast => 'Idea linked';

  @override
  String get unlinkedToast => 'Idea unlinked';

  @override
  String get deleteConfirmTitle => 'Delete Idea';

  @override
  String get deleteConfirmMessage =>
      'Are you sure you want to delete this idea?';

  @override
  String get deleteConfirmYes => 'Delete';

  @override
  String get deleteConfirmNo => 'Cancel';

  @override
  String get offlineMessage =>
      'You are offline. Only idea recording is available.';

  @override
  String get errorSubmitFailed => 'Failed to search for similar ideas.';

  @override
  String get errorInputTooShort => 'Please enter at least 2 characters.';

  @override
  String get errorInputTooLong => 'Maximum 500 characters allowed.';

  @override
  String get errorWhitespaceOnly => 'Ideas cannot be whitespace only.';

  @override
  String get errorSpecialCharOnly =>
      'Ideas cannot be special characters or emojis only.';

  @override
  String get errorDuplicate => 'You have already submitted this idea.';

  @override
  String charCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String linkCount(int count) {
    return '$count links';
  }

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';

  @override
  String get ideaDeletedMessage => 'Idea deleted.';
}
