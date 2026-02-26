class Medicament {
  final int id;
  final String name;
  final String description;
  final double price;

  Medicament({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });

  factory Medicament.fromJson(Map<String, dynamic> json) {
    return Medicament(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
    );
  }

Map<String, dynamic> toJson() {
  return {
    if (id != 0) "id": id, 
    "name": name,
    "description": description,
    "price": price,
  };
}
}
