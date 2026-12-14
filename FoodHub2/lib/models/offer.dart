class Offer {
  final int? id;
  final String title;
  final String description;
  final double price;

  const Offer({
    this.id,
    required this.title,
    required this.description,
    required this.price,
  });

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'price': price,
    };
  }

  factory Offer.fromMap(Map<String, Object?> map) {
    return Offer(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(),
    );
  }
}