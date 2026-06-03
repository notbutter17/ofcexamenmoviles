class Sale {
  final int id;
  final String clientName;
  final String productName;
  final double total;
  final String createdAt;

  Sale(
      this.id,
      this.clientName,
      this.productName,
      this.total,
      this.createdAt,
      );

  factory Sale.fromJson(Map<String, dynamic> json) {
    final details = json['details'] as List<dynamic>;
    final count = details.length;
    final first =
    count > 0 ? details[0]['product']['name'].toString() : '-';
    // Si hay más de un producto, lo indico: "Laptop +2 más"
    final label = count > 1 ? '$first +${count - 1} más' : first;

    return Sale(
      json['id'],
      json['client']['name'].toString(),
      label,
      double.parse(json['total'].toString()),
      json['created_at'].toString(),
    );
  }
}