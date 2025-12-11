class CartItem {
  final int? id;
  final int productId; // Unique identifier for the product
  final int ponus1;
  final String name;
  final double price;
  int quantity;
  int quantityexists;

  CartItem(
      {this.id,
      required this.productId,
      required this.ponus1,
      required this.name,
      required this.price,
      required this.quantityexists,
      this.quantity = 1});

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'ponus1': ponus1,
      'quantityexists': quantityexists,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'],
      productId: json['productId'],
      name: json['name'],
      price: json['price'],
      quantity: json['quantity'],
      ponus1: json['ponus1'],
      quantityexists: json['quantityexists'],
    );
  }

  CartItem copyWith({
    int? id,
    int? productId,
    String? name,
    double? price,
    int? quantity,
    int? ponus1,
    int? quantityexists,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      ponus1: ponus1 ?? this.ponus1,
      quantityexists: quantityexists ?? this.quantityexists,
    );
  }
}
