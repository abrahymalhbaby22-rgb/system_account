import 'package:get/get.dart';
import '../models/invoice_model.dart';
import '../views/account_statement_screen.dart';
import '../views/expenses_screen.dart';
import '../views/home_screen.dart';
import '../views/customers_screen.dart';
import '../views/invoice_details_screen.dart';
import '../views/invoice_form_screen.dart';
import '../views/invoices_screen.dart';
import '../views/products_screen.dart';
import '../views/receipts_screen.dart';
import '../views/reports_screen.dart';
import '../views/suppliers_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String customers = '/customers';
  static const String suppliers = '/suppliers';
  static const String products = '/products';
  static const String invoices = '/invoices';
  static const String invoice = '/invoice';
  static const String receipts = '/receipts';
  static const String expenses = '/expenses';
	  static const String reports = '/reports';
	  static const String accountStatement = '/account-statement';
	  static const String invoiceDetails = '/invoice-details';

  static List<GetPage> pages = [
    GetPage(
      name: home,
      page: () => HomeScreen(),
    ),
    GetPage(
      name: customers,
      page: () => CustomersScreen(),
    ),
    GetPage(
      name: suppliers,
      page: () => SuppliersScreen(),
    ),
    GetPage(
      name: products,
      page: () => ProductsScreen(),
    ),
    GetPage(
      name: expenses,
      page: () => ExpensesScreen(),
    ),
    GetPage(
      name: invoices,
      page: () => InvoicesScreen(),
    ),
    GetPage(
      name: invoice,
      page: () => InvoiceFormScreen(),
    ),
	    GetPage(
	      name: receipts,
	      page: () => ReceiptsScreen(),
	    ),
	    GetPage(
	      name: invoiceDetails,
	      page: () => InvoiceDetailsScreen(
	        invoice: Get.arguments as Invoice,
	      ),
	    ),
	    GetPage(
	      name: reports,
	      page: () => ReportsScreen(),
	    ),
    GetPage(
      name: accountStatement,
      page: () => const AccountStatementScreen(accountId: '', accountType: '',),
    ),
    GetPage(
      name: suppliers,
      page: () => SuppliersScreen(),
    ),
    GetPage(
      name: products,
      page: () => ProductsScreen(),
    ),
    GetPage(
      name: expenses,
      page: () => ExpensesScreen(),
    ),
    // سيتم إضافة الصفحات الأخرى لاحقاً
  ];
}
