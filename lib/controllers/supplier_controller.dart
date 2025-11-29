import 'package:get/get.dart';
import '../constants/app_constants.dart';
import '../models/supplier_model.dart';
import '../models/transaction_model.dart';
import '../services/database_service.dart';

class SupplierController extends GetxController {
  final DatabaseService _db = DatabaseService();
  
  final RxList<Supplier> suppliers = <Supplier>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadSuppliers();
  }

  Future<void> loadSuppliers() async {
    try {
      isLoading.value = true;
      final allSuppliers = _db.getAllSuppliers();
      suppliers.value = allSuppliers;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل الموردين: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addSupplier(Supplier supplier) async {
    try {
      isLoading.value = true;
      await _db.addSupplier(supplier);
      await loadSuppliers();
      Get.snackbar('نجاح', 'تم إضافة المورد بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل إضافة المورد: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateSupplier(Supplier supplier) async {
    try {
      isLoading.value = true;
      await _db.updateSupplier(supplier);
      await loadSuppliers();
      Get.snackbar('نجاح', 'تم تحديث المورد بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحديث المورد: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSupplier(String id) async {
    try {
      isLoading.value = true;
      await _db.deleteSupplier(id);
      await loadSuppliers();
      Get.snackbar('نجاح', 'تم حذف المورد بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل حذف المورد: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<Supplier> get filteredSuppliers {
    if (searchQuery.isEmpty) {
      return suppliers;
    }
    return suppliers
        .where((supplier) =>
            supplier.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
            supplier.phone.contains(searchQuery.value))
        .toList();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

	  Supplier? getSupplier(String id) {
	    return suppliers.firstWhereOrNull((supplier) => supplier.id == id);
	  }
	
	  // دالة للحصول على كشف حساب المورد
	  Future<List<Transaction>> getAccountStatement(String supplierId) async {
	    final allInvoices = _db.getAllInvoices();
	    final allReceipts = _db.getAllReceipts();
	    final List<Transaction> transactions = [];
	
	    // 1. فواتير المشتريات (تزيد رصيد المورد - دائن)
	    for (var invoice in allInvoices.where((inv) => inv.supplierId == supplierId && inv.type == AppConstants.invoiceTypePurchase)) {
	      // إذا كانت آجلة فقط، يتم تسجيلها كحركة
	      if (invoice.paymentMethod == AppConstants.paymentMethodCredit) {
	        transactions.add(Transaction(
	          id: invoice.id!,
	          date: invoice.invoiceDate,
	          description: 'فاتورة مشتريات آجل رقم ${invoice.invoiceNumber}',
	          debit: 0,
	          credit: invoice.total,
	          balance: 0, // سيتم حساب الرصيد لاحقاً
	          referenceType: 'Invoice',
	          referenceId: invoice.id!,
	        ));
	      }
	    }
	
	    // 2. سندات الصرف (تنقص رصيد المورد - مدين)
	    for (var receipt in allReceipts.where((rec) => rec.supplierId == supplierId && rec.type == 'payment')) {
	      transactions.add(Transaction(
	        id: receipt.id!,
	        date: receipt.receiptDate,
	        description: 'سند صرف رقم ${receipt.receiptNumber}',
	        debit: receipt.amount,
	        credit: 0,
	        balance: 0, // سيتم حساب الرصيد لاحقاً
	        referenceType: 'Payment',
	        referenceId: receipt.id!,
	      ));
	    }
	
	    // 3. ترتيب الحركات حسب التاريخ
	    transactions.sort((a, b) => a.date.compareTo(b.date));
	
	    // 4. حساب الرصيد التراكمي
	    double currentBalance = 0;
	    for (var transaction in transactions) {
	      // للموردين: الرصيد الدائن هو الموجب
	      currentBalance += transaction.credit - transaction.debit;
	      
	      transactions[transactions.indexOf(transaction)] = Transaction(
	        id: transaction.id,
	        date: transaction.date,
	        description: transaction.description,
	        debit: transaction.debit,
	        credit: transaction.credit,
	        balance: currentBalance,
	        referenceType: transaction.referenceType,
	        referenceId: transaction.referenceId,
	      );
	    }
	
	    return transactions;
	  }
}
