class AppConstants {
  // أسماء الجداول في قاعدة البيانات
  static const String customersTable = 'customers';
  static const String suppliersTable = 'suppliers';
  static const String productsTable = 'products';
  static const String expensesTable = 'expenses';
  static const String invoicesTable = 'invoices';
  static const String invoiceItemsTable = 'invoice_items';
  static const String paymentsTable = 'payments';
  static const String receiptsTable = 'receipts';
  static const String inventoryTable = 'inventory';
  static const String cashBoxTable = 'cash_box';
  static const String reportsTable = 'reports';

  // أنواع الفواتير
  static const String invoiceTypePurchase = 'purchase';
  static const String invoiceTypeSales = 'sales';

  // حالات الفواتير (تم إزالة حالة الدفع، الفاتورة إما نقد أو آجل)
  static const String invoiceStatusPending = 'pending'; // يمكن استخدامها كحالة أولية أو آجل
  static const String invoiceStatusPaid = 'paid'; // يمكن استخدامها للدفع النقدي
  static const String invoiceStatusCancelled = 'cancelled';

  // طرق الدفع
  static const String paymentMethodCash = 'cash'; // نقد
  static const String paymentMethodCredit = 'credit'; // آجل (على الحساب)

  // أنواع المعاملات
  static const String transactionTypeIncome = 'income';
  static const String transactionTypeExpense = 'expense';
  static const String transactionTypePurchase = 'purchase';
  static const String transactionTypeSales = 'sales';

  // الأرقام الثابتة
  static const double appPadding = 16.0;
  static const double appPaddingSmall = 8.0;
  static const double appPaddingLarge = 24.0;
  static const double appPaddingXL = 32.0;

  // الفترات الزمنية
  static const int debounceTime = 500; // ملي ثانية
  static const int animationDuration = 300; // ملي ثانية
}
