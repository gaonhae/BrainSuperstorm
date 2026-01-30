// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'BrainSuperstorm';

  @override
  String get homeTab => '홈';

  @override
  String get archiveTab => '보관함';

  @override
  String get inputHint => '아이디어를 입력하세요...';

  @override
  String get connectButton => '연결';

  @override
  String resultSectionHeader(String content) {
    return '내 아이디어에 대한 결과: $content';
  }

  @override
  String get noMatchesMessage => '아직 비슷한 아이디어가 없습니다. 창의적인 아이디어를 떠올리셨네요!';

  @override
  String get linkAction => '연결';

  @override
  String get unlinkAction => '연결 해제';

  @override
  String get linkedToast => '아이디어가 연결되었습니다';

  @override
  String get unlinkedToast => '아이디어 연결이 해제되었습니다';

  @override
  String get deleteConfirmTitle => '아이디어 삭제';

  @override
  String get deleteConfirmMessage => '이 아이디어를 삭제하시겠습니까?';

  @override
  String get deleteConfirmYes => '삭제';

  @override
  String get deleteConfirmNo => '취소';

  @override
  String get offlineMessage => '오프라인 상태입니다. 아이디어 기록만 가능합니다.';

  @override
  String get errorSubmitFailed => '비슷한 아이디어 검색에 실패했습니다.';

  @override
  String get errorInputTooShort => '최소 2자 이상 입력해주세요.';

  @override
  String get errorInputTooLong => '최대 500자까지 입력 가능합니다.';

  @override
  String get errorWhitespaceOnly => '공백만으로는 아이디어를 등록할 수 없습니다.';

  @override
  String get errorSpecialCharOnly => '특수문자나 이모지만으로는 아이디어를 등록할 수 없습니다.';

  @override
  String get errorDuplicate => '이미 동일한 아이디어를 제출하셨습니다.';

  @override
  String charCount(int current, int max) {
    return '$current/$max';
  }

  @override
  String linkCount(int count) {
    return '연결 $count개';
  }

  @override
  String get loading => '로딩 중...';

  @override
  String get retry => '다시 시도';

  @override
  String get ideaDeletedMessage => '아이디어가 삭제되었습니다.';
}
