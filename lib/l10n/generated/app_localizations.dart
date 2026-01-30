import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ko, this message translates to:
  /// **'BrainSuperstorm'**
  String get appTitle;

  /// No description provided for @homeTab.
  ///
  /// In ko, this message translates to:
  /// **'홈'**
  String get homeTab;

  /// No description provided for @archiveTab.
  ///
  /// In ko, this message translates to:
  /// **'보관함'**
  String get archiveTab;

  /// No description provided for @inputHint.
  ///
  /// In ko, this message translates to:
  /// **'아이디어를 입력하세요...'**
  String get inputHint;

  /// No description provided for @connectButton.
  ///
  /// In ko, this message translates to:
  /// **'연결'**
  String get connectButton;

  /// No description provided for @resultSectionHeader.
  ///
  /// In ko, this message translates to:
  /// **'내 아이디어에 대한 결과: {content}'**
  String resultSectionHeader(String content);

  /// No description provided for @noMatchesMessage.
  ///
  /// In ko, this message translates to:
  /// **'아직 비슷한 아이디어가 없습니다. 창의적인 아이디어를 떠올리셨네요!'**
  String get noMatchesMessage;

  /// No description provided for @linkAction.
  ///
  /// In ko, this message translates to:
  /// **'연결'**
  String get linkAction;

  /// No description provided for @unlinkAction.
  ///
  /// In ko, this message translates to:
  /// **'연결 해제'**
  String get unlinkAction;

  /// No description provided for @linkedToast.
  ///
  /// In ko, this message translates to:
  /// **'아이디어가 연결되었습니다'**
  String get linkedToast;

  /// No description provided for @unlinkedToast.
  ///
  /// In ko, this message translates to:
  /// **'아이디어 연결이 해제되었습니다'**
  String get unlinkedToast;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'아이디어 삭제'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In ko, this message translates to:
  /// **'이 아이디어를 삭제하시겠습니까?'**
  String get deleteConfirmMessage;

  /// No description provided for @deleteConfirmYes.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get deleteConfirmYes;

  /// No description provided for @deleteConfirmNo.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get deleteConfirmNo;

  /// No description provided for @offlineMessage.
  ///
  /// In ko, this message translates to:
  /// **'오프라인 상태입니다. 아이디어 기록만 가능합니다.'**
  String get offlineMessage;

  /// No description provided for @errorSubmitFailed.
  ///
  /// In ko, this message translates to:
  /// **'비슷한 아이디어 검색에 실패했습니다.'**
  String get errorSubmitFailed;

  /// No description provided for @errorInputTooShort.
  ///
  /// In ko, this message translates to:
  /// **'최소 2자 이상 입력해주세요.'**
  String get errorInputTooShort;

  /// No description provided for @errorInputTooLong.
  ///
  /// In ko, this message translates to:
  /// **'최대 500자까지 입력 가능합니다.'**
  String get errorInputTooLong;

  /// No description provided for @errorWhitespaceOnly.
  ///
  /// In ko, this message translates to:
  /// **'공백만으로는 아이디어를 등록할 수 없습니다.'**
  String get errorWhitespaceOnly;

  /// No description provided for @errorSpecialCharOnly.
  ///
  /// In ko, this message translates to:
  /// **'특수문자나 이모지만으로는 아이디어를 등록할 수 없습니다.'**
  String get errorSpecialCharOnly;

  /// No description provided for @errorDuplicate.
  ///
  /// In ko, this message translates to:
  /// **'이미 동일한 아이디어를 제출하셨습니다.'**
  String get errorDuplicate;

  /// No description provided for @charCount.
  ///
  /// In ko, this message translates to:
  /// **'{current}/{max}'**
  String charCount(int current, int max);

  /// No description provided for @linkCount.
  ///
  /// In ko, this message translates to:
  /// **'연결 {count}개'**
  String linkCount(int count);

  /// No description provided for @loading.
  ///
  /// In ko, this message translates to:
  /// **'로딩 중...'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get retry;

  /// No description provided for @ideaDeletedMessage.
  ///
  /// In ko, this message translates to:
  /// **'아이디어가 삭제되었습니다.'**
  String get ideaDeletedMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
