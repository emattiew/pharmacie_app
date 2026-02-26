import 'vente_item.dart';

class Vente {
  final int id;
  final int clientId;
  final String clientName;
  final DateTime date;
  final List<VenteItem> items;

  Vente({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.date,
    required this.items,
  });

  double get total =>
      items.fold(0, (sum, item) => sum + item.total);

  Map<String, dynamic> toJson() {
    return {
      "clientId": clientId,
      "items": items.map((e) => e.toJson()).toList(),
    };
  }

  factory Vente.fromJson(Map<String, dynamic> json) {
    final client = json['client'];
    return Vente(
      id: json['id'],
      clientId: client['id'],
      clientName: "${client['nom']} ${client['prenom']}",
      date: DateTime.parse(json['date']),
      items: (json['items'] as List)
          .map((e) => VenteItem.fromJson(e))
          .toList(),
    );
  }
}