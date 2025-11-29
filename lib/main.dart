import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants/app_colors.dart';
import 'services/database_service.dart';
import 'routes/app_routes.dart';
import 'controllers/customer_controller.dart';
import 'controllers/supplier_controller.dart';
import 'controllers/product_controller.dart';
import 'controllers/expense_controller.dart';
import 'controllers/receipt_controller.dart';
import 'controllers/invoice_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تهيئة قاعدة البيانات
  await DatabaseService().initialize();
  
  // تهيئة المتحكمات الأساسية عند بدء التطبيق
  Get.put(CustomerController());
  Get.put(SupplierController());
  Get.put(ProductController());
  Get.put(ExpenseController());
  Get.put(ReceiptController());
  Get.put(InvoiceController());
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'نظام محاسبي متكامل',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.cairoTextTheme(),
        scaffoldBackgroundColor: AppColors.background,
      ),
      initialRoute: AppRoutes.home,
      getPages: AppRoutes.pages,
    );
  }
}
