import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? get baseUrl => dotenv.env['API_BASE_URL'];
  String? _authToken;

  // Set authentication token
  void setAuthToken(String? token) {
    _authToken = token;
  }

  // Get headers with authentication
  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  // Handle API errors
  void _handleError(http.Response response) {
    if (response.statusCode >= 400) {
      try {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'An error occurred');
      } catch (e) {
        throw Exception('Server error: ${response.statusCode}');
      }
    }
  }

  // Authentication endpoints
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final response = await http.post(
      Uri.parse('$baseUrl/auth/signup'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'password': password,
        'fullName': fullName,
      }),
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final response = await http.post(
      Uri.parse('$baseUrl/auth/signin'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    _handleError(response);
    final data = jsonDecode(response.body);
    if (data['token'] != null) {
      setAuthToken(data['token']);
    }
    return data;
  }

  // User profile endpoints
  Future<Map<String, dynamic>> getUserProfile() async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final response = await http.get(
      Uri.parse('$baseUrl/user/profile'),
      headers: _headers,
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> updateUserProfile(Map<String, dynamic> profile) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final response = await http.put(
      Uri.parse('$baseUrl/user/profile'),
      headers: _headers,
      body: jsonEncode(profile),
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  // Nutrition endpoints
  Future<Map<String, dynamic>> syncNutritionData(Map<String, dynamic> nutritionData) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final response = await http.post(
      Uri.parse('$baseUrl/nutrition/sync'),
      headers: _headers,
      body: jsonEncode(nutritionData),
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getNutritionHistory({DateTime? startDate, DateTime? endDate}) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final queryParams = <String, String>{};
    if (startDate != null) {
      queryParams['startDate'] = startDate.toIso8601String();
    }
    if (endDate != null) {
      queryParams['endDate'] = endDate.toIso8601String();
    }

    final response = await http.get(
      Uri.parse('$baseUrl/nutrition/history').replace(queryParameters: queryParams),
      headers: _headers,
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  // Fitness endpoints
  Future<Map<String, dynamic>> syncFitnessData(Map<String, dynamic> fitnessData) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final response = await http.post(
      Uri.parse('$baseUrl/fitness/sync'),
      headers: _headers,
      body: jsonEncode(fitnessData),
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getFitnessHistory({DateTime? startDate, DateTime? endDate}) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final queryParams = <String, String>{};
    if (startDate != null) {
      queryParams['startDate'] = startDate.toIso8601String();
    }
    if (endDate != null) {
      queryParams['endDate'] = endDate.toIso8601String();
    }

    final response = await http.get(
      Uri.parse('$baseUrl/fitness/history').replace(queryParameters: queryParams),
      headers: _headers,
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  // Sleep endpoints
  Future<Map<String, dynamic>> syncSleepData(Map<String, dynamic> sleepData) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final response = await http.post(
      Uri.parse('$baseUrl/sleep/sync'),
      headers: _headers,
      body: jsonEncode(sleepData),
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getSleepHistory({DateTime? startDate, DateTime? endDate}) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final queryParams = <String, String>{};
    if (startDate != null) {
      queryParams['startDate'] = startDate.toIso8601String();
    }
    if (endDate != null) {
      queryParams['endDate'] = endDate.toIso8601String();
    }

    final response = await http.get(
      Uri.parse('$baseUrl/sleep/history').replace(queryParameters: queryParams),
      headers: _headers,
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  // Sync all data
  Future<Map<String, dynamic>> syncAllData(Map<String, dynamic> allData) async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final response = await http.post(
      Uri.parse('$baseUrl/sync/all'),
      headers: _headers,
      body: jsonEncode(allData),
    );

    _handleError(response);
    return jsonDecode(response.body);
  }

  // Get all data
  Future<Map<String, dynamic>> getAllData() async {
    if (baseUrl == null) throw Exception('API base URL not configured');

    final response = await http.get(
      Uri.parse('$baseUrl/sync/all'),
      headers: _headers,
    );

    _handleError(response);
    return jsonDecode(response.body);
  }
}

