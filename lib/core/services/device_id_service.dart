import 'package:uuid/uuid.dart';
import 'package:brain_superstorm/core/constants/app_constants.dart';
import 'package:brain_superstorm/core/services/local_storage_service.dart';

class DeviceIdService {
  final LocalStorageService _storage;
  String? _cachedDeviceId;

  DeviceIdService(this._storage);

  String getDeviceId() {
    if (_cachedDeviceId != null) {
      return _cachedDeviceId!;
    }

    final String? storedId = _storage.getString(AppConstants.kDeviceIdKey);
    if (storedId != null) {
      _cachedDeviceId = storedId;
      return storedId;
    }

    final String newId = const Uuid().v4();
    _storage.setString(AppConstants.kDeviceIdKey, newId);
    _cachedDeviceId = newId;
    return newId;
  }
}
