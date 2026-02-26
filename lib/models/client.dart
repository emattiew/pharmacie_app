import 'dart:typed_data';

class Client {
  final int id;
  final String nom;
  final String prenom;
  final String telephone;
  final String email;
  final String? imagePath;
  final Uint8List? imageBytes;

  Client({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
    required this.email,
    this.imagePath,
    this.imageBytes,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      nom: json['nom'],
      prenom: json['prenom'],
      telephone: json['telephone'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "nom": nom,
      "prenom": prenom,
      "telephone": telephone,
      "email": email,
    };
  }
}