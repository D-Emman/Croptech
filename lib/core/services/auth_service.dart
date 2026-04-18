import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../data/models/user.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get isFarmer => _user?.type == 'FARMER';
  bool get isBusiness => _user?.type == 'BUSINESS';
  bool get isAdmin => _user?.type == 'ADMIN';

  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();
  //trying fluttsecstorage
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');}

  AuthService() {


    getToken();
    _loadStoredUser();
  }

  Future<void> _loadStoredUser() async {
    try {
      _isLoading = true;
      notifyListeners();

      final storedUser = await _apiService.getStoredUser();
      if (storedUser != null) {
        _user = storedUser;
        _isAuthenticated = true;

        // Verify token by getting fresh user data
        try {
          final freshUser = await _apiService.getCurrentUser();
          _user = freshUser;
          _isAuthenticated = true;
        } catch (e) {
          // Token might be expired, clear storage
          await logout();
        }
      }
    } catch (e) {
      print('Error loading stored user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Get device info for security
      final deviceInfo = await _getDeviceInfo();

      final user = await _apiService.login(email, password);

      _user = user;
      _isAuthenticated = true;

      // Log login event
      await _logLoginEvent(deviceInfo);

      notifyListeners();
      return user;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<User> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String type,
    required String city,
    required String state,
    required String country,
    String? farmName,
    String? farmLocation,
    double? farmSize,
    String? businessName,
    String? businessType,
    String? businessAddress,
    String? address,
    String? postalCode, required String fullName, required bool isBusiness,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Get device info for security
      final deviceInfo = await _getDeviceInfo();

      final userData = {
        'email': email,
        'password': password,
        'name': name,
        'phone': phone,
        'type': type,
        'city': city,
        'state': state,
        'country': country,
        'address': address,
        'postalCode': postalCode,
        'ipAddress': deviceInfo['ipAddress'],
        'userAgent': deviceInfo['userAgent'],
      };

      // Add type-specific fields
      if (type == 'FARMER') {
        userData['farmName'] = farmName;
        userData['farmLocation'] = farmLocation;
        if (farmSize != null) userData['farmSize'] = farmSize;
      } else if (type == 'BUSINESS') {
        userData['businessName'] = businessName;
        userData['businessType'] = businessType;
        userData['businessAddress'] = businessAddress;
      }

      final user = await _apiService.register(userData);

      _user = user;
      _isAuthenticated = true;

      // Log registration event
      await _logRegistrationEvent(deviceInfo);

      notifyListeners();
      return user;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      // Try to call server logout
      await _apiService.logout();
    } catch (e) {
      // Ignore errors, still clear local storage
    } finally {
      // Clear all local storage
      await _apiService.clearStorage();
      await _storageService.clearAll();

      _user = null;
      _isAuthenticated = false;

      notifyListeners();
    }
  }

  Future<void> updateProfile(Map<String, dynamic> updates) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.updateProfile(updates);

      // Refresh user data
      _user = await _apiService.getCurrentUser();

      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.changePassword(currentPassword, newPassword);

      // Log password change event
      await _logSecurityEvent('PASSWORD_CHANGED');
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.forgotPassword(email);

      // Log forgot password event
      await _logSecurityEvent('PASSWORD_RESET_REQUESTED');
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword(String token, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.resetPassword(token, password);

      // Log password reset event
      await _logSecurityEvent('PASSWORD_RESET_COMPLETED');
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> _getDeviceInfo() async {
    final deviceInfoPlugin = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();

    Map<String, dynamic> deviceInfo = {
      'appVersion': packageInfo.version,
      'buildNumber': packageInfo.buildNumber,
      'packageName': packageInfo.packageName,
      'timestamp': DateTime.now().toIso8601String(),
    };

    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidInfo = await deviceInfoPlugin.androidInfo;
      deviceInfo.addAll({
        'platform': 'Android',
        'device': androidInfo.model,
        'osVersion': androidInfo.version.release,
        'brand': androidInfo.brand,
        'manufacturer': androidInfo.manufacturer,
        'isPhysicalDevice': androidInfo.isPhysicalDevice,
      });
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosInfo = await deviceInfoPlugin.iosInfo;
      deviceInfo.addAll({
        'platform': 'iOS',
        'device': iosInfo.model,
        'osVersion': iosInfo.systemVersion,
        'name': iosInfo.name,
        'isPhysicalDevice': iosInfo.isPhysicalDevice,
      });
    } else {
      deviceInfo['platform'] = 'Unknown';
    }

    // For web or when we can't get IP, use placeholder
    deviceInfo['ipAddress'] = 'unknown';
    deviceInfo['userAgent'] = 'Flutter-App';

    return deviceInfo;
  }

  Future<void> _logLoginEvent(Map<String, dynamic> deviceInfo) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginHistory = prefs.getStringList('login_history') ?? [];

      final loginEvent = {
        'timestamp': DateTime.now().toIso8601String(),
        'device': deviceInfo['device'],
        'platform': deviceInfo['platform'],
        'location': 'unknown', // Would be filled by location service
        'type': 'LOGIN',
      };

      loginHistory.add(json.encode(loginEvent));

      // Keep only last 10 login events
      if (loginHistory.length > 10) {
        loginHistory.removeAt(0);
      }

      await prefs.setStringList('login_history', loginHistory);
    } catch (e) {
      print('Error logging login event: $e');
    }
  }

  Future<void> _logRegistrationEvent(Map<String, dynamic> deviceInfo) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final registrationEvent = {
        'timestamp': DateTime.now().toIso8601String(),
        'device': deviceInfo['device'],
        'platform': deviceInfo['platform'],
        'type': 'REGISTRATION',
      };

      await prefs.setString('registration_info', json.encode(registrationEvent));
    } catch (e) {
      print('Error logging registration event: $e');
    }
  }

  Future<void> _logSecurityEvent(String eventType) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final securityEvents = prefs.getStringList('security_events') ?? [];

      final event = {
        'timestamp': DateTime.now().toIso8601String(),
        'type': eventType,
        'userId': _user?.id,
      };

      securityEvents.add(json.encode(event));

      // Keep only last 20 security events
      if (securityEvents.length > 20) {
        securityEvents.removeAt(0);
      }

      await prefs.setStringList('security_events', securityEvents);
    } catch (e) {
      print('Error logging security event: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getLoginHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loginHistory = prefs.getStringList('login_history') ?? [];

      return loginHistory.map((event) {
        return Map<String, dynamic>.from(json.decode(event));
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getRegistrationInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final registrationInfo = prefs.getString('registration_info');

      if (registrationInfo != null) {
        return Map<String, dynamic>.from(json.decode(registrationInfo));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getSecurityEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final securityEvents = prefs.getStringList('security_events') ?? [];

      return securityEvents.map((event) {
        return Map<String, dynamic>.from(json.decode(event));
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> clearSecurityData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('login_history');
      await prefs.remove('registration_info');
      await prefs.remove('security_events');
    } catch (e) {
      print('Error clearing security data: $e');
    }
  }

  // Check if user needs to verify email
  bool get needsEmailVerification {
    return _user != null && !_user!.emailVerified;
  }

  // Check if user account is suspended
  bool get isAccountSuspended {
    return _user?.status == 'SUSPENDED' || _user?.status == 'BLOCKED';
  }

  // Get user's trust score
  double get trustScore {
    return _user?.trustScore ?? 0.0;
  }

  // Check if user has high risk score
  bool get isHighRisk {
    return _user?.riskScore != null && _user!.riskScore! > 70;
  }

  // Refresh user data from server
  Future<void> refreshUserData() async {
    try {
      if (_isAuthenticated) {
        _user = await _apiService.getCurrentUser();
        notifyListeners();
      }
    } catch (e) {
      print('Error refreshing user data: $e');
    }
  }
}