import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../controllers/receipt_controller.dart';
import '../controllers/customer_controller.dart';
import '../controllers/supplier_controller.dart';
import '../models/receipt_model.dart';
import '../models/customer_model.dart';
import '../models/supplier_model.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_field.dart';

class ReceiptsScreen extends StatelessWidget {
  final controller = Get.put(ReceiptController());
  final customerController = Get.find<CustomerController>();
  final supplierController = Get.find<SupplierController>();

  ReceiptsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'سندات القبض والصرف',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // شريط الفلاتر ورصيد الصندوق
          Padding(
            padding: const EdgeInsets.all(AppConstants.appPadding),
            child: Column(
              children: [
                Obx(() => CustomCard(
                      padding: const EdgeInsets.all(12),
                      backgroundColor: AppColors.primaryLight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'رصيد الصندوق الحالي:',
                            style: AppStyles.labelLarge.copyWith(color: AppColors.textWhite),
                          ),
                          Text(
                            'ر.س ${controller.cashBoxBalance.toStringAsFixed(2)}',
                            style: AppStyles.headingSmall.copyWith(color: AppColors.secondary),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 12),
                Obx(() => Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            label: 'سندات القبض',
                            onPressed: () => controller.setFilterType('receipt'),
                            isOutlined: controller.filterType.value != 'receipt',
                            height: 40,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            label: 'سندات الصرف',
                            onPressed: () => controller.setFilterType('payment'),
                            isOutlined: controller.filterType.value != 'payment',
                            height: 40,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            label: 'الكل',
                            onPressed: () => controller.setFilterType('all'),
                            isOutlined: controller.filterType.value != 'all',
                            height: 40,
                          ),
                        ),
                      ],
                    )),
              ],
            ),
          ),
          // قائمة السندات
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.filteredReceipts.isEmpty) {
                return Center(
                  child: Text(
                    'لا توجد سندات مطابقة',
                    style: AppStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppConstants.appPadding),
                itemCount: controller.filteredReceipts.length,
                itemBuilder: (context, index) {
                  final receipt = controller.filteredReceipts[index];
                  return _buildReceiptCard(context, receipt);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddReceiptDialog(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('سند جديد'),
      ),
    );
  }

  Widget _buildReceiptCard(BuildContext context, Receipt receipt) {
    final isReceipt = receipt.isReceipt;
    final color = isReceipt ? AppColors.success : AppColors.error;
    final title = isReceipt ? 'سند قبض' : 'سند صرف';
    final partyName = receipt.customerName ?? receipt.supplierName ?? 'غير محدد';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CustomCard(
        onTap: () => _showReceiptDetailsDialog(context, receipt),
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
                        '$title #${receipt.receiptNumber}',
                        style: AppStyles.labelLarge.copyWith(color: color),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'الطرف: $partyName',
                        style: AppStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  'ر.س ${receipt.amount.toStringAsFixed(2)}',
                  style: AppStyles.headingSmall.copyWith(color: color),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'التاريخ: ${DateFormat('yyyy-MM-dd').format(receipt.receiptDate)}',
                  style: AppStyles.bodyMedium,
                ),
                Text(
                  'الطريقة: ${receipt.paymentMethod}',
                  style: AppStyles.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddReceiptDialog(BuildContext context) {
    final typeController = 'receipt'.obs;
    final amountController = TextEditingController();
    final paymentMethodController = TextEditingController(text: AppConstants.paymentMethodCash);
    final descriptionController = TextEditingController();
    final dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
    DateTime selectedDate = DateTime.now();
    Customer? selectedCustomer;
    Supplier? selectedSupplier;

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
      Obx(() => AlertDialog(
            title: Text(typeController.value == 'receipt' ? 'إضافة سند قبض' : 'إضافة سند صرف'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('قبض'),
                          value: 'receipt',
                          groupValue: typeController.value,
                          onChanged: (value) => typeController.value = value!,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('صرف'),
                          value: 'payment',
                          groupValue: typeController.value,
                          onChanged: (value) => typeController.value = value!,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // اختيار الطرف (عميل/مورد)
                  if (typeController.value == 'receipt')
                    DropdownButtonFormField<Customer>(
                      decoration: const InputDecoration(labelText: 'العميل'),
                      value: selectedCustomer,
                      items: customerController.customers.map((Customer customer) {
                        return DropdownMenuItem<Customer>(
                          value: customer,
                          child: Text(customer.name),
                        );
                      }).toList(),
                      onChanged: (Customer? newValue) => selectedCustomer = newValue,
                    )
                  else
                    DropdownButtonFormField<Supplier>(
                      decoration: const InputDecoration(labelText: 'المورد'),
                      value: selectedSupplier,
                      items: supplierController.suppliers.map((Supplier supplier) {
                        return DropdownMenuItem<Supplier>(
                          value: supplier,
                          child: Text(supplier.name),
                        );
                      }).toList(),
                      onChanged: (Supplier? newValue) => selectedSupplier = newValue,
                    ),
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
                    label: 'الوصف/البيان',
                    controller: descriptionController,
                    maxLines: 3,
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
              TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
              CustomButton(
                label: 'حفظ السند',
                width: 120,
                onPressed: () {
                  final receipt = Receipt(
                    receiptNumber: 'REC-${DateTime.now().millisecondsSinceEpoch}',
                    type: typeController.value,
                    amount: double.tryParse(amountController.text) ?? 0,
                    paymentMethod: paymentMethodController.text,
                    description: descriptionController.text,
                    receiptDate: selectedDate,
                    customerId: typeController.value == 'receipt' ? selectedCustomer?.id : null,
                    customerName: typeController.value == 'receipt' ? selectedCustomer?.name : null,
                    supplierId: typeController.value == 'payment' ? selectedSupplier?.id : null,
                    supplierName: typeController.value == 'payment' ? selectedSupplier?.name : null,
                    createdAt: DateTime.now(),
                  );
                  controller.addReceipt(receipt);
                  Get.back();
                },
              ),
            ],
          )),
    );
  }

  void _showReceiptDetailsDialog(BuildContext context, Receipt receipt) {
    Get.dialog(
      AlertDialog(
        title: Text(receipt.isReceipt ? 'تفاصيل سند القبض' : 'تفاصيل سند الصرف'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('رقم السند:', receipt.receiptNumber),
              _buildDetailRow('النوع:', receipt.isReceipt ? 'قبض' : 'صرف'),
              _buildDetailRow(
                receipt.isReceipt ? 'العميل:' : 'المورد:',
                receipt.customerName ?? receipt.supplierName ?? 'غير محدد',
              ),
              _buildDetailRow(
                'المبلغ:',
                'ر.س ${receipt.amount.toStringAsFixed(2)}',
              ),
              _buildDetailRow('طريقة الدفع:', receipt.paymentMethod),
              _buildDetailRow('التاريخ:', DateFormat('yyyy-MM-dd').format(receipt.receiptDate)),
              _buildDetailRow('البيان:', receipt.description ?? 'لا يوجد'),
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
