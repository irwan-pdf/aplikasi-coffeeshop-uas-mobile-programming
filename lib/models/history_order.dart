class HistoryOrder {
  final int? id;
  final String coffeeName;
  final int price;
  final String imageUrl;
  final String date;
  final String status; // Contoh: "Menunggu" atau "Selesai"

  HistoryOrder({
    this.id,
    required this.coffeeName,
    required this.price,
    required this.imageUrl,
    required this.date,
    this.status = "Menunggu",
  });

  // Biar bisa disimpan ke Database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'coffeeName': coffeeName,
      'price': price,
      'imageUrl': imageUrl,
      'date': date,
      'status': status,
    };
  }

  // Biar bisa dibaca dari Database
  factory HistoryOrder.fromMap(Map<String, dynamic> map) {
    return HistoryOrder(
      id: map['id'],
      coffeeName: map['coffeeName'],
      price: map['price'],
      imageUrl: map['imageUrl'],
      date: map['date'],
      status: map['status'],
    );
  }
}
