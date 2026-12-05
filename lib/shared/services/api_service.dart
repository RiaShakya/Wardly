
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

class ApiService {
  // Android emulator accesses your computer through 10.0.2.2.
  static const String baseUrl = 'http://10.0.2.2:5000';

  // Get the currently logged-in user's Firebase ID token.
  static Future<String> _getToken() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw Exception('Unable to retrieve authentication token.');
    }

    return token;
  }

  // Test the backend authentication endpoint.
  static Future<Map<String, dynamic>> checkAuthentication() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse('$baseUrl/api/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data as Map<String, dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Backend authentication failed.',
    );
  }
}
