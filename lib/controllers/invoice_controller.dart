import 'package:get/get.dart';
import '../models/invoice_model.dart';
import '../services/database_service.dart';
import '../constants/app_constants.dart';
import 'product_controller.dart'; // نحتاج للوصول إلى متحكم المنتجات

class InvoiceController extends GetxController {
  final DatabaseService _db = DatabaseService();
  
  final RxList<Invoice> invoices = <Invoice>[].obs;
  final RxList<InvoiceItem> currentItems = <InvoiceItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxString filterType = 'all'.obs;
  final RxString filterStatus = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    loadInvoices();
  }

  Future<void> loadInvoices() async {
    try {
      isLoading.value = true;
      final allInvoices = _db.getAllInvoices();
      invoices.value = allInvoices;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل الفواتير: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Future<void> addInvoice(Invoice invoice) async {
  //   try {
  //     isLoading.value = true;
	//       await _db.addInvoice(invoice);
	//       await loadInvoices();
  //     Get.snackbar('نجاح', 'تم إنشاء الفاتورة بنجاح');
  //   } catch (e) {
  //     Get.snackbar('خطأ', 'فشل إنشاء الفاتورة: $e');
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
  Future<String> addInvoice(Invoice invoice) async {
    try {
      isLoading.value = true;

      final newId = await _db.addInvoice(invoice);

      await loadInvoices();

      Get.snackbar('نجاح', 'تم إنشاء الفاتورة بنجاح');

      return newId;

    } catch (e) {
      Get.snackbar('خطأ', 'فشل إنشاء الفاتورة: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> updateInvoice(Invoice invoice) async {
    try {
      isLoading.value = true;
      // المنطق الكامل يتطلب جلب الفاتورة القديمة ومقارنة الأصناف
      // لتبسيط العملية حالياً، نفترض أن التحديثات لا تؤثر على المخزون بشكل كبير
      await _db.updateInvoice(invoice);
      await loadInvoices();
      Get.snackbar('نجاح', 'تم تحديث الفاتورة بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحديث الفاتورة: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteInvoice(String id) async {
    try {
      isLoading.value = true;
      final invoice = _db.getInvoice(id);
	      // ملاحظة: يجب إضافة منطق عكس القيود المحاسبية والمخزونية عند الحذف في DatabaseService
	      await _db.deleteInvoice(id);
      await loadInvoices();
      Get.snackbar('نجاح', 'تم حذف الفاتورة بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل حذف الفاتورة: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void addInvoiceItem(InvoiceItem item) {
    currentItems.add(item);
  }

  void removeInvoiceItem(int index) {
    currentItems.removeAt(index);
  }

  double get currentSubtotal {
    return currentItems.fold(0, (sum, item) => sum + item.subtotal);
  }

  double get currentTotalTax {
    return currentItems.fold(0, (sum, item) => sum + item.tax);
  }

  double get currentTotal {
    return currentItems.fold(0, (sum, item) => sum + item.total);
  }

	  List<Invoice> get filteredInvoices {
	    List<Invoice> filtered = invoices.toList(); // يجب تحويلها إلى قائمة عادية للفلترة

	    if (filterType.value != 'all') {
	      filtered = filtered.where((inv) => inv.type == filterType.value).toList();
	    }
	
	    // يجب إزالة فلترة حالة الدفع لأننا ألغينا حالة الدفع من الواجهة
	    // إذا كان المستخدم لا يزال يستخدمها، سنبقيها مؤقتاً ولكن يجب أن تكون منطقية مع طرق الدفع الجديدة
	    // سنفترض أن 'آجل' تعني 'Pending' و 'نقداً' تعني 'Paid'
	    if (filterStatus.value != 'all') {
	      filtered = filtered.where((inv) => inv.status == filterStatus.value).toList();
	    }
	
	    return filtered;
  }

  double get totalSales {
    return invoices
        .where((inv) => inv.type == AppConstants.invoiceTypeSales)
        .fold(0, (sum, inv) => sum + inv.total);
  }

  double get totalPurchases {
    return invoices
        .where((inv) => inv.type == AppConstants.invoiceTypePurchase)
        .fold(0, (sum, inv) => sum + inv.total);
  }

  double get totalReceivable {
    return invoices
        .where((inv) => inv.type == AppConstants.invoiceTypeSales && !inv.isPaid)
        .fold(0, (sum, inv) => sum + inv.remainingAmount);
  }

  double get totalPayable {
    return invoices
        .where((inv) => inv.type == AppConstants.invoiceTypePurchase && !inv.isPaid)
        .fold(0, (sum, inv) => sum + inv.remainingAmount);
  }


}
