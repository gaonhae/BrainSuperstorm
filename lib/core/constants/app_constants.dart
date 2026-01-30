class AppConstants {
  AppConstants._();

  static const int kMaxInputLength = 500;
  static const int kMinInputLength = 2;
  static const double kSimilarityThreshold = 0.6;
  static const int kMaxResults = 5;
  static const int kApiTimeout = 15;
  static const int kMaxRetries = 3;
  static const int kPageSize = 20;

  static const String kDeviceIdKey = 'device_id';
  static const String kOfflineQueueKey = 'offline_queue';
}
