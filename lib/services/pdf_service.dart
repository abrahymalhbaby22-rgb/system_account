import 'dart:io';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/invoice_model.dart';
import '../constants/app_colors.dart';

class PDFService {
	  // دالة لإنشاء ملف PDF وحفظه أو فتحه للطباعة
	  Future<String?> generateInvoicePdf(Invoice invoice, {bool openFile = false}) async {
	    // يجب التأكد من وجود الخطوط
	    // يجب التأكد من وجود الخطوط
	    final fontData = await rootBundle.load("assets/fonts/Cairo-Regular.ttf");
	    final ttf = pw.Font.ttf(fontData);
	    final fontBoldData = await rootBundle.load("assets/fonts/Cairo-Bold.ttf");
	    final ttfBold = pw.Font.ttf(fontBoldData);
	
	    final pdf = pw.Document();
	
	    pdf.addPage(
	      pw.Page(
	        pageFormat: PdfPageFormat.a4,
	        build: (pw.Context context) {
	          return pw.Directionality(
	            textDirection: pw.TextDirection.rtl,
	            child: pw.Column(
	              crossAxisAlignment: pw.CrossAxisAlignment.start,
	              children: [
	                // رأس الفاتورة
	                _buildHeader(invoice, ttfBold, ttf),
	                pw.SizedBox(height: 20),
	
	                // معلومات العميل/المورد
	                _buildPartyInfo(invoice, ttfBold, ttf),
	                pw.SizedBox(height: 20),
	
	                // جدول الأصناف
	                _buildItemsTable(invoice, ttfBold, ttf),
	                pw.SizedBox(height: 20),
	
	                // الملخص المالي
	                _buildSummary(invoice, ttfBold, ttf),
	                pw.SizedBox(height: 30),
	
	                // الملاحظات والتوقيع
	                _buildFooter(invoice, ttf),
	              ],
	            ),
	          );
	        },
	      ),
	    );
	
	    // حفظ الملف
	    final output = await getTemporaryDirectory();
	    final fileName = "invoice_${invoice.invoiceNumber}.pdf";
	    final file = File("${output.path}/$fileName");
	    await file.writeAsBytes(await pdf.save());
	
	    if (openFile) {
	      // لغرض الطباعة، سنقوم بفتح الملف
	      await Printing.layoutPdf(
	        onLayout: (PdfPageFormat format) async => pdf.save(),
	        name: 'فاتورة رقم ${invoice.invoiceNumber}',
	      );
	    }
	
	    return file.path;
	  }
	
	  // دالة للمشاركة
	  Future<void> shareInvoice(Invoice invoice) async {
	    final pdfPath = await generateInvoicePdf(invoice);
	    if (pdfPath != null) {
	      await Share.shareXFiles([XFile(pdfPath)], text: 'فاتورة رقم ${invoice.invoiceNumber}');
	    } else {
	      Get.snackbar('خطأ', 'فشل إنشاء ملف PDF للمشاركة');
	    }
	  }
	


	  pw.Widget _buildHeader(Invoice invoice, pw.Font ttfBold, pw.Font ttf) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              invoice.type == 'sales' ? 'فاتورة مبيعات' : 'فاتورة مشتريات',
              style: pw.TextStyle(
                font: ttfBold,
                fontSize: 24,
                color: PdfColor.fromInt(AppColors.primary.value),
              ),
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              'رقم الفاتورة: ${invoice.invoiceNumber}',
              style: pw.TextStyle(font: ttf, fontSize: 14),
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'تاريخ الفاتورة: ${DateFormat('yyyy-MM-dd').format(invoice.invoiceDate)}',
              style: pw.TextStyle(font: ttf, fontSize: 12),
            ),
            if (invoice.dueDate != null)
              pw.Text(
                'تاريخ الاستحقاق: ${DateFormat('yyyy-MM-dd').format(invoice.dueDate!)}',
                style: pw.TextStyle(font: ttf, fontSize: 12),
              ),
          ],
        ),
      ],
    );
  }

	  pw.Widget _buildPartyInfo(Invoice invoice, pw.Font ttfBold, pw.Font ttf) {
    final isSales = invoice.type == 'sales';
    final title = isSales ? 'معلومات العميل' : 'معلومات المورد';
    final name = isSales ? invoice.customerName : invoice.supplierName;
    // يمكن إضافة المزيد من التفاصيل هنا (هاتف، عنوان، إلخ) إذا كانت متوفرة في نموذج الفاتورة

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColor.fromInt(AppColors.border.value)),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(font: ttfBold, fontSize: 16),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            'الاسم: ${name ?? 'غير محدد'}',
            style: pw.TextStyle(font: ttf, fontSize: 12),
          ),
        ],
      ),
    );
  }

	  pw.Widget _buildItemsTable(Invoice invoice, pw.Font ttfBold, pw.Font ttf) {
    const tableHeaders = [
      'الصنف',
      'الكمية',
      'سعر الوحدة',
      'الخصم',
      'الضريبة',
      'الإجمالي',
    ];

    final tableData = invoice.items.map((item) {
      return [
        item.productName,
        item.quantity.toString(),
        item.unitPrice.toStringAsFixed(2),
        item.discount.toStringAsFixed(2),
        item.tax.toStringAsFixed(2),
        item.total.toStringAsFixed(2),
      ];
    }).toList();

    return pw.Table.fromTextArray(
      headers: tableHeaders,
      data: tableData,
      border: pw.TableBorder.all(color: PdfColor.fromInt(AppColors.border.value)),
      headerStyle: pw.TextStyle(font: ttfBold, fontSize: 10, color: PdfColor.fromInt(AppColors.textWhite.value)),
      headerDecoration: pw.BoxDecoration(color: PdfColor.fromInt(AppColors.primary.value)),
      cellStyle: pw.TextStyle(font: ttf, fontSize: 10),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1.5),
        2: const pw.FlexColumnWidth(1.5),
        3: const pw.FlexColumnWidth(1.5),
        4: const pw.FlexColumnWidth(1.5),
        5: const pw.FlexColumnWidth(2),
      },
      cellAlignment: pw.Alignment.center,
      headerAlignment: pw.Alignment.center,
    );
  }

	  pw.Widget _buildSummary(Invoice invoice, pw.Font ttfBold, pw.Font ttf) {
    return pw.Align(
      alignment: pw.Alignment.centerLeft,
      child: pw.SizedBox(
        width: 250,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildSummaryRow('المجموع الفرعي:', invoice.subtotal, ttf),
            _buildSummaryRow('إجمالي الخصم:', invoice.totalDiscount, ttf, isNegative: true),
            _buildSummaryRow('إجمالي الضريبة:', invoice.totalTax, ttf),
            pw.Divider(),
            _buildSummaryRow('الإجمالي الكلي:', invoice.total, ttfBold, isTotal: true),
            pw.SizedBox(height: 10),
            _buildSummaryRow('المبلغ المدفوع:', invoice.paidAmount, ttf),
            _buildSummaryRow('المبلغ المتبقي:', invoice.remainingAmount, ttfBold, isRemaining: true),
          ],
        ),
      ),
    );
  }

	  pw.Widget _buildSummaryRow(String label, double value, pw.Font font, {bool isNegative = false, bool isTotal = false, bool isRemaining = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(font: font, fontSize: isTotal ? 14 : 12),
          ),
          pw.Text(
            'ر.س ${isNegative ? '- ' : ''}${value.abs().toStringAsFixed(2)}',
            style: pw.TextStyle(
              font: font,
              fontSize: isTotal ? 14 : 12,
              color: isRemaining && value > 0 ? PdfColor.fromInt(AppColors.error.value) : PdfColor.fromInt(AppColors.textPrimary.value),
            ),
          ),
        ],
      ),
    );
  }

	  pw.Widget _buildFooter(Invoice invoice, pw.Font ttf) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (invoice.notes != null && invoice.notes!.isNotEmpty)
          pw.Text(
            'ملاحظات: ${invoice.notes}',
            style: pw.TextStyle(font: ttf, fontSize: 10),
          ),
        pw.SizedBox(height: 20),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'توقيع المستلم:',
              style: pw.TextStyle(font: ttf, fontSize: 12),
            ),
            pw.Text(
              'توقيع المحاسب:',
              style: pw.TextStyle(font: ttf, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }
}
