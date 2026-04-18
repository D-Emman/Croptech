import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/user.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Secure storage methods (for sensitive data)
  Future<void> setSecureString(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  Future<String?> getSecureString(String key) async {
    return await _secureStorage.read(key: key);
  }

  Future<void> deleteSecureString(String key) async {
    await _secureStorage.delete(key: key);
  }

  // Preferences storage methods (for non-sensitive data)
  Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  String? getString(String key) {
    return _prefs?.getString(key);
  }

  Future<void> setInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }

  int? getInt(String key) {
    return _prefs?.getInt(key);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  Future<void> setDouble(String key, double value) async {
    await _prefs?.setDouble(key, value);
  }

  double? getDouble(String key) {
    return _prefs?.getDouble(key);
  }

  Future<void> setStringList(String key, List<String> value) async {
    await _prefs?.setStringList(key, value);
  }

  List<String>? getStringList(String key) {
    return _prefs?.getStringList(key);
  }

  // User-specific storage
  Future<void> saveUser(User user) async {
    final userJson = json.encode(user.toJson());
    await setString('user', userJson);
  }

  Future<User?> getUser() async {
    final userJson = getString('user');
    if (userJson != null) {
      try {
        return User.fromJson(json.decode(userJson));
      } catch (e) {
        print('Error parsing user: $e');
        return null;
      }
    }
    return null;
  }

  Future<void> saveToken(String token) async {
    // Store token in secure storage
    await setSecureString('token', token);
    // Also store in preferences for quick access (less secure but convenient)
    await setString('auth_token', token);
  }

  Future<String?> getToken() async {
    // Try secure storage first
    String? token = await getSecureString('token');
    if (token == null) {
      // Fallback to preferences
      token = getString('auth_token');
    }
    return token;
  }

  Future<void> deleteToken() async {
    await deleteSecureString('token');
    await _prefs?.remove('auth_token');
  }

  // Theme preferences
  Future<void> setThemeMode(bool isDarkMode) async {
    await setBool('is_dark_mode', isDarkMode);
  }

  bool getThemeMode() {
    return getBool('is_dark_mode') ?? false;
  }

  // Language preferences
  Future<void> setLanguage(String languageCode) async {
    await setString('language', languageCode);
  }

  String getLanguage() {
    return getString('language') ?? 'en';
  }

  // App settings
  Future<void> setNotificationEnabled(bool enabled) async {
    await setBool('notifications_enabled', enabled);
  }

  bool getNotificationEnabled() {
    return getBool('notifications_enabled') ?? true;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await setBool('biometric_enabled', enabled);
  }

  bool getBiometricEnabled() {
    return getBool('biometric_enabled') ?? false;
  }

  // Cache management
  Future<void> setCache(String key, dynamic data, {Duration? expiry}) async {
    final cacheItem = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'expiry': expiry?.inMilliseconds,
    };
    await setString('cache_$key', json.encode(cacheItem));
  }

  Future<dynamic> getCache(String key) async {
    final cacheJson = getString('cache_$key');
    if (cacheJson != null) {
      try {
        final cacheItem = json.decode(cacheJson);
        final timestamp = cacheItem['timestamp'];
        final expiry = cacheItem['expiry'];

        // Check if cache is expired
        if (expiry != null) {
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - timestamp > expiry) {
            await deleteCache(key);
            return null;
          }
        }

        return cacheItem['data'];
      } catch (e) {
        print('Error parsing cache: $e');
        return null;
      }
    }
    return null;
  }

  Future<void> deleteCache(String key) async {
    await _prefs?.remove('cache_$key');
  }

  Future<void> clearCache() async {
    final keys = _prefs?.getKeys() ?? {};
    for (final key in keys) {
      if (key.startsWith('cache_')) {
        await _prefs?.remove(key);
      }
    }
  }

  // Recent searches
  Future<void> addRecentSearch(String query) async {
    final searches = getRecentSearches();
    searches.remove(query); // Remove if already exists
    searches.insert(0, query); // Add to beginning

    // Keep only last 10 searches
    if (searches.length > 10) {
      searches.removeLast();
    }

    await setStringList('recent_searches', searches);
  }

  List<String> getRecentSearches() {
    return getStringList('recent_searches') ?? [];
  }

  Future<void> clearRecentSearches() async {
    await setStringList('recent_searches', []);
  }

  // Favorites
  Future<void> addFavorite(String itemId) async {
    final favorites = getFavorites();
    if (!favorites.contains(itemId)) {
      favorites.add(itemId);
      await setStringList('favorites', favorites);
    }
  }

  Future<void> removeFavorite(String itemId) async {
    final favorites = getFavorites();
    favorites.remove(itemId);
    await setStringList('favorites', favorites);
  }

  List<String> getFavorites() {
    return getStringList('favorites') ?? [];
  }

  bool isFavorite(String itemId) {
    return getFavorites().contains(itemId);
  }

  // Session data
  Future<void> setLastActiveTime() async {
    await setString('last_active', DateTime.now().toIso8601String());
  }

  DateTime? getLastActiveTime() {
    final lastActive = getString('last_active');
    if (lastActive != null) {
      try {
        return DateTime.parse(lastActive);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // App statistics
  Future<void> incrementAppOpens() async {
    final current = getInt('app_opens') ?? 0;
    await setInt('app_opens', current + 1);
  }

  int getAppOpens() {
    return getInt('app_opens') ?? 0;
  }

  Future<void> setFirstLaunchDate() async {
    if (getString('first_launch_date') == null) {
      await setString('first_launch_date', DateTime.now().toIso8601String());
    }
  }

  DateTime? getFirstLaunchDate() {
    final date = getString('first_launch_date');
    if (date != null) {
      try {
        return DateTime.parse(date);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Clear all storage
  Future<void> clearAll() async {
    // Clear secure storage
    await _secureStorage.deleteAll();

    // Clear preferences
    if (_prefs != null) {
      await _prefs!.clear();
    }

    // Reinitialize
    await init();
  }

  // Backup and restore (simple implementation)
  Future<Map<String, dynamic>> createBackup() async {
    final backup = <String, dynamic>{};

    // Backup preferences
    if (_prefs != null) {
      final keys = _prefs!.getKeys();
      for (final key in keys) {
        backup[key] = _prefs!.get(key);
      }
    }

    // Note: Secure storage cannot be backed up for security reasons

    return backup;
  }

  Future<void> restoreBackup(Map<String, dynamic> backup) async {
    for (final entry in backup.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is String) {
        await setString(key, value);
      } else if (value is int) {
        await setInt(key, value);
      } else if (value is bool) {
        await setBool(key, value);
      } else if (value is double) {
        await setDouble(key, value);
      } else if (value is List<String>) {
        await setStringList(key, value);
      }
    }
  }

  // Utility methods
  bool get isFirstLaunch {
    return getString('first_launch_date') == null;
  }

  Duration? get timeSinceLastActive {
    final lastActive = getLastActiveTime();
    if (lastActive != null) {
      return DateTime.now().difference(lastActive);
    }
    return null;
  }

  bool get shouldShowWelcome {
    return isFirstLaunch || (timeSinceLastActive?.inDays ?? 0) > 30;
  }
}