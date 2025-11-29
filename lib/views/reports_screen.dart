import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../controllers/invoice_controller.dart';
import '../controllers/expense_controller.dart';
import '../controllers/receipt_controller.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_card.dart';

class ReportsScreen extends StatelessWidget {
  final invoiceController = Get.find<InvoiceController>();
  final expenseController = Get.find<ExpenseController>();
  final receiptController = Get.find<ReceiptController>();

  ReportsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'التقارير والكشوفات',
        showBackButton: true,
      ),
      body: Obx(() {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.appPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ملخص الأداء المالي', style: AppStyles.headingMedium),
              const SizedBox(height: 16),
              _buildFinancialSummary(),
              const SizedBox(height: 24),
              Text('توزيع المصاريف حسب الفئة', style: AppStyles.headingMedium),
              const SizedBox(height: 16),
              _buildExpenseChart(),
              const SizedBox(height: 24),
              Text('كشف الصندوق', style: AppStyles.headingMedium),
              const SizedBox(height: 16),
              _buildCashBoxSummary(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildFinancialSummary() {
    final netProfit = invoiceController.totalSales -
        invoiceController.totalPurchases -
        expenseController.totalExpenses;

    return CustomCard(
      child: Column(
        children: [
          _buildSummaryRow('إجمالي المبيعات', invoiceController.totalSales, AppColors.success),
          _buildSummaryRow('إجمالي المشتريات', invoiceController.totalPurchases, AppColors.error),
          _buildSummaryRow('إجمالي المصاريف', expenseController.totalExpenses, AppColors.error),
          const Divider(height: 20),
          _buildSummaryRow('صافي الربح/الخسارة', netProfit, netProfit >= 0 ? AppColors.primary : AppColors.error, isTotal: true),
          const Divider(height: 20),
          _buildSummaryRow('الذمم المدينة (آجل مبيعات)', invoiceController.totalReceivable, AppColors.warning),
          _buildSummaryRow('الذمم الدائنة (آجل مشتريات)', invoiceController.totalPayable, AppColors.warning),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double value, Color color, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? AppStyles.headingSmall
                : AppStyles.bodyLarge,
          ),
          Text(
            'ر.س ${value.toStringAsFixed(2)}',
            style: isTotal
                ? AppStyles.headingSmall.copyWith(color: color)
                : AppStyles.bodyLarge.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseChart() {
    final expensesMap = expenseController.expensesByCategory;
    if (expensesMap.isEmpty) {
      return CustomCard(
        child: Center(
          child: Text('لا توجد بيانات مصاريف لعرض الرسم البياني', style: AppStyles.bodyMedium),
        ),
      );
    }

    final total = expenseController.totalExpenses;
    final List<PieChartSectionData> sections = [];
    final List<Color> colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.success,
      AppColors.error,
      AppColors.info,
      AppColors.warning,
    ];
    int i = 0;

    expensesMap.forEach((category, amount) {
      final percentage = (amount / total) * 100;
      sections.add(
        PieChartSectionData(
          color: colors[i % colors.length],
          value: amount,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 80,
          titleStyle: AppStyles.bodyMedium.copyWith(color: AppColors.textWhite),
        ),
      );
      i++;
    });

    return CustomCard(
      child: SizedBox(
        height: 300,
        child: Row(
          children: [
            Expanded(
              child: PieChart(
                PieChartData(
                  sections: sections,
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: expensesMap.keys.map((category) {
                  final amount = expensesMap[category]!;
                  final percentage = (amount / total) * 100;
                  final color = colors[expensesMap.keys.toList().indexOf(category) % colors.length];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$category: ر.س ${amount.toStringAsFixed(2)} (${percentage.toStringAsFixed(1)}%)',
                          style: AppStyles.bodySmall,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashBoxSummary() {
    return CustomCard(
      child: Column(
        children: [
          _buildSummaryRow('إجمالي المقبوضات', receiptController.totalReceiptsAmount, AppColors.success),
          _buildSummaryRow('إجمالي المدفوعات', receiptController.totalPaymentsAmount, AppColors.error),
          const Divider(height: 20),
          _buildSummaryRow('رصيد الصندوق الحالي', receiptController.cashBoxBalance, AppColors.primary, isTotal: true),
        ],
      ),
    );
  }
}
