import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../constants/app_constants.dart';
import '../controllers/invoice_controller.dart';
import '../controllers/customer_controller.dart';
import '../controllers/supplier_controller.dart';
import '../controllers/product_controller.dart';
import '../models/invoice_model.dart';
import '../models/customer_model.dart';
import '../models/supplier_model.dart';
import '../models/product_model.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_field.dart';
import '../services/pdf_service.dart';

class InvoiceFormScreen extends StatefulWidget {
  final Invoice? invoice;

  const InvoiceFormScreen({Key? key, this.invoice}) : super(key: key);

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final InvoiceController invoiceController = Get.find<InvoiceController>();
  final CustomerController customerController = Get.find<CustomerController>();
  final SupplierController supplierController = Get.find<SupplierController>();
  final ProductController productController = Get.find<ProductController>();

  final _formKey = GlobalKey<FormState>();
  late String _invoiceType;
  late TextEditingController _invoiceNumberController;
  Customer? _selectedCustomer;
  Supplier? _selectedSupplier;
  late TextEditingController _invoiceDateController;
  late TextEditingController _dueDateController;
  DateTime _invoiceDate = DateTime.now();
  DateTime? _dueDate;
  late TextEditingController _notesController;
  late String _paymentMethod;
  late String _status;

  @override
  void initState() {
    super.initState();
    _invoiceType = widget.invoice?.type ?? AppConstants.invoiceTypeSales;
    _invoiceNumberController = TextEditingController(text: widget.invoice?.invoiceNumber ?? 'INV-${DateTime.now().millisecondsSinceEpoch}');
    _invoiceDate = widget.invoice?.invoiceDate ?? DateTime.now();
    _invoiceDateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(_invoiceDate));
    _dueDate = widget.invoice?.dueDate;
    _dueDateController = TextEditingController(text: _dueDate != null ? DateFormat('yyyy-MM-dd').format(_dueDate!) : '');
    _notesController = TextEditingController(text: widget.invoice?.notes);
    _paymentMethod = widget.invoice?.paymentMethod ?? AppConstants.paymentMethodCash;
    _status = widget.invoice?.status ?? AppConstants.invoiceStatusPending;

    if (widget.invoice != null) {
      if (widget.invoice!.customerId != null) {
        _selectedCustomer = customerController.getCustomer(widget.invoice!.customerId!);
      }
      if (widget.invoice!.supplierId != null) {
        _selectedSupplier = supplierController.getSupplier(widget.invoice!.supplierId!);
      }
      // يجب التأكد من أن currentItems فارغة قبل التحديث
      invoiceController.currentItems.value = widget.invoice!.items;
    } else {
      invoiceController.currentItems.clear();
    }
  }

  Future<void> _selectDate(BuildContext context, bool isDueDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDueDate ? (_dueDate ?? _invoiceDate) : _invoiceDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isDueDate) {
          _dueDate = picked;
          _dueDateController.text = DateFormat('yyyy-MM-dd').format(_dueDate!);
        } else {
          _invoiceDate = picked;
          _invoiceDateController.text = DateFormat('yyyy-MM-dd').format(_invoiceDate);
        }
      });
    }
  }

	  void _showSharePrintDialog(Invoice invoice) {
	    Get.dialog(
	      AlertDialog(
	        title: const Text('تم حفظ الفاتورة بنجاح'),
	        content: const Text('هل تريد مشاركة الفاتورة أو طباعتها؟'),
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
	          ),
	        ],
	      ),
	    );
	  }
	
	  void _addItem() {
    Product? selectedProduct;
    int quantity = 1;
    double unitPrice = 0;
    double discount = 0;
    double tax = 0;

    Get.dialog(
      AlertDialog(
        title: const Text('إضافة صنف للفاتورة'),
        content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(() => DropdownButtonFormField<Product>(
                    decoration: const InputDecoration(labelText: 'الصنف'),
                    value: selectedProduct,
                    items: productController.products.map((Product product) {
                      return DropdownMenuItem<Product>(
                        value: product,
                        child: Text(product.name),
                      );
                    }).toList(),
                    onChanged: (Product? newValue) {
                      setState(() {
                        selectedProduct = newValue;
                        if (selectedProduct != null) {
                          unitPrice = _invoiceType == AppConstants.invoiceTypeSales
                              ? selectedProduct!.sellingPrice
                              : selectedProduct!.costPrice;
                        }
                      });
                    },
                  )),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'الكمية',
                    keyboardType: TextInputType.number,
                    onChanged: (value) => quantity = int.tryParse(value) ?? 1,
                    controller: TextEditingController(text: quantity.toString()),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'سعر الوحدة',
                    keyboardType: TextInputType.number,
                    onChanged: (value) => unitPrice = double.tryParse(value) ?? 0,
                    controller: TextEditingController(text: unitPrice.toStringAsFixed(2)),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'الخصم',
                    keyboardType: TextInputType.number,
                    onChanged: (value) => discount = double.tryParse(value) ?? 0,
                    controller: TextEditingController(text: discount.toStringAsFixed(2)),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'الضريبة',
                    keyboardType: TextInputType.number,
                    onChanged: (value) => tax = double.tryParse(value) ?? 0,
                    controller: TextEditingController(text: tax.toStringAsFixed(2)),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
	          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
          CustomButton(
            label: 'إضافة',
            width: 100,
	            onPressed: () {
	              if (selectedProduct != null && quantity > 0) {
	                final item = InvoiceItem(
	                  productId: selectedProduct!.id!,
	                  productName: selectedProduct!.name,
	                  unitPrice: unitPrice,
	                  quantity: quantity,
	                  discount: discount,
	                  tax: tax,
	                );
	                invoiceController.addInvoiceItem(item);
	                Navigator.of(context).pop(); // إغلاق الواجهة المنبثقة بعد الإضافة
	              } else {
	                // لا نغلق الواجهة المنبثقة عند الخطأ، فقط نظهر SnackBar
	                Get.snackbar('خطأ', 'الرجاء اختيار صنف وتحديد كمية صحيحة');
	              }
	            },
          ),
        ],
      ),
    );
  }

	  Future<void> _saveInvoice() async {
    if (!_formKey.currentState!.validate()) return;
    if (invoiceController.currentItems.isEmpty) {
      Get.snackbar('خطأ', 'الرجاء إضافة أصناف للفاتورة');
      return;
    }

    final subtotal = invoiceController.currentSubtotal;
    final totalDiscount = invoiceController.currentItems.fold(0.0, (sum, item) => sum + item.discount);
    final totalTax = invoiceController.currentTotalTax;
    final total = invoiceController.currentTotal;

    final newInvoice = Invoice(
      id: widget.invoice?.id,
      invoiceNumber: _invoiceNumberController.text,
      type: _invoiceType,
      customerId: _invoiceType == AppConstants.invoiceTypeSales ? _selectedCustomer?.id : null,
      supplierId: _invoiceType == AppConstants.invoiceTypePurchase ? _selectedSupplier?.id : null,
      customerName: _invoiceType == AppConstants.invoiceTypeSales ? _selectedCustomer?.name : null,
      supplierName: _invoiceType == AppConstants.invoiceTypePurchase ? _selectedSupplier?.name : null,
      items: invoiceController.currentItems.toList(),
      subtotal: subtotal,
      totalDiscount: totalDiscount,
      totalTax: totalTax,
      total: total,
      paymentMethod: _paymentMethod,
      status: _status,
      paidAmount: _status == AppConstants.invoiceStatusPaid ? total : 0, // تبسيط للدفع النقدي
      invoiceDate: _invoiceDate,
      dueDate: _dueDate,
      notes: _notesController.text,
      createdAt: widget.invoice?.createdAt ?? DateTime.now(),
      updatedAt: widget.invoice != null ? DateTime.now() : null,
    );

	    String? savedInvoiceId;
	    if (widget.invoice == null) {
	      savedInvoiceId = await invoiceController.addInvoice(newInvoice);
	      Get.snackbar('نجاح', 'تم حفظ الفاتورة بنجاح', backgroundColor: AppColors.primary, colorText: AppColors.textWhite);
	    } else {
	      await invoiceController.updateInvoice(newInvoice);
	      savedInvoiceId = widget.invoice!.id;
	      Get.snackbar('نجاح', 'تم تحديث الفاتورة بنجاح', backgroundColor: AppColors.primary, colorText: AppColors.textWhite);
	    }
	
	    if (savedInvoiceId != null) {
	      // إغلاق شاشة إضافة الفاتورة
	      // نستخدم Get.until للتأكد من إغلاق كل شيء حتى الشاشة الرئيسية للفواتير
	      Get.until((route) => Get.currentRoute == '/invoices' || Get.currentRoute == '/');
	      // عرض خيارات المشاركة/الطباعة
	      _showSharePrintDialog(newInvoice.copyWith(id: savedInvoiceId));
	    } else {
	      Get.snackbar('خطأ', 'فشل حفظ الفاتورة', backgroundColor: AppColors.error, colorText: AppColors.textWhite);
	    }
	  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: widget.invoice == null ? 'إنشاء فاتورة جديدة' : 'تعديل فاتورة',
        showBackButton: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.appPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // نوع الفاتورة
              _buildInvoiceTypeSelector(),
              const SizedBox(height: 24),

              // معلومات الفاتورة الأساسية
              _buildBasicInfo(),
              const SizedBox(height: 24),

              // معلومات الطرف الآخر (عميل/مورد)
              _buildPartySelector(),
              const SizedBox(height: 24),

              // الأصناف
              _buildItemsSection(),
              const SizedBox(height: 24),

              // الملخص المالي
              _buildSummary(),
              const SizedBox(height: 24),

              // زر الحفظ
              CustomButton(
                label: widget.invoice == null ? 'حفظ الفاتورة' : 'تحديث الفاتورة',
                onPressed: _saveInvoice,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInvoiceTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            label: 'فاتورة مبيعات',
            onPressed: () => setState(() => _invoiceType = AppConstants.invoiceTypeSales),
            isOutlined: _invoiceType != AppConstants.invoiceTypeSales,
            backgroundColor: _invoiceType == AppConstants.invoiceTypeSales ? AppColors.primary : AppColors.surface,
            textColor: _invoiceType == AppConstants.invoiceTypeSales ? AppColors.textWhite : AppColors.primary,
            height: 48,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: CustomButton(
            label: 'فاتورة مشتريات',
            onPressed: () => setState(() => _invoiceType = AppConstants.invoiceTypePurchase),
            isOutlined: _invoiceType != AppConstants.invoiceTypePurchase,
            backgroundColor: _invoiceType == AppConstants.invoiceTypePurchase ? AppColors.primary : AppColors.surface,
            textColor: _invoiceType == AppConstants.invoiceTypePurchase ? AppColors.textWhite : AppColors.primary,
            height: 48,
          ),
        ),
      ],
    );
  }

  Widget _buildBasicInfo() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('معلومات الفاتورة', style: AppStyles.headingSmall),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'رقم الفاتورة',
            controller: _invoiceNumberController,
            readOnly: true,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'تاريخ الفاتورة',
                  controller: _invoiceDateController,
                  readOnly: true,
                  suffixIcon: Icons.calendar_today,
                  onSuffixIconPressed: () => _selectDate(context, false),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'تاريخ الاستحقاق',
                  controller: _dueDateController,
                  readOnly: true,
                  suffixIcon: Icons.calendar_today,
                  onSuffixIconPressed: () => _selectDate(context, true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'ملاحظات',
            controller: _notesController,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildPartySelector() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _invoiceType == AppConstants.invoiceTypeSales ? 'العميل' : 'المورد',
            style: AppStyles.headingSmall,
          ),
          const SizedBox(height: 16),
          if (_invoiceType == AppConstants.invoiceTypeSales)
            Obx(() => DropdownButtonFormField<Customer>(
              decoration: const InputDecoration(labelText: 'اختر العميل'),
              value: _selectedCustomer,
              items: customerController.customers.map((Customer customer) {
                return DropdownMenuItem<Customer>(
                  value: customer,
                  child: Text(customer.name),
                );
              }).toList(),
              onChanged: (Customer? newValue) {
                setState(() {
                  _selectedCustomer = newValue;
                });
              },
            ))
          else
            Obx(() => DropdownButtonFormField<Supplier>(
              decoration: const InputDecoration(labelText: 'اختر المورد'),
              value: _selectedSupplier,
              items: supplierController.suppliers.map((Supplier supplier) {
                return DropdownMenuItem<Supplier>(
                  value: supplier,
                  child: Text(supplier.name),
                );
              }).toList(),
              onChanged: (Supplier? newValue) {
                setState(() {
                  _selectedSupplier = newValue;
                });
              },
            )),
        ],
      ),
    );
  }

  Widget _buildItemsSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('الأصناف', style: AppStyles.headingSmall),
              CustomButton(
                label: 'إضافة صنف',
                onPressed: _addItem,
                width: 120,
                height: 40,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (invoiceController.currentItems.isEmpty) {
              return Center(
                child: Text(
                  'لم يتم إضافة أي أصناف بعد',
                  style: AppStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: invoiceController.currentItems.length,
              itemBuilder: (context, index) {
                final item = invoiceController.currentItems[index];
                return ListTile(
                  title: Text(item.productName),
                  subtitle: Text('${item.quantity} x ${item.unitPrice.toStringAsFixed(2)}'),
                  trailing: Text('ر.س ${item.total.toStringAsFixed(2)}'),
                  onLongPress: () => invoiceController.removeInvoiceItem(index),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Obx(() {
      return CustomCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الملخص المالي', style: AppStyles.headingSmall),
            const SizedBox(height: 16),
            _buildSummaryRow('المجموع الفرعي:', invoiceController.currentSubtotal),
            _buildSummaryRow('إجمالي الخصم:', invoiceController.currentItems.fold(0.0, (sum, item) => sum + item.discount), isNegative: true),
            _buildSummaryRow('إجمالي الضريبة:', invoiceController.currentTotalTax),
            const Divider(),
            _buildSummaryRow('الإجمالي الكلي:', invoiceController.currentTotal, isTotal: true),
            const SizedBox(height: 16),
            _buildPaymentStatusSelector(),
          ],
        ),
      );
    });
  }

  Widget _buildSummaryRow(String label, double value, {bool isNegative = false, bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: isTotal ? AppStyles.labelLarge : AppStyles.bodyMedium),
          Text(
            'ر.س ${isNegative ? '- ' : ''}${value.abs().toStringAsFixed(2)}',
            style: isTotal
                ? AppStyles.headingSmall.copyWith(color: AppColors.primary)
                : AppStyles.bodyMedium.copyWith(
                    color: isNegative ? AppColors.error : AppColors.textPrimary,
                  ),
          ),
        ],
      ),
    );
  }

	  Widget _buildPaymentStatusSelector() {
	    return Column(
	      crossAxisAlignment: CrossAxisAlignment.start,
	      children: [
	        // تم إزالة حقل حالة الدفع بناءً على طلب المستخدم
	        Text('طريقة الدفع', style: AppStyles.labelLarge),
	        const SizedBox(height: 8),
	        DropdownButtonFormField<String>(
	          decoration: const InputDecoration(labelText: 'طريقة الدفع'),
	          value: _paymentMethod,
	          items: [
	            AppConstants.paymentMethodCash,
	            AppConstants.paymentMethodCredit,
	          ].map((String method) {
	            return DropdownMenuItem<String>(
	              value: method,
	              child: Text(method == AppConstants.paymentMethodCash ? 'نقداً' : 'آجل'),
	            );
	          }).toList(),
	          onChanged: (String? newValue) {
	            setState(() {
	              _paymentMethod = newValue!;
	            });
	          },
	        ),
	      ],
	    );
	  }
}
