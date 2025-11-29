import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../controllers/customer_controller.dart';
import '../models/customer_model.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_field.dart';
import '../routes/app_routes.dart';

class CustomersScreen extends StatelessWidget {
  final controller = Get.put(CustomerController());
  final searchController = TextEditingController();

  CustomersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    controller.loadCustomers();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'إدارة العملاء',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(AppConstants.appPadding),
            child: CustomTextField(
              label: 'بحث عن عميل',
              hint: 'اسم أو رقم الهاتف',
              prefixIcon: Icons.search,
              controller: searchController,
              onChanged: (value) {
                controller.updateSearchQuery(value);
              },
            ),
          ),
          // قائمة العملاء
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              if (controller.filteredCustomers.isEmpty) {
                return Center(
                  child: Text(
                    'لا توجد عملاء',
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppConstants.appPadding),
                itemCount: controller.filteredCustomers.length,
                itemBuilder: (context, index) {
                  final customer = controller.filteredCustomers[index];
                  return _buildCustomerCard(context, customer);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCustomerDialog(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('إضافة عميل'),
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context, Customer customer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CustomCard(
        onTap: () => _showCustomerDetailsDialog(context, customer),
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
                        customer.name,
                        style: AppStyles.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        customer.phone,
                        style: AppStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Text('تعديل'),
                      onTap: () => _showEditCustomerDialog(context, customer),
                    ),
                    PopupMenuItem(
                      child: const Text('حذف'),
                      onTap: () {
                        Get.dialog(
                          AlertDialog(
                            title: const Text('تأكيد الحذف'),
                            content: const Text('هل تريد حذف هذا العميل؟'),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(),
                                child: const Text('إلغاء'),
                              ),
                              TextButton(
                                onPressed: () {
                                  controller.deleteCustomer(customer.id!);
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
	                      'ر.س ${customer.currentBalance.toStringAsFixed(2)}',
	                      style: AppStyles.labelLarge.copyWith(
	                        color: customer.currentBalance > 0
	                            ? AppColors.success
	                            : AppColors.error,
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
	                      'ر.س ${customer.creditLimit.toStringAsFixed(2)}',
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
	                  'accountId': customer.id!,
	                  'accountType': 'customer',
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

  void _showAddCustomerDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final addressController = TextEditingController();
    final creditLimitController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('إضافة عميل جديد'),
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
              final customer = Customer(
                name: nameController.text,
                phone: phoneController.text,
                email: emailController.text,
                address: addressController.text,
                creditLimit: double.tryParse(creditLimitController.text) ?? 0,
                createdAt: DateTime.now(),
              );
              controller.addCustomer(customer);
              // يجب إغلاق مربع الحوار بعد الحفظ
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showEditCustomerDialog(BuildContext context, Customer customer) {
    final nameController = TextEditingController(text: customer.name);
    final phoneController = TextEditingController(text: customer.phone);
    final emailController = TextEditingController(text: customer.email);
    final addressController = TextEditingController(text: customer.address);
    final creditLimitController = TextEditingController(
      text: customer.creditLimit.toString(),
    );

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل العميل'),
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
              final updatedCustomer = customer.copyWith(
                name: nameController.text,
                phone: phoneController.text,
                email: emailController.text,
                address: addressController.text,
                creditLimit: double.tryParse(creditLimitController.text) ?? 0,
                updatedAt: DateTime.now(),
              );
              controller.updateCustomer(updatedCustomer);
              // يجب إغلاق مربع الحوار بعد التحديث
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showCustomerDetailsDialog(BuildContext context, Customer customer) {
    Get.dialog(
      AlertDialog(
        title: const Text('تفاصيل العميل'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('الاسم:', customer.name),
              _buildDetailRow('الهاتف:', customer.phone),
              _buildDetailRow('البريد:', customer.email ?? 'غير محدد'),
              _buildDetailRow('العنوان:', customer.address ?? 'غير محدد'),
              _buildDetailRow(
                'حد الائتمان:',
                'ر.س ${customer.creditLimit.toStringAsFixed(2)}',
              ),
              _buildDetailRow(
                'الرصيد الحالي:',
                'ر.س ${customer.currentBalance.toStringAsFixed(2)}',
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
