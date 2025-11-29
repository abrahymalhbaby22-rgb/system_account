import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../controllers/product_controller.dart';
import '../models/product_model.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_field.dart';

class ProductsScreen extends StatelessWidget {
  final controller = Get.put(ProductController());
  final searchController = TextEditingController();

  ProductsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'إدارة الأصناف/المنتجات',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(AppConstants.appPadding),
            child: CustomTextField(
              label: 'بحث عن صنف',
              hint: 'اسم أو باركود الصنف',
              prefixIcon: Icons.search,
              controller: searchController,
              onChanged: (value) {
                controller.updateSearchQuery(value);
              },
            ),
          ),
          // قائمة المنتجات
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              if (controller.filteredProducts.isEmpty) {
                return Center(
                  child: Text(
                    'لا توجد أصناف',
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppConstants.appPadding),
                itemCount: controller.filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = controller.filteredProducts[index];
                  return _buildProductCard(context, product);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddProductDialog(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('إضافة صنف'),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final isLowStock = product.quantity <= product.minQuantity;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CustomCard(
        onTap: () => _showProductDetailsDialog(context, product),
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
                        product.name,
                        style: AppStyles.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'باركود: ${product.barcode ?? 'غير محدد'}',
                        style: AppStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Text('تعديل'),
                      onTap: () => _showEditProductDialog(context, product),
                    ),
                    PopupMenuItem(
                      child: const Text('حذف'),
                      onTap: () {
                        Get.dialog(
                          AlertDialog(
                            title: const Text('تأكيد الحذف'),
                            content: const Text('هل تريد حذف هذا الصنف؟'),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(),
                                child: const Text('إلغاء'),
                              ),
                              TextButton(
                                onPressed: () {
                                  controller.deleteProduct(product.id!);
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
                      'الكمية المتاحة',
                      style: AppStyles.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${product.quantity} ${product.unit}',
                      style: AppStyles.labelLarge.copyWith(
                        color: isLowStock ? AppColors.error : AppColors.success,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'سعر البيع',
                      style: AppStyles.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ر.س ${product.sellingPrice.toStringAsFixed(2)}',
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

  void _showAddProductDialog(BuildContext context) {
    final nameController = TextEditingController();
    final barcodeController = TextEditingController();
    final costPriceController = TextEditingController();
    final sellingPriceController = TextEditingController();
    final quantityController = TextEditingController();
    final minQuantityController = TextEditingController();
    final unitController = TextEditingController(text: 'قطعة');
    final categoryController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('إضافة صنف جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(label: 'اسم الصنف', controller: nameController),
              const SizedBox(height: 16),
              CustomTextField(label: 'باركود', controller: barcodeController),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'سعر التكلفة',
                controller: costPriceController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'سعر البيع',
                controller: sellingPriceController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'الكمية الحالية',
                controller: quantityController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'الحد الأدنى للكمية',
                controller: minQuantityController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(label: 'الوحدة', controller: unitController),
              const SizedBox(height: 16),
              CustomTextField(label: 'الفئة', controller: categoryController),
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
              final product = Product(
                name: nameController.text,
                barcode: barcodeController.text,
                costPrice: double.tryParse(costPriceController.text) ?? 0,
                sellingPrice: double.tryParse(sellingPriceController.text) ?? 0,
                quantity: int.tryParse(quantityController.text) ?? 0,
                minQuantity: int.tryParse(minQuantityController.text) ?? 0,
                unit: unitController.text,
                category: categoryController.text,
                createdAt: DateTime.now(),
              );
              controller.addProduct(product);
              // يجب إغلاق مربع الحوار بعد الحفظ
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showEditProductDialog(BuildContext context, Product product) {
    final nameController = TextEditingController(text: product.name);
    final barcodeController = TextEditingController(text: product.barcode);
    final costPriceController = TextEditingController(text: product.costPrice.toString());
    final sellingPriceController = TextEditingController(text: product.sellingPrice.toString());
    final quantityController = TextEditingController(text: product.quantity.toString());
    final minQuantityController = TextEditingController(text: product.minQuantity.toString());
    final unitController = TextEditingController(text: product.unit);
    final categoryController = TextEditingController(text: product.category);

    Get.dialog(
      AlertDialog(
        title: const Text('تعديل الصنف'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(label: 'اسم الصنف', controller: nameController),
              const SizedBox(height: 16),
              CustomTextField(label: 'باركود', controller: barcodeController),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'سعر التكلفة',
                controller: costPriceController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'سعر البيع',
                controller: sellingPriceController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'الكمية الحالية',
                controller: quantityController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'الحد الأدنى للكمية',
                controller: minQuantityController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              CustomTextField(label: 'الوحدة', controller: unitController),
              const SizedBox(height: 16),
              CustomTextField(label: 'الفئة', controller: categoryController),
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
              final updatedProduct = product.copyWith(
                name: nameController.text,
                barcode: barcodeController.text,
                costPrice: double.tryParse(costPriceController.text) ?? 0,
                sellingPrice: double.tryParse(sellingPriceController.text) ?? 0,
                quantity: int.tryParse(quantityController.text) ?? 0,
                minQuantity: int.tryParse(minQuantityController.text) ?? 0,
                unit: unitController.text,
                category: categoryController.text,
                updatedAt: DateTime.now(),
              );
              controller.updateProduct(updatedProduct);
              // يجب إغلاق مربع الحوار بعد التحديث
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showProductDetailsDialog(BuildContext context, Product product) {
    Get.dialog(
      AlertDialog(
        title: const Text('تفاصيل الصنف'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('الاسم:', product.name),
              _buildDetailRow('باركود:', product.barcode ?? 'غير محدد'),
              _buildDetailRow('الوحدة:', product.unit),
              _buildDetailRow('الفئة:', product.category ?? 'غير محدد'),
              _buildDetailRow(
                'سعر التكلفة:',
                'ر.س ${product.costPrice.toStringAsFixed(2)}',
              ),
              _buildDetailRow(
                'سعر البيع:',
                'ر.س ${product.sellingPrice.toStringAsFixed(2)}',
              ),
              _buildDetailRow(
                'الكمية المتاحة:',
                '${product.quantity} ${product.unit}',
              ),
              _buildDetailRow(
                'الحد الأدنى:',
                '${product.minQuantity} ${product.unit}',
              ),
              _buildDetailRow(
                'قيمة المخزون (تكلفة):',
                'ر.س ${(product.costPrice * product.quantity).toStringAsFixed(2)}',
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
