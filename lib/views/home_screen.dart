import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../controllers/customer_controller.dart';
import '../controllers/product_controller.dart';
import '../controllers/invoice_controller.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';

class HomeScreen extends StatelessWidget {
  final customerController = Get.put(CustomerController());
  final productController = Get.put(ProductController());
  final invoiceController = Get.put(InvoiceController());

  HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.appPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رأس الترحيب
              _buildWelcomeHeader(),
              const SizedBox(height: 24),

              // البطاقات الإحصائية الرئيسية
              _buildStatisticsCards(),
              const SizedBox(height: 24),

              // الخيارات السريعة
              _buildQuickActions(),
              const SizedBox(height: 24),

              // الفواتير الأخيرة
              _buildRecentInvoices(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'مرحباً بك في نظامك المحاسبي',
          style: AppStyles.headingLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'إدارة شاملة لعملك التجاري',
          style: AppStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticsCards() {
    return Obx(() {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          _buildStatCard(
            title: 'إجمالي العملاء',
            value: customerController.customers.length.toString(),
            icon: Icons.people,
            color: AppColors.primary,
          ),
          _buildStatCard(
            title: 'إجمالي المنتجات',
            value: productController.products.length.toString(),
            icon: Icons.inventory_2,
            color: AppColors.success,
          ),
          _buildStatCard(
            title: 'إجمالي المبيعات',
            value: 'ر.س ${invoiceController.totalSales.toStringAsFixed(0)}',
            icon: Icons.trending_up,
            color: AppColors.accent,
          ),
          _buildStatCard(
            title: 'إجمالي المشتريات',
            value: 'ر.س ${invoiceController.totalPurchases.toStringAsFixed(0)}',
            icon: Icons.shopping_cart,
            color: AppColors.warning,
          ),
        ],
      );
    });
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return CustomCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: AppStyles.radiusLarge,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppStyles.labelMedium,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: AppStyles.headingSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الإجراءات السريعة',
          style: AppStyles.headingSmall,
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
              _buildActionButton(
              title: 'إضافة فاتورة',
              icon: Icons.receipt,
              onTap: () => Get.toNamed('/invoice'),
            ),
            _buildActionButton(
              title: 'عرض الفواتير',
              icon: Icons.list_alt,
              onTap: () => Get.toNamed('/invoices'),
            ),
              _buildActionButton(
              title: 'إدارة العملاء',
              icon: Icons.person_add,
              onTap: () => Get.toNamed('/customers'),
            ),
            _buildActionButton(
              title: 'إدارة الموردين',
              icon: Icons.local_shipping,
              onTap: () => Get.toNamed('/suppliers'),
            ),
            _buildActionButton(
              title: 'إدارة المنتجات',
              icon: Icons.add_box,
              onTap: () => Get.toNamed('/products'),
            ),
            _buildActionButton(
              title: 'إدارة المصاريف',
              icon: Icons.money_off,
              onTap: () => Get.toNamed('/expenses'),
            ),
            _buildActionButton(
              title: 'سندات القبض والصرف',
              icon: Icons.account_balance_wallet,
              onTap: () => Get.toNamed('/receipts'),
            ),
            _buildActionButton(
              title: 'التقارير',
              icon: Icons.assessment,
              onTap: () => Get.toNamed('/reports'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomCard(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: AppStyles.radiusLarge,
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppStyles.labelLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentInvoices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'الفواتير الأخيرة',
              style: AppStyles.headingSmall,
            ),
            GestureDetector(
              onTap: () => Get.toNamed('/invoices'),
              child: Text(
                'عرض الكل',
                style: AppStyles.labelMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (invoiceController.invoices.isEmpty) {
            return CustomCard(
              child: Center(
                child: Text(
                  'لا توجد فواتير',
                  style: AppStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount:
                invoiceController.invoices.length > 3 ? 3 : invoiceController.invoices.length,
            itemBuilder: (context, index) {
              final invoice = invoiceController.invoices[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CustomCard(
                  child: Row(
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
                              invoice.customerName ?? invoice.supplierName ?? 'بدون اسم',
                              style: AppStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'ر.س ${invoice.total.toStringAsFixed(2)}',
                            style: AppStyles.labelLarge,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: invoice.isPaid
                                  ? AppColors.success.withOpacity(0.1)
                                  : AppColors.warning.withOpacity(0.1),
                              borderRadius: AppStyles.radiusSmall,
                            ),
                            child: Text(
                              invoice.isPaid ? 'مدفوعة' : 'معلقة',
                              style: AppStyles.labelSmall.copyWith(
                                color: invoice.isPaid
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ],
    );
  }
}
