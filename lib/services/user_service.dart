import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../models/user.dart';

class UserService {
  static const String _userKey = 'user_data';

  // Authenticate user via DummyJSON API and persist to SharedPreferences
  Future<User?> login(String username, String password) async {
    final uri = Uri.parse('$host/user/login');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'expiresInMins': 60,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final user = User.fromJson(data);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user.toJson()));

      return user;
    }
    return null;
  }

  // Retrieve saved user or fall back to default user details
  Future<User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJsonStr = prefs.getString(_userKey);

    if (userJsonStr != null && userJsonStr.isNotEmpty) {
      return User.fromJson(jsonDecode(userJsonStr));
    }

    // Default fallback so Profile screen never stays empty
    return User(
      id: 1,
      username: 'annemariel',
      email: 'anne.naval@x.dummyjson.com',
      firstName: 'Anne Mariel',
      lastName: 'Naval',
      gender: 'female',
      image: '',
      accessToken: null,
      refreshToken: null,
    );
  }

  // Fetch author details by userId from DummyJSON
  Future<User?> getUserById(int userId) async {
    try {
      final uri = Uri.parse('$host/users/$userId');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return User.fromJson(jsonDecode(response.body));
      }
    } catch (_) {}
    return null;
  }

  Future<bool> hasSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_userKey) && (prefs.getString(_userKey)?.isNotEmpty ?? false);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }
}