class InvoiceItem {
  final String? id;
  final String productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double discount;
  final double tax;

  InvoiceItem({
    this.id,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    this.discount = 0,
    this.tax = 0,
  });

  double get subtotal => (unitPrice * quantity) - discount;
  double get total => subtotal + tax;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'discount': discount,
      'tax': tax,
    };
  }

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      id: json['id'],
      productId: json['productId'],
      productName: json['productName'],
      unitPrice: (json['unitPrice'] as num).toDouble(),
      quantity: json['quantity'],
      discount: (json['discount'] as num).toDouble(),
      tax: (json['tax'] as num).toDouble(),
    );
  }

  InvoiceItem copyWith({
    String? id,
    String? productId,
    String? productName,
    double? unitPrice,
    int? quantity,
    double? discount,
    double? tax,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
    );
  }
}

class Invoice {
  final String? id;
  final String invoiceNumber;
  final String type;
  final String? customerId;
  final String? supplierId;
  final String? customerName;
  final String? supplierName;
  final List<InvoiceItem> items;
  final double subtotal;
  final double totalDiscount;
  final double totalTax;
  final double total;
  final String paymentMethod;
  final String status;
  final double paidAmount;
  final DateTime invoiceDate;
  final DateTime? dueDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Invoice({
    this.id,
    required this.invoiceNumber,
    required this.type,
    this.customerId,
    this.supplierId,
    this.customerName,
    this.supplierName,
    required this.items,
    this.subtotal = 0,
    this.totalDiscount = 0,
    this.totalTax = 0,
    this.total = 0,
    this.paymentMethod = 'cash',
    this.status = 'pending',
    this.paidAmount = 0,
    required this.invoiceDate,
    this.dueDate,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  double get remainingAmount => total - paidAmount;
  bool get isPaid => remainingAmount <= 0;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'type': type,
      'customerId': customerId,
      'supplierId': supplierId,
      'customerName': customerName,
      'supplierName': supplierName,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'totalDiscount': totalDiscount,
      'totalTax': totalTax,
      'total': total,
      'paymentMethod': paymentMethod,
      'status': status,
      'paidAmount': paidAmount,
      'invoiceDate': invoiceDate.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'],
      invoiceNumber: json['invoiceNumber'],
      type: json['type'],
      customerId: json['customerId'],
      supplierId: json['supplierId'],
      customerName: json['customerName'],
      supplierName: json['supplierName'],
      items: (json['items'] as List)
          .map((item) => InvoiceItem.fromJson(item))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      totalDiscount: (json['totalDiscount'] as num).toDouble(),
      totalTax: (json['totalTax'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      paymentMethod: json['paymentMethod'],
      status: json['status'],
      paidAmount: (json['paidAmount'] as num).toDouble(),
      invoiceDate: DateTime.parse(json['invoiceDate']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Invoice copyWith({
    String? id,
    String? invoiceNumber,
    String? type,
    String? customerId,
    String? supplierId,
    String? customerName,
    String? supplierName,
    List<InvoiceItem>? items,
    double? subtotal,
    double? totalDiscount,
    double? totalTax,
    double? total,
    String? paymentMethod,
    String? status,
    double? paidAmount,
    DateTime? invoiceDate,
    DateTime? dueDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      type: type ?? this.type,
      customerId: customerId ?? this.customerId,
      supplierId: supplierId ?? this.supplierId,
      customerName: customerName ?? this.customerName,
      supplierName: supplierName ?? this.supplierName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      totalTax: totalTax ?? this.totalTax,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      paidAmount: paidAmount ?? this.paidAmount,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      dueDate: dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
