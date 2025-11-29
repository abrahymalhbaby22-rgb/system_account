import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../models/invoice_model.dart';
import '../services/pdf_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';

class InvoiceDetailsScreen extends StatelessWidget {
  final Invoice invoice;

  const InvoiceDetailsScreen({Key? key, required this.invoice}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'تفاصيل فاتورة #${invoice.invoiceNumber}',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.appPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildPartyInfo(),
            const SizedBox(height: 20),
            _buildItemsTable(),
            const SizedBox(height: 20),
            _buildSummary(),
            const SizedBox(height: 20),
            _buildBalanceInfo(),
            const SizedBox(height: 30),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final isSales = invoice.type == AppConstants.invoiceTypeSales;
    final typeText = isSales ? 'فاتورة مبيعات' : 'فاتورة مشتريات';
    
    Color statusColor;
    String statusText;

    switch (invoice.status) {
      case AppConstants.invoiceStatusPaid:
        statusColor = AppColors.success;
        statusText = 'مدفوعة';
        break;
      case AppConstants.invoiceStatusPending:
        statusColor = AppColors.error;
        statusText = 'آجل';
        break;
      default:
        statusColor = AppColors.textSecondary;
        statusText = 'ملغاة';
    }

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(typeText, style: AppStyles.headingMedium),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('رقم الفاتورة: ${invoice.invoiceNumber}', style: AppStyles.bodyMedium),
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
          const SizedBox(height: 8),
          Text('التاريخ: ${DateFormat('yyyy-MM-dd').format(invoice.invoiceDate)}', style: AppStyles.bodyMedium),
          if (invoice.dueDate != null)
            Text('تاريخ الاستحقاق: ${DateFormat('yyyy-MM-dd').format(invoice.dueDate!)}', style: AppStyles.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildPartyInfo() {
    final isSales = invoice.type == AppConstants.invoiceTypeSales;
    final partyName = isSales ? invoice.customerName : invoice.supplierName;
    final partyLabel = isSales ? 'العميل' : 'المورد';

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('معلومات $partyLabel', style: AppStyles.headingSmall),
          const SizedBox(height: 10),
          Text('الاسم: ${partyName ?? 'غير محدد'}', style: AppStyles.bodyMedium),
          // يمكن إضافة تفاصيل أخرى للعميل/المورد هنا
        ],
      ),
    );
  }

  Widget _buildItemsTable() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الأصناف', style: AppStyles.headingSmall),
          const SizedBox(height: 10),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(3),
              1: FlexColumnWidth(1.5),
              2: FlexColumnWidth(1.5),
              3: FlexColumnWidth(2),
            },
            border: TableBorder.all(color: AppColors.border),
            children: [
              TableRow(
                decoration: BoxDecoration(color: AppColors.surface),
                children:  [
                  _buildTableCell('الصنف', isHeader: true),
                  _buildTableCell('الكمية', isHeader: true),
                  _buildTableCell('سعر الوحدة', isHeader: true),
                  _buildTableCell('الإجمالي', isHeader: true),
                ],
              ),
              ...invoice.items.map((item) {
                return TableRow(
                  children: [
                    _buildTableCell(item.productName),
                    _buildTableCell(item.quantity.toString()),
                    _buildTableCell(item.unitPrice.toStringAsFixed(2)),
                    _buildTableCell(item.total.toStringAsFixed(2)),
                  ],
                );
              }).toList(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return CustomCard(
      child: Column(
        children: [
          _buildSummaryRow('المجموع الفرعي:', invoice.subtotal),
          _buildSummaryRow('الخصم:', invoice.totalDiscount, isNegative: true),
          _buildSummaryRow('الضريبة:', invoice.totalTax),
          const Divider(),
          _buildSummaryRow('الإجمالي الكلي:', invoice.total, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildBalanceInfo() {
    if (invoice.paymentMethod == AppConstants.paymentMethodCredit) {
      return CustomCard(
        child: Column(
          children: [
            _buildSummaryRow('المبلغ المدفوع:', invoice.paidAmount),
            _buildSummaryRow('الرصيد المتبقي:', invoice.remainingAmount, isTotal: true, isNegative: invoice.remainingAmount > 0),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false, bool isNegative = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal ? AppStyles.headingSmall : AppStyles.bodyMedium,
          ),
          Text(
            'ر.س ${amount.toStringAsFixed(2)}',
            style: isTotal
                ? AppStyles.headingSmall.copyWith(color: isNegative ? AppColors.error : AppColors.primary)
                : AppStyles.bodyMedium.copyWith(color: isNegative ? AppColors.error : AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  static Widget _buildTableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: isHeader
            ? AppStyles.labelLarge.copyWith(color: AppColors.textPrimary)
            : AppStyles.bodyMedium,
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        CustomButton(
          label: 'مشاركة (PDF)',
          icon: Icons.share,
	          onPressed: () async {
	            await PDFService().shareInvoice(invoice);
	          },
          width: 150,
        ),
        CustomButton(
          label: 'طباعة',
          icon: Icons.print,
          onPressed: () {
            // منطق الطباعة (يمكن أن يكون مجرد فتح ملف PDF في متصفح الطباعة)
            Get.snackbar('تنبيه', 'سيتم فتح نافذة الطباعة لملف PDF');
            PDFService().generateInvoicePdf(invoice, openFile: true);
          },
          width: 150,
        ),
        CustomButton(
          label: 'إلغاء',
          icon: Icons.close,
          onPressed: () => Get.back(),
          width: 150,
          isOutlined: true,
        ),
      ],
    );
  }
}
