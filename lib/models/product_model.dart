class Product {
  final String? id;
  final String name;
  final String? description;
  final String? barcode;
  final double costPrice;
  final double sellingPrice;
  final int quantity;
  final int minQuantity;
  final String unit;
  final String? category;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  Product({
    this.id,
    required this.name,
    this.description,
    this.barcode,
    required this.costPrice,
    required this.sellingPrice,
    this.quantity = 0,
    this.minQuantity = 0,
    this.unit = 'قطعة',
    this.category,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  // حساب الربح
  double get profit => sellingPrice - costPrice;
  
  // حساب نسبة الربح
  double get profitMargin => profit > 0 ? (profit / costPrice) * 100 : 0;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'barcode': barcode,
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'quantity': quantity,
      'minQuantity': minQuantity,
      'unit': unit,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      barcode: json['barcode'],
      costPrice: (json['costPrice'] as num).toDouble(),
      sellingPrice: (json['sellingPrice'] as num).toDouble(),
      quantity: json['quantity'] ?? 0,
      minQuantity: json['minQuantity'] ?? 0,
      unit: json['unit'] ?? 'قطعة',
      category: json['category'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      isActive: json['isActive'] == 1,
    );
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? barcode,
    double? costPrice,
    double? sellingPrice,
    int? quantity,
    int? minQuantity,
    String? unit,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      barcode: barcode ?? this.barcode,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantity: quantity ?? this.quantity,
      minQuantity: minQuantity ?? this.minQuantity,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
