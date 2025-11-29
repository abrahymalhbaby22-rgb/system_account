class Receipt {
  final String? id;
  final String receiptNumber;
  final String type; // receipt (قبض) or payment (صرف)
  final String? customerId;
  final String? supplierId;
  final String? customerName;
  final String? supplierName;
  final double amount;
  final String paymentMethod;
  final String? invoiceId;
  final String? invoiceNumber;
  final String? description;
  final DateTime receiptDate;
  final String? referenceNumber; // رقم الشيك أو رقم التحويل
  final DateTime createdAt;
  final DateTime? updatedAt;

  Receipt({
    this.id,
    required this.receiptNumber,
    required this.type,
    this.customerId,
    this.supplierId,
    this.customerName,
    this.supplierName,
    required this.amount,
    this.paymentMethod = 'cash',
    this.invoiceId,
    this.invoiceNumber,
    this.description,
    required this.receiptDate,
    this.referenceNumber,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isReceipt => type == 'receipt';
  bool get isPayment => type == 'payment';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'receiptNumber': receiptNumber,
      'type': type,
      'customerId': customerId,
      'supplierId': supplierId,
      'customerName': customerName,
      'supplierName': supplierName,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'invoiceId': invoiceId,
      'invoiceNumber': invoiceNumber,
      'description': description,
      'receiptDate': receiptDate.toIso8601String(),
      'referenceNumber': referenceNumber,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'],
      receiptNumber: json['receiptNumber'],
      type: json['type'],
      customerId: json['customerId'],
      supplierId: json['supplierId'],
      customerName: json['customerName'],
      supplierName: json['supplierName'],
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'],
      invoiceId: json['invoiceId'],
      invoiceNumber: json['invoiceNumber'],
      description: json['description'],
      receiptDate: DateTime.parse(json['receiptDate']),
      referenceNumber: json['referenceNumber'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }
}
