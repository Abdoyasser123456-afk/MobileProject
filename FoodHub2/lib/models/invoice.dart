class InvoiceItem {
  final String dishName;
  final int quantity;
  final double unitPrice;

  const InvoiceItem({
    required this.dishName,
    required this.quantity,
    required this.unitPrice,
  });

  double get lineTotal => quantity * unitPrice;

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      dishName: map['dishName'] as String,
      quantity: (map['quantity'] as num).toInt(),
      unitPrice: (map['price'] as num).toDouble(),
    );
  }
}

class Invoice {
  final String orderId;
  final String customerName;
  final String deliveryAddress;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final List<InvoiceItem> items;

  const Invoice({
    required this.orderId,
    required this.customerName,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.items,
  });


  factory Invoice.fromMap(
      Map<String, dynamic> map, {
        required String customerName,
      }) {
    final rawItems = map['items'] as List<dynamic>;

    return Invoice(
      orderId: map['orderId'].toString(),
      customerName: customerName,
      deliveryAddress: map['deliveryAddress'] as String,
      paymentMethod: map['paymentMethod'] as String,
      status: map['status'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['timestamp'] as num).toInt(),
      ),
      items: rawItems
          .map(
            (item) => InvoiceItem.fromMap(
          Map<String, dynamic>.from(item as Map),
        ),
      )
          .toList(),
    );
  }

  double get totalAmount => items.fold(0, (total, item) => total + item.lineTotal);
}