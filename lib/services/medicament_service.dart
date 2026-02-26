import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/medicament.dart';

class MedicamentService {
  static const String baseUrl =
      "http://localhost:8082/api/medicaments"; // Chrome

  static Future<List<Medicament>> getAll() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Medicament.fromJson(e)).toList();
    } else {
      throw "Erreur chargement médicaments";
    }
  }

  static Future<Medicament> create(Medicament med) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(med.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Medicament.fromJson(jsonDecode(response.body));
    } else {
      throw "Erreur création médicament";
    }
  }

  static Future<Medicament> update(int id, Medicament med) async {
    final response = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(med.toJson()),
    );

    if (response.statusCode == 200) {
      return Medicament.fromJson(jsonDecode(response.body));
    } else {
      throw "Erreur modification médicament";
    }
  }

  static Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/$id"));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw "Erreur suppression médicament";
    }
  }
}
