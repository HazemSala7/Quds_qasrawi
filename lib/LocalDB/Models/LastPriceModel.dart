class LastPrice {
  int? id;
  int? companyId;
  int? productId;
  int? customerId;
  double? price;

  LastPrice(
      {this.id, this.companyId, this.productId, this.customerId, this.price});

  // Create LastPrice from JSON response (snake_case to camelCase)
  factory LastPrice.fromJson(Map<String, dynamic> json) {
    return LastPrice(
      id: json['id'],
      companyId: int.parse(json['company_id']), // Convert to int if necessary
      productId: int.parse(json['product_id']),
      customerId: int.parse(json['customer_id']),
      price: json['price'].toDouble(),
    );
  }

  // Convert LastPrice to a Map for saving to the database (snake_case)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId, // Use snake_case for database column names
      'product_id': productId,
      'customer_id': customerId,
      'price': price,
    };
  }
}
