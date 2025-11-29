import 'package:get/get.dart';
import '../constants/app_constants.dart';
import '../models/customer_model.dart';
import '../models/transaction_model.dart';
import '../services/database_service.dart';

class CustomerController extends GetxController {
  final DatabaseService _db = DatabaseService();

  final RxList<Customer> customers = <Customer>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

 // @override
  // void onInit() {
  //   super.onInit();
  //   loadCustomers();
  // }
  @override
  void onReady() {
    super.onReady();
    loadCustomers();
  }
  Future<void> loadCustomers() async {
    try {
      isLoading.value = true;
      final allCustomers = await _db.getAllCustomers();
      customers.value = allCustomers;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل العملاء: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addCustomer(Customer customer) async {
    try {
      isLoading.value = true;
      await _db.addCustomer(customer);
      await loadCustomers();
      Get.snackbar('نجاح', 'تم إضافة العميل بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل إضافة العميل: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateCustomer(Customer customer) async {
    try {
      isLoading.value = true;
      await _db.updateCustomer(customer);
      await loadCustomers();
      Get.snackbar('نجاح', 'تم تحديث العميل بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحديث العميل: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteCustomer(String id) async {
    try {
      isLoading.value = true;
      await _db.deleteCustomer(id);
      await loadCustomers();
      Get.snackbar('نجاح', 'تم حذف العميل بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل حذف العميل: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<Customer> get filteredCustomers {
    if (searchQuery.isEmpty) {
      return customers;
    }
    return customers
        .where((customer) =>
            customer.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
            customer.phone.contains(searchQuery.value))
        .toList();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

	  Customer? getCustomer(String id) {
	    return customers.firstWhereOrNull((customer) => customer.id == id);
	  }
	
	  // دالة للحصول على كشف حساب العميل
	  Future<List<Transaction>> getAccountStatement(String customerId) async {
	    final allInvoices = _db.getAllInvoices();
	    final allReceipts = _db.getAllReceipts();
	    final List<Transaction> transactions = [];
	
	    // 1. فواتير المبيعات (تزيد رصيد العميل - مدين)
	    for (var invoice in allInvoices.where((inv) => inv.customerId == customerId && inv.type == AppConstants.invoiceTypeSales)) {
	      // إذا كانت آجلة فقط، يتم تسجيلها كحركة
	      if (invoice.paymentMethod == AppConstants.paymentMethodCredit) {
	        transactions.add(Transaction(
	          id: invoice.id!,
	          date: invoice.invoiceDate,
	          description: 'فاتورة مبيعات آجل رقم ${invoice.invoiceNumber}',
	          debit: invoice.total,
	          credit: 0,
	          balance: 0, // سيتم حساب الرصيد لاحقاً
	          referenceType: 'Invoice',
	          referenceId: invoice.id!,
	        ));
	      }
	    }
	
	    // 2. سندات القبض (تنقص رصيد العميل - دائن)
	    for (var receipt in allReceipts.where((rec) => rec.customerId == customerId && rec.type == 'receipt')) {
	      transactions.add(Transaction(
	        id: receipt.id!,
	        date: receipt.receiptDate,
	        description: 'سند قبض رقم ${receipt.receiptNumber}',
	        debit: 0,
	        credit: receipt.amount,
	        balance: 0, // سيتم حساب الرصيد لاحقاً
	        referenceType: 'Receipt',
	        referenceId: receipt.id!,
	      ));
	    }
	
	    // 3. ترتيب الحركات حسب التاريخ
	    transactions.sort((a, b) => a.date.compareTo(b.date));
	
	    // 4. حساب الرصيد التراكمي
	    double currentBalance = 0;
	    for (var transaction in transactions) {
	      currentBalance += transaction.debit - transaction.credit;
	      // تحديث الرصيد في الكائن (بما أن Transaction ليست Rx، يجب أن ننشئ قائمة جديدة أو نعدل الكائن)
	      // بما أننا لا نستطيع تعديل final field، سنعيد بناء القائمة مع الرصيد
	      // سنقوم بتبسيط الأمر هنا ونفترض أننا نعدل الكائن مباشرة (وهو غير ممكن في Dart مع final)
	      // سنقوم بإعادة بناء الكائن في واجهة العرض أو نستخدم قائمة من الخرائط
	      // لغرض هذا الكشف، سنقوم بإعادة قائمة من الكائنات مع الرصيد المحسوب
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
