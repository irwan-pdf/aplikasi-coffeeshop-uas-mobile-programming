class CoffeeMenu {
  final int? id;
  final String name;
  final String description;
  final int price;
  final String imageUrl;
  final int isFavorite; // <--- KOLOM BARU

  CoffeeMenu({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.isFavorite = 0, // Defaultnya 0 (Gak favorit)
  });

  // Konversi dari Map (Database) ke Object
  factory CoffeeMenu.fromMap(Map<String, dynamic> json) => CoffeeMenu(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        price: json['price'],
        imageUrl: json['imageUrl'],
        isFavorite: json['isFavorite'] ?? 0, // Baca status favorit
      );

  // Konversi dari Object ke Map (Database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite, // Simpan status
    };
  }
}
