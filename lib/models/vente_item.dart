class VenteItem {
  final int medicamentId;
  final String medicamentName;
  final int quantite;
  final double prix;

  VenteItem({
    required this.medicamentId,
    required this.medicamentName,
    required this.quantite,
    required this.prix,
  });

  double get total => quantite * prix;

  Map<String, dynamic> toJson() {
    return {
      "medicamentId": medicamentId,
      "quantite": quantite,
      "prix": prix,
    };
  }

  factory VenteItem.fromJson(Map<String, dynamic> json) {
    return VenteItem(
      medicamentId: json['medicament']['id'],
      medicamentName: json['medicament']['name'],
      quantite: json['quantite'],
      prix: json['prix'].toDouble(),
    );
  }
}