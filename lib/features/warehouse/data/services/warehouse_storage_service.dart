import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/warehouse_model.dart';

/// Enterprise Offline Storage Service for Warehouse Module.
/// Utilizes SharedPreferences for caching JSON data.
class WarehouseStorageService {
  final SharedPreferences _prefs;
  static const String _cacheKey = 'zinga_enterprise_warehouses_cache';

  WarehouseStorageService(this._prefs);

  /// Caches the list of warehouses locally for offline support.
  Future<void> cacheWarehouses(List<WarehouseModel> warehouses) async {
    final List<Map<String, dynamic>> jsonList = warehouses.map((w) => w.toJson()).toList();
    final String jsonString = jsonEncode(jsonList);
    await _prefs.setString(_cacheKey, jsonString);
  }

  /// Retrieves the cached warehouses when the network is unavailable.
  List<WarehouseModel> getCachedWarehouses() {
    final String? jsonString = _prefs.getString(_cacheKey);
    if (jsonString == null) return [];

    try {
      final List<dynamic> decodedList = jsonDecode(jsonString) as List<dynamic>;
      return decodedList
          .map((item) => WarehouseModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Return empty if cache is corrupted
      return [];
    }
  }

  /// Clears the local cache securely.
  Future<void> clearCache() async {
    await _prefs.remove(_cacheKey);
  }
}