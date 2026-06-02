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

  // La API devuelve: client {..}, details: [{ product {..}, quantity }], total, created_at
  // Mostramos el nombre del cliente y el del primer producto.
  factory Sale.fromJson(Map<String, dynamic> json) {
    final details = json['details'] as List<dynamic>;
    final productName = details.isNotEmpty
        ? details[0]['product']['name'].toString()
        : '-';

    return Sale(
      json['id'],
      json['client']['name'].toString(),
      productName,
      double.parse(json['total'].toString()),
      json['created_at'].toString(),
    );
  }
}
