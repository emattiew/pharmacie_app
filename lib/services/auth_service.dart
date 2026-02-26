import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class AuthService {
  static const String baseUrl = "http://localhost:8082/api/auth";


  static Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

if (response.statusCode == 200) {
  return User.fromJson(jsonDecode(response.body));
} else {
  final error = jsonDecode(response.body);
  throw error['message']; 
}

  }

  static Future<User> register(
      String email, String password, String name) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'name': name,
      }),
    );

   if (response.statusCode == 200) {
  return User.fromJson(jsonDecode(response.body));
} else {
try {
  final error = jsonDecode(response.body);
  throw error['message'] ?? "Erreur inconnue";
} catch (_) {
  throw "Email ou mot de passe incorrect";
} 
}

  }
}
