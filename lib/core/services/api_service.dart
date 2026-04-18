import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:path/path.dart' as path;

// Import your models
import '../../data/models/user.dart';
import '../../data/models/produce.dart';
import '../../data/models/order.dart';
import '../../data/models/chat.dart';
import '../../data/models/analysis.dart';
import '../../data/models/notification.dart';

class ApiService {
  // Singleton instance
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Base URL from environment variables
  static String get baseUrl {
    final url = dotenv.get('API_BASE_URL', fallback: 'http://localhost:5000');

    // For different platforms
    if (Platform.isAndroid) {
      // Android emulator uses 10.0.2.2 to connect to localhost
      url.replaceAll('localhost', '10.0.2.2');
    } else if (Platform.isIOS) {
      // iOS simulator uses localhost
      // For real device, use your computer's IP address
    }

    return '$url/api/v1';
  }

  // Headers with authentication
  Future<Map<String, String>> get _headers async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // Check internet connection
  Future<bool> get isConnected async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Generic HTTP methods with error handling
  Future<dynamic> _request(
      String method,
      String endpoint, {
        dynamic data,
        Map<String, String>? queryParams,
        bool requiresAuth = true,
      }) async {
    try {
      // Check internet connection
      if (!await isConnected) {
        throw ApiException(
          'No internet connection',
          'Please check your internet connection and try again.',
          0,
        );
      }

      // Prepare URI
      final uri = Uri.parse('$baseUrl$endpoint').replace(
        queryParameters: queryParams,
      );

      // Prepare headers
      final headers = requiresAuth ? await _headers : {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      // Make request
      http.Response response;
      switch (method.toLowerCase()) {
        case 'get':
          response = await http.get(uri, headers: headers);
          break;
        case 'post':
          response = await http.post(
            uri,
            headers: headers,
            body: json.encode(data),
          );
          break;
        case 'put':
          response = await http.put(
            uri,
            headers: headers,
            body: json.encode(data),
          );
          break;
        case 'delete':
          response = await http.delete(uri, headers: headers);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      // Handle response
      return _handleResponse(response);
    } on SocketException catch (e) {
      throw ApiException(
        'Network error',
        'Cannot connect to server. Please check your connection.',
        0,
        originalError: e,
      );
    } on FormatException catch (e) {
      throw ApiException(
        'Data format error',
        'Invalid response from server. Please try again.',
        0,
        originalError: e,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        'Client error',
        'Network request failed. Please try again.',
        0,
        originalError: e,
      );
    } catch (e) {
      throw ApiException(
        'Unknown error',
        'An unexpected error occurred. Please try again.',
        0,
        originalError: e,
      );
    }
  }

  // Handle API response
  dynamic _handleResponse(http.Response response) {
    final responseBody = json.decode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseBody;
    } else if (response.statusCode == 401) {
      // Unauthorized - token expired or invalid
      throw UnauthorizedException(
        'Session expired',
        'Please login again.',
        responseBody['message'] ?? 'Authentication failed',
      );
    } else if (response.statusCode == 403) {
      // Forbidden
      throw ApiException(
        'Access denied',
        'You do not have permission to perform this action.',
        response.statusCode,
        data: responseBody,
      );
    } else if (response.statusCode == 404) {
      // Not found
      throw ApiException(
        'Resource not found',
        responseBody['message'] ?? 'The requested resource was not found.',
        response.statusCode,
        data: responseBody,
      );
    } else if (response.statusCode == 422) {
      // Validation error
      throw ValidationException(
        'Validation failed',
        'Please check your input.',
        responseBody['errors'] ?? {},
        responseBody['message'] ?? 'Validation failed',
      );
    } else if (response.statusCode >= 500) {
      // Server error
      throw ApiException(
        'Server error',
        'Something went wrong on our end. Please try again later.',
        response.statusCode,
        data: responseBody,
      );
    } else {
      // Other errors
      throw ApiException(
        responseBody['status'] ?? 'Error',
        responseBody['message'] ?? 'An error occurred',
        response.statusCode,
        data: responseBody,
      );
    }
  }

  // Upload file method
  Future<dynamic> uploadFile(
      String endpoint,
      String filePath, {
        Map<String, String>? formData,
      }) async {
    try {
      if (!await isConnected) {
        throw ApiException(
          'No internet connection',
          'Please check your internet connection.',
          0,
        );
      }

      final uri = Uri.parse('$baseUrl$endpoint');
      final request = http.MultipartRequest('POST', uri);

      // Add headers
      final headers = await _headers;
      request.headers.addAll(headers);

      // Add file
      final file = await http.MultipartFile.fromPath(
        'file',
        filePath,
        filename: path.basename(filePath),
      );
      request.files.add(file);

      // Add form data
      if (formData != null) {
        formData.forEach((key, value) {
          request.fields[key] = value;
        });
      }

      // Send request
      final response = await request.send();
      final responseStr = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(responseStr);
      } else {
        final errorData = json.decode(responseStr);
        throw ApiException(
          'Upload failed',
          errorData['message'] ?? 'File upload failed',
          response.statusCode,
          data: errorData,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        'Upload error',
        'Failed to upload file. Please try again.',
        0,
        originalError: e,
      );
    }
  }

  // ============ AUTHENTICATION ENDPOINTS ============

  Future<User> login(String email, String password) async {
    final response = await _request(
      'post',
      '/auth/login',
      data: {'email': email, 'password': password},
      requiresAuth: false,
    );

    // Save token
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', response['data']['token']);
    await prefs.setString('user', json.encode(response['data']['user']));

    return User.fromJson(response['data']['user']);
  }

  Future<User> register(Map<String, dynamic> userData) async {
    final response = await _request(
      'post',
      '/auth/register',
      data: userData,
      requiresAuth: false,
    );

    // Save token
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', response['data']['token']);
    await prefs.setString('user', json.encode(response['data']['user']));

    return User.fromJson(response['data']['user']);
  }

  Future<void> logout() async {
    try {
      await _request('post', '/auth/logout');
    } finally {
      // Clear local storage regardless of server response
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await prefs.remove('user');
    }
  }

  Future<User> getCurrentUser() async {
    final response = await _request('get', '/auth/me');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', json.encode(response['data']['user']));
    return User.fromJson(response['data']['user']);
  }

  Future<void> updateProfile(Map<String, dynamic> profileData) async {
    final response = await _request('put', '/auth/profile', data: profileData);

    // Update stored user data
    final prefs = await SharedPreferences.getInstance();
    final currentUser = await getCurrentUser();
    await prefs.setString('user', json.encode(currentUser.toJson()));
  }

  Future<void> changePassword(
      String currentPassword,
      String newPassword,
      ) async {
    await _request('put', '/auth/change-password', data: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }

  Future<void> forgotPassword(String email) async {
    await _request(
      'post',
      '/auth/forgot-password',
      data: {'email': email},
      requiresAuth: false,
    );
  }

  Future<void> resetPassword(String token, String password) async {
    await _request(
      'post',
      '/auth/reset-password',
      data: {'token': token, 'password': password},
      requiresAuth: false,
    );
  }

  // ============ PRODUCE ENDPOINTS ============

  Future<ProduceListResponse> getProduce({
    String? category,
    String? city,
    String? state,
    String? country,
    double? minPrice,
    double? maxPrice,
    bool? isOrganic,
    bool? isAvailable,
    String? farmerId,
    String? search,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{};

    if (category != null) queryParams['category'] = category;
    if (city != null) queryParams['city'] = city;
    if (state != null) queryParams['state'] = state;
    if (country != null) queryParams['country'] = country;
    if (minPrice != null) queryParams['minPrice'] = minPrice.toString();
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice.toString();
    if (isOrganic != null) queryParams['isOrganic'] = isOrganic.toString();
    if (isAvailable != null) queryParams['isAvailable'] = isAvailable.toString();
    if (farmerId != null) queryParams['farmerId'] = farmerId;
    if (search != null) queryParams['search'] = search;

    queryParams['sortBy'] = sortBy;
    queryParams['sortOrder'] = sortOrder;
    queryParams['page'] = page.toString();
    queryParams['limit'] = limit.toString();

    final response = await _request(
      'get',
      '/produce',
      queryParams: queryParams,
    );

    return ProduceListResponse.fromJson(response['data']);
  }

  Future<Produce> getProduceDetail(String id) async {
    final response = await _request('get', '/produce/$id');
    return Produce.fromJson(response['data']['produce']);
  }

  Future<Produce> createProduce(Map<String, dynamic> produceData) async {
    final response = await _request('post', '/produce', data: produceData);
    return Produce.fromJson(response['data']['produce']);
  }

  Future<Produce> updateProduce(String id, Map<String, dynamic> updates) async {
    final response = await _request('put', '/produce/$id', data: updates);
    return Produce.fromJson(response['data']['produce']);
  }

  Future<void> deleteProduce(String id) async {
    await _request('delete', '/produce/$id');
  }

  Future<List<PricePrediction>> getPricePredictions({
    String? produceName,
    String? category,
    String? city,
    String? state,
    int days = 30,
  }) async {
    final queryParams = <String, String>{'days': days.toString()};

    if (produceName != null) queryParams['produceName'] = produceName;
    if (category != null) queryParams['category'] = category;
    if (city != null) queryParams['city'] = city;
    if (state != null) queryParams['state'] = state;

    final response = await _request(
      'get',
      '/produce/market/predictions',
      queryParams: queryParams,
    );

    return (response['data']['predictions'] as List)
        .map((item) => PricePrediction.fromJson(item))
        .toList();
  }

  Future<List<MarketTrend>> getMarketTrends({
    String? category,
    String? region,
    int days = 30,
  }) async {
    final queryParams = <String, String>{'days': days.toString()};

    if (category != null) queryParams['category'] = category;
    if (region != null) queryParams['region'] = region;

    final response = await _request(
      'get',
      '/produce/market/trends',
      queryParams: queryParams,
    );

    return (response['data']['trends'] as List)
        .map((item) => MarketTrend.fromJson(item))
        .toList();
  }

  // ============ ORDER ENDPOINTS ============

  Future<OrderListResponse> getOrders({
    String? status,
    String? paymentStatus,
    String? farmerId,
    String? businessId,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{};

    if (status != null) queryParams['status'] = status;
    if (paymentStatus != null) queryParams['paymentStatus'] = paymentStatus;
    if (farmerId != null) queryParams['farmerId'] = farmerId;
    if (businessId != null) queryParams['businessId'] = businessId;

    queryParams['sortBy'] = sortBy;
    queryParams['sortOrder'] = sortOrder;
    queryParams['page'] = page.toString();
    queryParams['limit'] = limit.toString();

    final response = await _request('get', '/orders', queryParams: queryParams);
    return OrderListResponse.fromJson(response['data']);
  }

  Future<Order> getOrderDetail(String id) async {
    final response = await _request('get', '/orders/$id');
    return Order.fromJson(response['data']['order']);
  }

  Future<Order> createOrder(Map<String, dynamic> orderData) async {
    final response = await _request('post', '/orders', data: orderData);
    return Order.fromJson(response['data']['order']);
  }

  Future<Order> updateOrderStatus(String id, String status) async {
    final response = await _request(
      'put',
      '/orders/$id/status',
      data: {'status': status},
    );
    return Order.fromJson(response['data']['order']);
  }

  Future<Order> updatePaymentStatus(String id, String paymentStatus) async {
    final response = await _request(
      'put',
      '/orders/$id/payment',
      data: {'paymentStatus': paymentStatus},
    );
    return Order.fromJson(response['data']['order']);
  }

  Future<Review> createReview(Map<String, dynamic> reviewData) async {
    final response = await _request(
      'post',
      '/orders/${reviewData['orderId']}/review',
      data: reviewData,
    );
    return Review.fromJson(response['data']['review']);
  }

  // ============ ANALYSIS ENDPOINTS ============

  Future<ScamAnalysis> analyzeScam(String content, {String? contextType}) async {
    final response = await _request(
      'post',
      '/analysis/analyze-content',
      data: {
        'content': content,
        'contextType': contextType ?? 'TEXT',
      },
    );
    return ScamAnalysis.fromJson(response['data']['scamAnalysis']);
  }

  Future<SentimentAnalysis> analyzeSentiment(String content) async {
    final response = await _request(
      'post',
      '/analysis/analyze-sentiment',
      data: {'content': content},
    );
    return SentimentAnalysis.fromJson(response['data']['sentimentAnalysis']);
  }

  Future<ChatAnalysis> analyzeChatMessage({
    required String chatId,
    required String message,
    required String senderId,
    required String receiverId,
  }) async {
    final response = await _request(
      'post',
      '/analysis/analyze-chat',
      data: {
        'chatId': chatId,
        'message': message,
        'senderId': senderId,
        'receiverId': receiverId,
      },
    );
    return ChatAnalysis.fromJson(response['data']['analysis']);
  }

  Future<PredictiveAnalysis> getPredictiveAnalysis({
    Map<String, dynamic>? userData,
    List<dynamic>? transactions,
    Map<String, dynamic>? behaviorPatterns,
  }) async {
    final response = await _request(
      'post',
      '/analysis/predictive',
      data: {
        'userData': userData,
        'transactions': transactions,
        'behaviorPatterns': behaviorPatterns,
      },
    );
    return PredictiveAnalysis.fromJson(response['data']['predictiveAnalysis']);
  }

  Future<MarketInsights> getMarketInsights({
    String? produceName,
    String? region,
    String? season,
  }) async {
    final queryParams = <String, String>{};

    if (produceName != null) queryParams['produceName'] = produceName;
    if (region != null) queryParams['region'] = region;
    if (season != null) queryParams['season'] = season;

    final response = await _request(
      'get',
      '/analysis/market-insights',
      queryParams: queryParams,
    );
    return MarketInsights.fromJson(response['data']['insights']);
  }

  Future<PriceReport> generatePriceReport(String produceId) async {
    final response = await _request(
      'get',
      '/analysis/price-report/$produceId',
    );
    return PriceReport.fromJson(response['data']);
  }

  Future<ScamStatistics> getScamStatistics({int days = 30}) async {
    final response = await _request(
      'get',
      '/analysis/scam-statistics',
      queryParams: {'days': days.toString()},
    );
    return ScamStatistics.fromJson(response['data']['statistics']);
  }

  Future<UserRiskAnalysis> getUserRiskAnalysis(String userId) async {
    final response = await _request(
      'get',
      '/analysis/user-risk/$userId',
    );
    return UserRiskAnalysis.fromJson(response['data']);
  }

  // ============ CHAT ENDPOINTS ============

  Future<List<Chat>> getChats({
    String? farmerId,
    String? businessId,
    String? orderId,
  }) async {
    final queryParams = <String, String>{};

    if (farmerId != null) queryParams['farmerId'] = farmerId;
    if (businessId != null) queryParams['businessId'] = businessId;
    if (orderId != null) queryParams['orderId'] = orderId;

    final response = await _request('get', '/chat', queryParams: queryParams);
    return (response['data']['chats'] as List)
        .map((item) => Chat.fromJson(item))
        .toList();
  }

  Future<Chat> getChatDetail(String id) async {
    final response = await _request('get', '/chat/$id');
    return Chat.fromJson(response['data']['chat']);
  }

  Future<Chat> createChat(Map<String, dynamic> chatData) async {
    final response = await _request('post', '/chat', data: chatData);
    return Chat.fromJson(response['data']['chat']);
  }

  Future<List<Message>> getChatMessages(
      String chatId, {
        int limit = 50,
        String? before,
      }) async {
    final queryParams = <String, String>{'limit': limit.toString()};
    if (before != null) queryParams['before'] = before;

    final response = await _request(
      'get',
      '/chat/$chatId/messages',
      queryParams: queryParams,
    );
    return (response['data']['messages'] as List)
        .map((item) => Message.fromJson(item))
        .toList();
  }

  Future<Message> sendMessage(String chatId, String content) async {
    final response = await _request(
      'post',
      '/chat/$chatId/messages',
      data: {'content': content},
    );
    return Message.fromJson(response['data']['message']);
  }

  // ============ NOTIFICATION ENDPOINTS ============

  Future<List<AppNotification>> getNotifications({
    bool? unreadOnly,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{'limit': limit.toString()};
    if (unreadOnly != null) queryParams['unreadOnly'] = unreadOnly.toString();

    final response = await _request(
      'get',
      '/notifications',
      queryParams: queryParams,
    );
    return (response['data']['notifications'] as List)
        .map((item) => AppNotification.fromJson(item))
        .toList();
  }

  Future<void> markNotificationAsRead(String id) async {
    await _request('put', '/notifications/$id/read');
  }

  Future<void> markAllNotificationsAsRead() async {
    await _request('put', '/notifications/read-all');
  }

  // ============ USER ENDPOINTS ============

  Future<List<User>> getFarmers({
    String? city,
    String? state,
    String? country,
    double? minTrustScore,
    String? search,
  }) async {
    final queryParams = <String, String>{};

    if (city != null) queryParams['city'] = city;
    if (state != null) queryParams['state'] = state;
    if (country != null) queryParams['country'] = country;
    if (minTrustScore != null) queryParams['minTrustScore'] = minTrustScore.toString();
    if (search != null) queryParams['search'] = search;

    final response = await _request(
      'get',
      '/users/farmers',
      queryParams: queryParams,
    );
    return (response['data']['farmers'] as List)
        .map((item) => User.fromJson(item))
        .toList();
  }

  Future<List<User>> getBusinesses({
    String? city,
    String? state,
    String? businessType,
    String? search,
  }) async {
    final queryParams = <String, String>{};

    if (city != null) queryParams['city'] = city;
    if (state != null) queryParams['state'] = state;
    if (businessType != null) queryParams['businessType'] = businessType;
    if (search != null) queryParams['search'] = search;

    final response = await _request(
      'get',
      '/users/businesses',
      queryParams: queryParams,
    );
    return (response['data']['businesses'] as List)
        .map((item) => User.fromJson(item))
        .toList();
  }

  Future<User> getUserProfile(String id) async {
    final response = await _request('get', '/users/$id');
    return User.fromJson(response['data']['user']);
  }

  // ============ FILE UPLOAD ============

  Future<String> uploadProfileImage(String imagePath) async {
    final response = await uploadFile('/upload/profile', imagePath);
    return response['data']['url'];
  }

  Future<List<String>> uploadProduceImages(List<String> imagePaths) async {
    final urls = <String>[];

    for (final imagePath in imagePaths) {
      final response = await uploadFile('/upload/produce', imagePath);
      urls.add(response['data']['url']);
    }

    return urls;
  }

  Future<String> uploadEvidenceFile(String filePath) async {
    final response = await uploadFile('/upload/evidence', filePath);
    return response['data']['url'];
  }

  // ============ SCAM REPORT ENDPOINTS ============

  Future<void> reportScam(Map<String, dynamic> reportData) async {
    await _request('post', '/scam-reports', data: reportData);
  }

  Future<List<ScamReport>> getScamReports({
    String? status,
    String? severity,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (status != null) queryParams['status'] = status;
    if (severity != null) queryParams['severity'] = severity;

    final response = await _request(
      'get',
      '/scam-reports',
      queryParams: queryParams,
    );
    return (response['data']['reports'] as List)
        .map((item) => ScamReport.fromJson(item))
        .toList();
  }

  // ============ UTILITY METHODS ============

  Future<void> refreshToken() async {
    try {
      final response = await _request(
        'post',
        '/auth/refresh',
        requiresAuth: false,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', response['data']['token']);
    } catch (e) {
      // If refresh fails, logout
      await logout();
      throw UnauthorizedException(
        'Session expired',
        'Please login again.',
        'Token refresh failed',
      );
    }
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return token != null && token.isNotEmpty;
  }

  // Get stored user data
  Future<User?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');

    if (userJson != null) {
      try {
        return User.fromJson(json.decode(userJson));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Clear all stored data
  Future<void> clearStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

// ============ EXCEPTION CLASSES ============

class ApiException implements Exception {
  final String title;
  final String message;
  final int statusCode;
  final dynamic data;
  final dynamic originalError;

  ApiException(
      this.title,
      this.message,
      this.statusCode, {
        this.data,
        this.originalError,
      });

  @override
  String toString() => '$title: $message (Status: $statusCode)';
}

class UnauthorizedException extends ApiException {
  UnauthorizedException(String title, String message, String details)
      : super(title, message, 401, data: {'details': details});
}

class ValidationException extends ApiException {
  final Map<String, dynamic> errors;

  ValidationException(
      String title,
      String message,
      this.errors,
      String details,
      ) : super(title, message, 422, data: {'details': details, 'errors': errors});
}

// ============ RESPONSE MODELS ============

class ProduceListResponse {
  final List<Produce> produce;
  final int total;
  final int page;
  final int limit;
  final int pages;

  ProduceListResponse({
    required this.produce,
    required this.total,
    required this.page,
    required this.limit,
    required this.pages,
  });

  factory ProduceListResponse.fromJson(Map<String, dynamic> json) {
    return ProduceListResponse(
      produce: (json['produce'] as List)
          .map((item) => Produce.fromJson(item))
          .toList(),
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      pages: json['pages'],
    );
  }
}

class OrderListResponse {
  final List<Order> orders;
  final int total;
  final int page;
  final int limit;
  final int pages;

  OrderListResponse({
    required this.orders,
    required this.total,
    required this.page,
    required this.limit,
    required this.pages,
  });

  factory OrderListResponse.fromJson(Map<String, dynamic> json) {
    return OrderListResponse(
      orders: (json['orders'] as List)
          .map((item) => Order.fromJson(item))
          .toList(),
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      pages: json['pages'],
    );
  }
}