import 'package:get/get.dart';
import '../models/expense_model.dart';
import '../services/database_service.dart';

class ExpenseController extends GetxController {
  final DatabaseService _db = DatabaseService();
  
  final RxList<Expense> expenses = <Expense>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    try {
      isLoading.value = true;
      final allExpenses = _db.getAllExpenses();
      expenses.value = allExpenses;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل المصاريف: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addExpense(Expense expense) async {
    try {
      isLoading.value = true;
      await _db.addExpense(expense);
      await loadExpenses();
      Get.snackbar('نجاح', 'تم إضافة المصروف بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل إضافة المصروف: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateExpense(Expense expense) async {
    try {
      isLoading.value = true;
      await _db.updateExpense(expense);
      await loadExpenses();
      Get.snackbar('نجاح', 'تم تحديث المصروف بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحديث المصروف: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteExpense(String id) async {
    try {
      isLoading.value = true;
      await _db.deleteExpense(id);
      await loadExpenses();
      Get.snackbar('نجاح', 'تم حذف المصروف بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل حذف المصروف: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<Expense> get filteredExpenses {
    if (searchQuery.isEmpty) {
      return expenses;
    }
    return expenses
        .where((expense) =>
            expense.description.toLowerCase().contains(searchQuery.toLowerCase()) ||
            expense.category.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  double get totalExpenses {
    return expenses.fold(0, (sum, expense) => sum + expense.amount);
  }

  Map<String, double> get expensesByCategory {
    final Map<String, double> categories = {};
    for (var expense in expenses) {
      categories.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return categories;
  }
}
