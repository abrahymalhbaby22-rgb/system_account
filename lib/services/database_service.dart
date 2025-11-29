import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';
import '../models/customer_model.dart';
import '../models/supplier_model.dart';
import '../models/product_model.dart';
import '../models/invoice_model.dart';
import '../models/receipt_model.dart';
import '../models/expense_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  late Box<Map> _customersBox;
  late Box<Map> _suppliersBox;
  late Box<Map> _productsBox;
  late Box<Map> _invoicesBox;
  late Box<Map> _receiptsBox;
  late Box<Map> _expensesBox;

  Future<void> initialize() async {
    await Hive.initFlutter();
    
    _customersBox = await Hive.openBox<Map>(AppConstants.customersTable);
    _suppliersBox = await Hive.openBox<Map>(AppConstants.suppliersTable);
    _productsBox = await Hive.openBox<Map>(AppConstants.productsTable);
    _invoicesBox = await Hive.openBox<Map>(AppConstants.invoicesTable);
    _receiptsBox = await Hive.openBox<Map>(AppConstants.receiptsTable);
    _expensesBox = await Hive.openBox<Map>(AppConstants.expensesTable);
  }

  // ==================== العملاء ====================
  Future<void> addCustomer(Customer customer) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final customerWithId = customer.copyWith(id: id);
    await _customersBox.put(id, customerWithId.toJson());
  }

  Future<void> updateCustomer(Customer customer) async {
    if (customer.id != null) {
      await _customersBox.put(customer.id!, customer.toJson());
    }
  }

  Future<void> deleteCustomer(String id) async {
    await _customersBox.delete(id);
  }

  List<Customer> getAllCustomers() {
    return _customersBox.values
        .map((json) => Customer.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Customer? getCustomer(String id) {
    final json = _customersBox.get(id);
    if (json != null) {
      return Customer.fromJson(Map<String, dynamic>.from(json));
    }
    return null;
  }

  // ==================== الموردين ====================
  Future<void> addSupplier(Supplier supplier) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final supplierWithId = supplier.copyWith(id: id);
    await _suppliersBox.put(id, supplierWithId.toJson());
  }

  Future<void> updateSupplier(Supplier supplier) async {
    if (supplier.id != null) {
      await _suppliersBox.put(supplier.id!, supplier.toJson());
    }
  }

  Future<void> deleteSupplier(String id) async {
    await _suppliersBox.delete(id);
  }

  List<Supplier> getAllSuppliers() {
    return _suppliersBox.values
        .map((json) => Supplier.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Supplier? getSupplier(String id) {
    final json = _suppliersBox.get(id);
    if (json != null) {
      return Supplier.fromJson(Map<String, dynamic>.from(json));
    }
    return null;
  }

  // ==================== المنتجات ====================
  Future<void> addProduct(Product product) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final productWithId = product.copyWith(id: id);
    await _productsBox.put(id, productWithId.toJson());
  }

	  Future<void> updateProduct(Product product) async {
	    if (product.id != null) {
	      await _productsBox.put(product.id!, product.toJson());
	    }
	  }
	
	  // دالة لتحديث كمية المنتج
	  Future<void> updateProductQuantity(String productId, int quantityChange) async {
	    final productJson = _productsBox.get(productId);
	    if (productJson != null) {
	      final product = Product.fromJson(Map<String, dynamic>.from(productJson));
	      final newQuantity = product.quantity + quantityChange;
	      final updatedProduct = product.copyWith(quantity: newQuantity);
	      await _productsBox.put(productId, updatedProduct.toJson());
	    }
	  }

  Future<void> deleteProduct(String id) async {
    await _productsBox.delete(id);
  }

  List<Product> getAllProducts() {
    return _productsBox.values
        .map((json) => Product.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Product? getProduct(String id) {
    final json = _productsBox.get(id);
    if (json != null) {
      return Product.fromJson(Map<String, dynamic>.from(json));
    }
    return null;
  }

	  // ==================== الفواتير ====================
  Future<String> addInvoice(Invoice invoice) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final invoiceWithId = invoice.copyWith(id: id);

    await _invoicesBox.put(id, invoiceWithId.toJson());

    // تطبيق القيود المحاسبية والمخزون
    await _applyAccountingAndInventory(invoiceWithId);

    return id; // نرجع الـ ID هنا
  }

	  Future<void> updateInvoice(Invoice invoice) async {
	    if (invoice.id != null) {
	      // ملاحظة: لتطبيق التعديلات المحاسبية والمخزونية بشكل صحيح عند التحديث،
	      // يجب أولاً عكس القيود القديمة ثم تطبيق القيود الجديدة.
	      // لتبسيط العملية، سنفترض أن التحديثات لا تغير نوع الفاتورة أو طريقة الدفع بشكل جذري
	      // أو أن التحديثات تتم قبل تطبيق القيود.
	      await _invoicesBox.put(invoice.id!, invoice.toJson());
	    }
	  }
	
	  // دالة لتطبيق القيود المحاسبية والمخزون
	  Future<void> _applyAccountingAndInventory(Invoice invoice) async {
	    // 1. تحديث المخزون
	    final isSales = invoice.type == AppConstants.invoiceTypeSales;
	    final inventoryChangeFactor = isSales ? -1 : 1; // -1 للمبيعات (نقص)، 1 للمشتريات (زيادة)
	
	    for (var item in invoice.items) {
	      await updateProductQuantity(item.productId, item.quantity * inventoryChangeFactor);
	    }
	
	    // 2. تحديث الحسابات (الصندوق أو العميل/المورد)
	    final isCash = invoice.paymentMethod == AppConstants.paymentMethodCash;
	    final totalAmount = invoice.total;
	
	    if (isCash) {
	      // نقد: تحديث الصندوق
	      // مبيعات نقدية: الصندوق يزيد (إيراد)
	      // مشتريات نقدية: الصندوق ينقص (مصروف)
	      final cashBoxChange = isSales ? totalAmount : -totalAmount;
	      await _updateCashBox(cashBoxChange, isSales ? 'إيراد من فاتورة مبيعات نقدية' : 'مصروف فاتورة مشتريات نقدية');
	    } else {
	      // آجل: تحديث حساب العميل أو المورد
	      if (isSales) {
	        // مبيعات آجلة: حساب العميل يزيد (مدين)
	        if (invoice.customerId != null) {
	          await _updateCustomerBalance(invoice.customerId!, totalAmount);
	        }
	      } else {
	        // مشتريات آجلة: حساب المورد يزيد (دائن)
	        if (invoice.supplierId != null) {
	          await _updateSupplierBalance(invoice.supplierId!, totalAmount);
	        }
	      }
	    }
	  }
	
	  // دالة لتحديث رصيد العميل
	  Future<void> _updateCustomerBalance(String customerId, double amount) async {
	    final customerJson = _customersBox.get(customerId);
	    if (customerJson != null) {
	      final customer = Customer.fromJson(Map<String, dynamic>.from(customerJson));
	      final newBalance = customer.currentBalance + amount;
	      final updatedCustomer = customer.copyWith(currentBalance: newBalance);
	      await _customersBox.put(customerId, updatedCustomer.toJson());
	    }
	  }
	
	  // دالة لتحديث رصيد المورد
	  Future<void> _updateSupplierBalance(String supplierId, double amount) async {
	    final supplierJson = _suppliersBox.get(supplierId);
	    if (supplierJson != null) {
	      final supplier = Supplier.fromJson(Map<String, dynamic>.from(supplierJson));
	      final newBalance = supplier.currentBalance + amount;
	      final updatedSupplier = supplier.copyWith(currentBalance: newBalance);
	      await _suppliersBox.put(supplierId, updatedSupplier.toJson());
	    }
	  }
	
	  // دالة لتحديث الصندوق (Cash Box)
	  // بما أن جدول الصندوق غير موجود، سنقوم بإنشائه وتبسيطه
	  Future<void> _updateCashBox(double amount, String description) async {
	    // سنستخدم صندوق واحد بسيط لتسجيل الرصيد الحالي
	    // يمكن تطوير هذا لاحقاً ليكون جدول قيود يومية
	    const cashBoxKey = 'current_balance';
	    final currentBalance = (_invoicesBox.get(cashBoxKey)?['balance'] as num?)?.toDouble() ?? 0.0;
	    final newBalance = currentBalance + amount;
	
	    await _invoicesBox.put(cashBoxKey, {
	      'balance': newBalance,
	      'last_update': DateTime.now().toIso8601String(),
	      'last_transaction': description,
	    });
	    // ملاحظة: استخدام _invoicesBox لتخزين رصيد الصندوق هو حل مؤقت وبسيط.
	    // يفضل إنشاء صندوق خاص بالصندوق (cash_box) في Initialize
	  }

  Future<void> updateInvoicee(Invoice invoice) async {
    if (invoice.id != null) {
      await _invoicesBox.put(invoice.id!, invoice.toJson());
    }
  }

  Future<void> deleteInvoice(String id) async {
    await _invoicesBox.delete(id);
  }

  List<Invoice> getAllInvoices() {
    return _invoicesBox.values
        .map((json) => Invoice.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Invoice? getInvoice(String id) {
    final json = _invoicesBox.get(id);
    if (json != null) {
      return Invoice.fromJson(Map<String, dynamic>.from(json));
    }
    return null;
  }

  // ==================== السندات ====================
  Future<void> addReceipt(Receipt receipt) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final receiptWithId = receipt;
    await _receiptsBox.put(id, receiptWithId.toJson());
  }

  Future<void> updateReceipt(Receipt receipt) async {
    if (receipt.id != null) {
      await _receiptsBox.put(receipt.id!, receipt.toJson());
    }
  }

  Future<void> deleteReceipt(String id) async {
    await _receiptsBox.delete(id);
  }

  List<Receipt> getAllReceipts() {
    return _receiptsBox.values
        .map((json) => Receipt.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Receipt? getReceipt(String id) {
    final json = _receiptsBox.get(id);
    if (json != null) {
      return Receipt.fromJson(Map<String, dynamic>.from(json));
    }
    return null;
  }

  // ==================== المصاريف ====================
  Future<void> addExpense(Expense expense) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final expenseWithId = expense;
    await _expensesBox.put(id, expenseWithId.toJson());
  }

  Future<void> updateExpense(Expense expense) async {
    if (expense.id != null) {
      await _expensesBox.put(expense.id!, expense.toJson());
    }
  }

  Future<void> deleteExpense(String id) async {
    await _expensesBox.delete(id);
  }

  List<Expense> getAllExpenses() {
    return _expensesBox.values
        .map((json) => Expense.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Expense? getExpense(String id) {
    final json = _expensesBox.get(id);
    if (json != null) {
      return Expense.fromJson(Map<String, dynamic>.from(json));
    }
    return null;
  }

  // ==================== عمليات عامة ====================
  Future<void> clearAllData() async {
    await _customersBox.clear();
    await _suppliersBox.clear();
    await _productsBox.clear();
    await _invoicesBox.clear();
    await _receiptsBox.clear();
    await _expensesBox.clear();
  }
}
