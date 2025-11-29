import 'package:get/get.dart';
import '../models/receipt_model.dart';
import '../services/database_service.dart';

class ReceiptController extends GetxController {
  final DatabaseService _db = DatabaseService();
  
  final RxList<Receipt> receipts = <Receipt>[].obs;
  final RxBool isLoading = false.obs;
  final RxString filterType = 'all'.obs; // 'receipt' or 'payment'

  @override
  void onInit() {
    super.onInit();
    loadReceipts();
  }

  Future<void> loadReceipts() async {
    try {
      isLoading.value = true;
      final allReceipts = _db.getAllReceipts();
      receipts.value = allReceipts;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل السندات: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addReceipt(Receipt receipt) async {
    try {
      isLoading.value = true;
      await _db.addReceipt(receipt);
      await loadReceipts();
      Get.snackbar('نجاح', 'تم إضافة السند بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل إضافة السند: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateReceipt(Receipt receipt) async {
    try {
      isLoading.value = true;
      await _db.updateReceipt(receipt);
      await loadReceipts();
      Get.snackbar('نجاح', 'تم تحديث السند بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحديث السند: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteReceipt(String id) async {
    try {
      isLoading.value = true;
      await _db.deleteReceipt(id);
      await loadReceipts();
      Get.snackbar('نجاح', 'تم حذف السند بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل حذف السند: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<Receipt> get filteredReceipts {
    if (filterType.value == 'all') {
      return receipts;
    }
    return receipts
        .where((receipt) => receipt.type == filterType.value)
        .toList();
  }

  void setFilterType(String type) {
    filterType.value = type;
  }

  double get totalReceiptsAmount {
    return receipts
        .where((r) => r.isReceipt)
        .fold(0, (sum, r) => sum + r.amount);
  }

  double get totalPaymentsAmount {
    return receipts
        .where((r) => r.isPayment)
        .fold(0, (sum, r) => sum + r.amount);
  }

  double get cashBoxBalance => totalReceiptsAmount - totalPaymentsAmount;
}
