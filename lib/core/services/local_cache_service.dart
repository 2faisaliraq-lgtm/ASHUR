import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// خدمة التخزين المؤقت المحلي
class LocalCacheService {
  factory LocalCacheService() => _instance;
  LocalCacheService._internal();

  static final LocalCacheService _instance = LocalCacheService._internal();

  static const String _cachePrefix = 'ashur_cache_';

  String _prefKey(String key) =>
      key.startsWith(_cachePrefix) ? key : '$_cachePrefix$key';

  SharedPreferences? _prefs;

  /// تهيئة الخدمة
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// حفظ البيانات في التخزين المؤقت
  Future<bool> setCache(String key, dynamic data, {Duration? expiry}) async {
    await init();

    final cacheData = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'expiry': expiry?.inMilliseconds,
    };

    return _prefs!.setString(_prefKey(key), jsonEncode(cacheData));
  }

  /// استرجاع البيانات من التخزين المؤقت
  Future<T?> getCache<T>(String key) async {
    await init();

    final cacheString = _prefs!.getString(_prefKey(key));
    if (cacheString == null) return null;

    try {
      final decoded = jsonDecode(cacheString);
      if (decoded is! Map<String, dynamic>) {
        await removeCache(key);
        return null;
      }
      final timestamp = decoded['timestamp'];
      final expiry = decoded['expiry'];
      if (timestamp is! int) {
        await removeCache(key);
        return null;
      }

      // التحقق من انتهاء الصلاحية
      if (expiry is int) {
        final expiryTime = DateTime.fromMillisecondsSinceEpoch(
          timestamp + expiry,
        );
        if (DateTime.now().isAfter(expiryTime)) {
          await removeCache(key);
          return null;
        }
      }

      final value = decoded['data'];
      return value is T ? value : null;
    } on Object catch (_) {
      // إزالة البيانات التالفة
      await removeCache(key);
      return null;
    }
  }

  /// إزالة البيانات من التخزين المؤقت
  Future<bool> removeCache(String key) async {
    await init();
    return _prefs!.remove(_prefKey(key));
  }

  /// مسح جميع البيانات المؤقتة الخاصة بالتطبيق فقط
  Future<bool> clearCache() async {
    await init();
    final keys = _prefs!
        .getKeys()
        .where((k) => k.startsWith(_cachePrefix))
        .toList();
    for (final key in keys) {
      await _prefs!.remove(key);
    }
    return true;
  }

  /// التحقق من وجود البيانات في التخزين المؤقت
  Future<bool> hasCache(String key) async {
    await init();
    return _prefs!.containsKey(_prefKey(key));
  }

  /// الحصول على جميع مفاتيح التخزين المؤقت
  Future<Set<String>> getAllKeys() async {
    await init();
    return _prefs!.getKeys().where((k) => k.startsWith(_cachePrefix)).toSet();
  }

  /// مسح البيانات المنتهية الصلاحية
  Future<void> cleanExpiredCache() async {
    await init();

    final keys = await getAllKeys();
    final now = DateTime.now();

    for (final key in keys) {
      final cacheString = _prefs!.getString(key);
      if (cacheString == null) continue;

      try {
        final decoded = jsonDecode(cacheString);
        if (decoded is! Map<String, dynamic>) {
          await _prefs!.remove(key);
          continue;
        }
        final timestamp = decoded['timestamp'];
        final expiry = decoded['expiry'];

        if (timestamp is int && expiry is int) {
          final expiryTime = DateTime.fromMillisecondsSinceEpoch(
            timestamp + expiry,
          );
          if (now.isAfter(expiryTime)) {
            await _prefs!.remove(key);
          }
        }
      } on Object catch (_) {
        // إزالة البيانات التالفة
        await _prefs!.remove(key);
      }
    }
  }

  /// إنشاء مفتاح تخزين مؤقت للصيانة
  static String maintenanceKey(String organizationEmail, {String? suffix}) {
    return 'maintenance_$organizationEmail${suffix != null ? '_$suffix' : ''}';
  }

  /// إنشاء مفتاح تخزين مؤقت للمعدات
  static String equipmentKey(String organizationEmail) {
    return 'equipment_$organizationEmail';
  }

  /// إنشاء مفتاح تخزين مؤقت للإحصائيات
  static String statsKey(String organizationEmail) {
    return 'stats_$organizationEmail';
  }
}
