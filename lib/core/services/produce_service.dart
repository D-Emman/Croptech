import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cropsec/data/models/produce.dart';
import 'package:cropsec/core/services/auth_service.dart';

class ProduceService {
  final AuthService _authService = AuthService();
  final String _baseUrl = 'https://your-api-url.com/api'; // Replace with your API URL

  Future<List<Produce>> getMyProduces() async {
    try {
      final token = await _authService.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/produces/my-produces'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Produce.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load produces: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting produces: $e');
      rethrow;
    }
  }

  Future<List<Produce>> getAllProduces({String? search, String? category}) async {
    try {
      final token = await _authService.getToken();
      final Map<String, String> queryParams = {};

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }

      final Uri uri = Uri.parse('$_baseUrl/produces').replace(
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Produce.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load produces: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting all produces: $e');
      rethrow;
    }
  }

  Future<Produce?> getProduceById(String produceId) async {
    try {
      final token = await _authService.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/produces/$produceId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Produce.fromJson(data);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load produce: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting produce by id: $e');
      rethrow;
    }
  }

  Future<Produce> createProduce(Map<String, dynamic> produceData) async {
    try {
      final token = await _authService.getToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/produces'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(produceData),
      );

      if (response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Produce.fromJson(data);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to create produce: ${response.statusCode}');
      }
    } catch (e) {
      print('Error creating produce: $e');
      rethrow;
    }
  }

  Future<Produce> updateProduce(String produceId, Map<String, dynamic> produceData) async {
    try {
      final token = await _authService.getToken();
      final response = await http.put(
        Uri.parse('$_baseUrl/produces/$produceId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(produceData),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return Produce.fromJson(data);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update produce: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updating produce: $e');
      rethrow;
    }
  }

  Future<void> deleteProduce(String produceId) async {
    try {
      final token = await _authService.getToken();
      final response = await http.delete(
        Uri.parse('$_baseUrl/produces/$produceId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to delete produce: ${response.statusCode}');
      }
    } catch (e) {
      print('Error deleting produce: $e');
      rethrow;
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final token = await _authService.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/produces/categories'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => item.toString()).toList();
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting categories: $e');
      rethrow;
    }
  }

  //String get currentUserId => _authService.currentUser?.id ?? '';
}