import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_field.dart';

class ExpensesScreen extends StatelessWidget {
  final controller = Get.put(ExpenseController());
  final searchController = TextEditingController();

  ExpensesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'إدارة المصاريف',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(AppConstants.appPadding),
            child: CustomTextField(
              label: 'بحث عن مصروف',
              hint: 'الوصف أو الفئة',
              prefixIcon: Icons.search,
              controller: searchController,
              onChanged: (value) {
                controller.updateSearchQuery(value);
              },
            ),
          ),
          // قائمة المصاريف
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              if (controller.filteredExpenses.isEmpty) {
                return Center(
                  child: Text(
                    'لا توجد مصاريف مسجلة',
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppConstants.appPadding),
                itemCount: controller.filteredExpenses.length,
                itemBuilder: (context, index) {
                  final expense = controller.filteredExpenses[index];
                  return _buildExpenseCard(context, expense);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddExpenseDialog(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('إضافة مصروف'),
      ),
    );
  }

  Widget _buildExpenseCard(BuildContext context, Expense expense) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CustomCard(
        onTap: () => _showExpenseDetailsDialog(context, expense),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.description,
                        style: AppStyles.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الفئة: ${expense.category}',
                        style: AppStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Text('تعديل'),
                      onTap: () => _showEditExpenseDialog(context, expense),
                    ),
                    PopupMenuItem(
                      child: const Text('حذف'),
                      onTap: () {
                        Get.dialog(
                          AlertDialog(
                            title: const Text('تأكيد الحذف'),
                            content: const Text('هل تريد حذف هذا المصروف؟'),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(),
                                child: const Text('إلغاء'),
                              ),
                              TextButton(
                                onPressed: () {
                                  controller.deleteExpense(expense.id!);
                                  Get.back();
                                },
                                child: const Text('حذف'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المبلغ',
                      style: AppStyles.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ر.س ${expense.amount.toStringAsFixed(2)}',
                      style: AppStyles.labelLarge.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'التاريخ',
                      style: AppStyles.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('yyyy-MM-dd').format(expense.expenseDate),
                      style: AppStyles.labelLarge,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    final categoryController = TextEditingController();
    final descriptionController = TextEditingController();
    final amountController = TextEditingController();
    final paymentMethodController = TextEditingController(text: 'نقداً');
    final dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    DateTime selectedDate = DateTime.now();

    Future<void> _selectDate(BuildContext context) async {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2000),
        lastDate: DateTime(2101),
      );
      if (picked != null && picked != selectedDate) {
        selectedDate = picked;
        dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
      }
    }

    Get.dialog(
      AlertDialog(
        title: const Text('إضافة مصروف جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(label: 'الفئة', controller: categoryController),
              const SizedBox(height: 16),
              CustomTextField(label: 'الوصف', controller: descriptionController),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'المبلغ',
                controller: amountController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'طريقة الدفع',
                controller: paymentMethodController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'التاريخ',
                controller: dateController,
                readOnly: true,
                suffixIcon: Icons.calendar_today,
                onSuffixIconPressed: () => _selectDate(context),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          CustomButton(
            label: 'إضافة',
            width: 100,
            onPressed: () {
              final expense = Expense(
                category: categoryController.text,
                description: descriptionController.text,
                amount: double.tryParse(amountController.text) ?? 0,
                paymentMethod: paymentMethodController.text,
                expenseDate: selectedDate,
                createdAt: DateTime.now(),
              );
              controller.addExpense(expense);
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showEditExpenseDialog(BuildContext context, Expense expense) {
    final categoryController = TextEditingController(text: expense.category);
    final descriptionController = TextEditingController(text: expense.description);
    final amountController = TextEditingController(text: expense.amount.toString());
    final paymentMethodController = TextEditingController(text: expense.paymentMethod);
    DateTime selectedDate = expense.expenseDate;
    final dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(selectedDate),
    );

    Future<void> _selectDate(BuildContext context) async {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2000),
        lastDate: DateTime(2101),
      );
      if (picked != null && picked != selectedDate) {
        selectedDate = picked;
        dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
      }
    }

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل المصروف'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(label: 'الفئة', controller: categoryController),
              const SizedBox(height: 16),
              CustomTextField(label: 'الوصف', controller: descriptionController),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'المبلغ',
                controller: amountController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'طريقة الدفع',
                controller: paymentMethodController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'التاريخ',
                controller: dateController,
                readOnly: true,
                suffixIcon: Icons.calendar_today,
                onSuffixIconPressed: () => _selectDate(context),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          CustomButton(
            label: 'تحديث',
            width: 100,
            onPressed: () {
              // final updatedExpense = expense.copyWith(
              //   category: categoryController.text,
              //   description: descriptionController.text,
              //   amount: double.tryParse(amountController.text) ?? 0,
              //   paymentMethod: paymentMethodController.text,
              //   expenseDate: selectedDate,
              //   updatedAt: DateTime.now(),
              // );
              // controller.updateExpense(updatedExpense);
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showExpenseDetailsDialog(BuildContext context, Expense expense) {
    Get.dialog(
      AlertDialog(
        title: const Text('تفاصيل المصروف'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('الفئة:', expense.category),
              _buildDetailRow('الوصف:', expense.description),
              _buildDetailRow(
                'المبلغ:',
                'ر.س ${expense.amount.toStringAsFixed(2)}',
              ),
              _buildDetailRow('طريقة الدفع:', expense.paymentMethod),
              _buildDetailRow(
                'التاريخ:',
                DateFormat('yyyy-MM-dd').format(expense.expenseDate),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppStyles.labelMedium),
          Text(value, style: AppStyles.bodyMedium),
        ],
      ),
    );
  }
}
