class LastPrice {
  final int id;
  final int companyId;
  final int productId;
  final double price;

  LastPrice({
    required this.id,
    required this.companyId,
    required this.productId,
    required this.price,
  });

  factory LastPrice.fromJson(Map<String, dynamic> json) {
    return LastPrice(
      id: int.tryParse(json['id'].toString()) ?? 0, // Safe parsing
      companyId: int.tryParse(json['company_id'].toString()) ?? 0,
      productId: int.tryParse(json['product_id'].toString()) ?? 0,
      price: double.tryParse(json['price'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'product_id': productId,
      'price': price,
    };
  }
}
