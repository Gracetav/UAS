import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';

class AuthService {
  final String baseUrl =
      'https://your-backend-url.com/api'; // Ganti dengan URL backend Anda
  final storage = const FlutterSecureStorage();

  Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final userData = json.decode(response.body);
      final user = User.fromJson(userData);
      await storage.write(key: 'token', value: user.token);
      return user;
    } else {
      throw Exception('Failed to login');
    }
  }

  Future<User> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name, 'email': email, 'password': password}),
    );

    if (response.statusCode == 201) {
      final userData = json.decode(response.body);
      final user = User.fromJson(userData);
      await storage.write(key: 'token', value: user.token);
      return user;
    } else {
      throw Exception('Failed to register');
    }
  }

  Future<void> logout() async {
    await storage.delete(key: 'token');
  }

  Future<String?> getToken() async {
    return await storage.read(key: 'token');
  }
}
