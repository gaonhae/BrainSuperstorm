import 'dart:convert';
import 'package:brain_superstorm/core/constants/app_constants.dart';
import 'package:brain_superstorm/core/services/local_storage_service.dart';

class OfflineQueueService {
  final LocalStorageService _storage;

  OfflineQueueService(this._storage);

  List<Map<String, dynamic>> getAll() {
    final List<String>? items =
        _storage.getStringList(AppConstants.kOfflineQueueKey);
    if (items == null || items.isEmpty) {
      return [];
    }
    return items
        .map((String item) => json.decode(item) as Map<String, dynamic>)
        .toList();
  }

  Future<void> add(Map<String, dynamic> item) async {
    final List<String> items =
        _storage.getStringList(AppConstants.kOfflineQueueKey) ?? [];
    items.add(json.encode(item));
    await _storage.setStringList(AppConstants.kOfflineQueueKey, items);
  }

  Map<String, dynamic>? peek() {
    final List<Map<String, dynamic>> items = getAll();
    if (items.isEmpty) {
      return null;
    }
    return items.first;
  }

  Future<void> removeFirst() async {
    final List<String> items =
        _storage.getStringList(AppConstants.kOfflineQueueKey) ?? [];
    if (items.isNotEmpty) {
      items.removeAt(0);
      await _storage.setStringList(AppConstants.kOfflineQueueKey, items);
    }
  }

  bool get isEmpty => getAll().isEmpty;
  int get length => getAll().length;
}
