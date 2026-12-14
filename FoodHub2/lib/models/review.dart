class Review {
  final int? id;
  final String customerName;
  final int rating;
  final String comment;
  final String createdAt;

  const Review({
    this.id,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'customerName': customerName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }

  factory Review.fromMap(Map<String, Object?> map) {
    return Review(
      id: map['id'] as int?,
      customerName: map['customerName'] as String,
      rating: map['rating'] as int,
      comment: map['comment'] as String,
      createdAt: map['createdAt'] as String,
    );
  }
}