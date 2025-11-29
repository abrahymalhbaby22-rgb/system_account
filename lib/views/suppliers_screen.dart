import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../controllers/supplier_controller.dart';
import '../models/supplier_model.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_field.dart';
import '../routes/app_routes.dart';

class SuppliersScreen extends StatelessWidget {
  final controller = Get.put(SupplierController());
  final searchController = TextEditingController();

  SuppliersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'إدارة الموردين',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(AppConstants.appPadding),
            child: CustomTextField(
              label: 'بحث عن مورد',
              hint: 'اسم أو رقم الهاتف',
              prefixIcon: Icons.search,
              controller: searchController,
              onChanged: (value) {
                controller.updateSearchQuery(value);
              },
            ),
          ),
          // قائمة الموردين
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              if (controller.filteredSuppliers.isEmpty) {
                return Center(
                  child: Text(
                    'لا يوجد موردين',
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppConstants.appPadding),
                itemCount: controller.filteredSuppliers.length,
                itemBuilder: (context, index) {
                  final supplier = controller.filteredSuppliers[index];
                  return _buildSupplierCard(context, supplier);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSupplierDialog(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('إضافة مورد'),
      ),
    );
  }

  Widget _buildSupplierCard(BuildContext context, Supplier supplier) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CustomCard(
        onTap: () => _showSupplierDetailsDialog(context, supplier),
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
                        supplier.name,
                        style: AppStyles.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        supplier.phone,
                        style: AppStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Text('تعديل'),
                      onTap: () => _showEditSupplierDialog(context, supplier),
                    ),
                    PopupMenuItem(
                      child: const Text('حذف'),
                      onTap: () {
                        Get.dialog(
                          AlertDialog(
                            title: const Text('تأكيد الحذف'),
                            content: const Text('هل تريد حذف هذا المورد؟'),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(),
                                child: const Text('إلغاء'),
                              ),
                              TextButton(
                                onPressed: () {
                                  controller.deleteSupplier(supplier.id!);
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
	                      'الرصيد الحالي',
	                      style: AppStyles.labelSmall,
	                    ),
	                    const SizedBox(height: 4),
	                    Text(
	                      'ر.س ${supplier.currentBalance.toStringAsFixed(2)}',
	                      style: AppStyles.labelLarge.copyWith(
	                        color: supplier.currentBalance > 0
	                            ? AppColors.error
	                            : AppColors.success,
	                      ),
	                    ),
	                  ],
	                ),
	                Column(
	                  crossAxisAlignment: CrossAxisAlignment.end,
	                  children: [
	                    Text(
	                      'حد الائتمان',
	                      style: AppStyles.labelSmall,
	                    ),
	                    const SizedBox(height: 4),
	                    Text(
	                      'ر.س ${supplier.creditLimit.toStringAsFixed(2)}',
	                      style: AppStyles.labelLarge,
	                    ),
	                  ],
	                ),
	              ],
	            ),
	            const SizedBox(height: 12),
	            CustomButton(
	              label: 'كشف حساب',
	              onPressed: () {
	                Get.toNamed(AppRoutes.accountStatement, arguments: {
	                  'accountId': supplier.id!,
	                  'accountType': 'supplier',
	                });
	              },
	              isOutlined: true,
	              height: 40,
	            ),
          ],
        ),
      ),
    );
  }

  void _showAddSupplierDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final addressController = TextEditingController();
    final creditLimitController = TextEditingController();
    final taxIdController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('إضافة مورد جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                label: 'الاسم',
                controller: nameController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'رقم الهاتف',
                controller: phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'البريد الإلكتروني',
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'العنوان',
                controller: addressController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'حد الائتمان',
                controller: creditLimitController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'الرقم الضريبي',
                controller: taxIdController,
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
              final supplier = Supplier(
                name: nameController.text,
                phone: phoneController.text,
                email: emailController.text,
                address: addressController.text,
                creditLimit: double.tryParse(creditLimitController.text) ?? 0,
                taxId: taxIdController.text,
                createdAt: DateTime.now(),
              );
              controller.addSupplier(supplier);
              // يجب إغلاق مربع الحوار بعد الحفظ
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showEditSupplierDialog(BuildContext context, Supplier supplier) {
    final nameController = TextEditingController(text: supplier.name);
    final phoneController = TextEditingController(text: supplier.phone);
    final emailController = TextEditingController(text: supplier.email);
    final addressController = TextEditingController(text: supplier.address);
    final creditLimitController = TextEditingController(
      text: supplier.creditLimit.toString(),
    );
    final taxIdController = TextEditingController(text: supplier.taxId);

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل المورد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                label: 'الاسم',
                controller: nameController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'رقم الهاتف',
                controller: phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'البريد الإلكتروني',
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'العنوان',
                controller: addressController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'حد الائتمان',
                controller: creditLimitController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'الرقم الضريبي',
                controller: taxIdController,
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
              final updatedSupplier = supplier.copyWith(
                name: nameController.text,
                phone: phoneController.text,
                email: emailController.text,
                address: addressController.text,
                creditLimit: double.tryParse(creditLimitController.text) ?? 0,
                taxId: taxIdController.text,
                updatedAt: DateTime.now(),
              );
              controller.updateSupplier(updatedSupplier);
              // يجب إغلاق مربع الحوار بعد التحديث
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showSupplierDetailsDialog(BuildContext context, Supplier supplier) {
    Get.dialog(
      AlertDialog(
        title: const Text('تفاصيل المورد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('الاسم:', supplier.name),
              _buildDetailRow('الهاتف:', supplier.phone),
              _buildDetailRow('البريد:', supplier.email ?? 'غير محدد'),
              _buildDetailRow('العنوان:', supplier.address ?? 'غير محدد'),
              _buildDetailRow('الرقم الضريبي:', supplier.taxId ?? 'غير محدد'),
              _buildDetailRow(
                'حد الائتمان:',
                'ر.س ${supplier.creditLimit.toStringAsFixed(2)}',
              ),
              _buildDetailRow(
                'الرصيد الحالي:',
                'ر.س ${supplier.currentBalance.toStringAsFixed(2)}',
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
