import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../controllers/invoice_controller.dart';
import '../models/invoice_model.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_field.dart';
import '../routes/app_routes.dart';
import '../services/pdf_service.dart';
import '../widgets/custom_button.dart';

class InvoicesScreen extends StatelessWidget {
  final controller = Get.put(InvoiceController());
  final searchController = TextEditingController();

  InvoicesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'إدارة الفواتير',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // شريط البحث والفلاتر
          Padding(
            padding: const EdgeInsets.all(AppConstants.appPadding),
            child: Column(
              children: [
                CustomTextField(
                  label: 'بحث عن فاتورة',
                  hint: 'رقم الفاتورة أو اسم العميل/المورد',
                  prefixIcon: Icons.search,
                  controller: searchController,
                  onChanged: (value) {
                    // TODO: Implement search logic in controller
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Obx(() => DropdownButtonFormField<String>(
                            decoration: const InputDecoration(labelText: 'نوع الفاتورة'),
                            value: controller.filterType.value,
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('الكل')),
                              DropdownMenuItem(value: AppConstants.invoiceTypeSales, child: Text('مبيعات')),
                              DropdownMenuItem(value: AppConstants.invoiceTypePurchase, child: Text('مشتريات')),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                controller.filterType.value = value;
                              }
                            },
                          )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Obx(() => DropdownButtonFormField<String>(
                            decoration: const InputDecoration(labelText: 'حالة الدفع'),
                            value: controller.filterStatus.value,
                            items: [
                              const DropdownMenuItem(value: 'all', child: Text('الكل')),
                              const DropdownMenuItem(value: AppConstants.invoiceStatusPaid, child: Text('مدفوعة')),
                              const DropdownMenuItem(value: AppConstants.invoiceStatusPending, child: Text('معلقة')),
                              //DropdownMenuItem(value: AppConstants.invoiceStatusPartial, child: const Text('مدفوعة جزئياً')),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                controller.filterStatus.value = value;
                              }
                            },
                          )),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // قائمة الفواتير
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              if (controller.filteredInvoices.isEmpty) {
                return Center(
                  child: Text(
                    'لا توجد فواتير مطابقة',
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppConstants.appPadding),
                itemCount: controller.filteredInvoices.length,
                itemBuilder: (context, index) {
                  final invoice = controller.filteredInvoices[index];
                  return _buildInvoiceCard(context, invoice);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/invoice'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('فاتورة جديدة'),
      ),
    );
  }

	  void _showSharePrintDialog(Invoice invoice) {
	    Get.dialog(
	      AlertDialog(
	        title: Text('الفاتورة #${invoice.invoiceNumber}'),
	        content: const Text('هل تريد عرض تفاصيل الفاتورة، مشاركتها أو طباعتها؟'),
	        actions: [
	          TextButton(
	            onPressed: () => Get.back(),
	            child: const Text('إلغاء'),
	          ),
	          CustomButton(
	            label: 'طباعة',
	            onPressed: () {
	              Get.back();
	              PDFService().generateInvoicePdf(invoice, openFile: true);
	            },
	            width: 100,
	            isOutlined: true,
	          ),
	          CustomButton(
	            label: 'مشاركة',
	            onPressed: () {
	              Get.back();
	              PDFService().shareInvoice(invoice);
	            },
	            width: 100,
	            isOutlined: true,
	          ),
	          CustomButton(
	            label: 'عرض التفاصيل',
	            onPressed: () {
	              Get.back();
	              Get.toNamed(AppRoutes.invoiceDetails, arguments: invoice);
	            },
	            width: 150,
	          ),
	        ],
	      ),
	    );
	  }
	
	  Widget _buildInvoiceCard(BuildContext context, Invoice invoice) {
    Color statusColor;
    String statusText;

    switch (invoice.status) {
      case AppConstants.invoiceStatusPaid:
        statusColor = AppColors.success;
        statusText = 'مدفوعة';
        break;
      case AppConstants.invoiceStatusPending:
        statusColor = AppColors.error;
        statusText = 'معلقة';
        break;

      default:
        statusColor = AppColors.textSecondary;
        statusText = 'ملغاة';
    }

    return Padding(
	      padding: const EdgeInsets.only(bottom: 12),
	      child: CustomCard(
	        onTap: () => _showSharePrintDialog(invoice),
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
                        'فاتورة #${invoice.invoiceNumber}',
                        style: AppStyles.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        invoice.type == AppConstants.invoiceTypeSales
                            ? 'عميل: ${invoice.customerName ?? 'غير محدد'}'
                            : 'مورد: ${invoice.supplierName ?? 'غير محدد'}',
                        style: AppStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: AppStyles.radiusSmall,
                  ),
                  child: Text(
                    statusText,
                    style: AppStyles.labelSmall.copyWith(color: statusColor),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الإجمالي', style: AppStyles.labelSmall),
                    const SizedBox(height: 4),
                    Text(
                      'ر.س ${invoice.total.toStringAsFixed(2)}',
                      style: AppStyles.headingSmall.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('التاريخ', style: AppStyles.labelSmall),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('yyyy-MM-dd').format(invoice.invoiceDate),
                      style: AppStyles.bodyMedium,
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
}
