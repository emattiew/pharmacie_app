import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/vente.dart';

class VenteService {
  static const String baseUrl =
      "http://localhost:8082/api/ventes";

  static Future<void> create(Vente vente) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(vente.toJson()),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw "Erreur création vente";
    }
  }

  static Future<List<Vente>> getAll() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Vente.fromJson(e)).toList();
    } else {
      throw "Erreur chargement ventes";
    }
  }

  static Future<void> delete(int id) async {
    await http.delete(Uri.parse("$baseUrl/$id"));
  }
}