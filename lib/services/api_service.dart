import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Replace with your local Laravel development server IP
  // In Android Emulator, 10.0.2.2 points to host's localhost (127.0.0.1)
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static String? _authToken;

  /**
   * Set the stored authorization token.
   */
  static void setToken(String token) {
    _authToken = token;
  }

  /**
   * Remove the stored token (Logout).
   */
  static void clearToken() {
    _authToken = null;
  }

  /**
   * Generate common headers, including Bearer token if authenticated.
   */
  static Map<String, String> _getHeaders() {
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  /**
   * Register a new Captain, Agent, or Supplier.
   */
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
  }) async {
    final url = Uri.parse('$baseUrl/register');
    try {
      final response = await http.post(
        url,
        headers: _getHeaders(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'role': role,
        }),
      );

      final decodedResponse = jsonDecode(response.body);
      if (response.statusCode == 201 && decodedResponse['success'] == true) {
        _authToken = decodedResponse['access_token'];
      }
      return decodedResponse;
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error during registration: ${e.toString()}'
      };
    }
  }

  /**
   * Login user and save the authorization token.
   */
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login');
    try {
      final response = await http.post(
        url,
        headers: _getHeaders(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final decodedResponse = jsonDecode(response.body);
      if (response.statusCode == 200 && decodedResponse['success'] == true) {
        _authToken = decodedResponse['access_token'];
      }
      return decodedResponse;
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error during login: ${e.toString()}'
      };
    }
  }

  /**
   * Log out from the current Sanctum session.
   */
  static Future<Map<String, dynamic>> logout() async {
    final url = Uri.parse('$baseUrl/logout');
    try {
      final response = await http.post(
        url,
        headers: _getHeaders(),
      );

      clearToken();
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error during logout: ${e.toString()}'
      };
    }
  }

  /**
   * Create a multi-item service request (Captain action).
   */
  static Future<Map<String, dynamic>> createServiceRequest({
    required List<Map<String, dynamic>> items,
  }) async {
    final url = Uri.parse('$baseUrl/service-requests');
    try {
      final response = await http.post(
        url,
        headers: _getHeaders(),
        body: jsonEncode({
          'items': items,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error creating service request: ${e.toString()}'
      };
    }
  }

  /**
   * Fetch service requests based on user role.
   */
  static Future<Map<String, dynamic>> getServiceRequests() async {
    final url = Uri.parse('$baseUrl/service-requests');
    try {
      final response = await http.get(
        url,
        headers: _getHeaders(),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error fetching service requests: ${e.toString()}'
      };
    }
  }
}
