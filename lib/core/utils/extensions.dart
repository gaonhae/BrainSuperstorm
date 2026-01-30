import 'package:intl/intl.dart';

extension DateTimeExtension on DateTime {
  String toRelativeTime() {
    final Duration diff = DateTime.now().difference(this);

    if (diff.inSeconds < 60) {
      return '방금 전';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}분 전';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}시간 전';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}일 전';
    } else {
      return DateFormat('yyyy.MM.dd').format(this);
    }
  }

  String toFormattedDate() {
    return DateFormat('yyyy.MM.dd HH:mm').format(this);
  }
}

extension StringExtension on String {
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) {
      return this;
    }
    return '${substring(0, maxLength - suffix.length)}$suffix';
  }
}
