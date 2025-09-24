import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';


class AuthService {


  Future<User> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson == null) {
      throw Exception('User not found');
    }
    final userData = json.decode(userJson);
    if (userData['email'] == email && userData['password'] == password) {
      final user = User(
        id: userData['id'],
        name: userData['name'],
        email: userData['email'],
        kelas: userData['kelas'] ?? '',
        token: userData['token'],
      );
      await prefs.setString('token', user.token);
      return user;
    } else {
      throw Exception('Email or password incorrect');
    }
  }

  Future<User> register(String name, String email, String password, String kelas) async {
    final prefs = await SharedPreferences.getInstance();
    // Simulasi id dan token
    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      kelas: kelas,
      token: 'dummy_token_${DateTime.now().millisecondsSinceEpoch}',
    );
    final userData = user.toJson();
    userData['password'] = password; // Simpan password untuk login lokal
    await prefs.setString('user', json.encode(userData));
    await prefs.setString('token', user.token);
    return user;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}
