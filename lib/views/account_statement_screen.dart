import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../controllers/customer_controller.dart';
import '../controllers/supplier_controller.dart';
import '../models/transaction_model.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_card.dart';

class AccountStatementScreen extends StatelessWidget {
  final String accountId;
  final String accountType; // 'customer' or 'supplier'

  const AccountStatementScreen({
    Key? key,
    required this.accountId,
    required this.accountType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isCustomer = accountType == 'customer';
	    final CustomerController customerController = Get.find<CustomerController>();
	    final SupplierController supplierController = Get.find<SupplierController>();
	
	    final accountName = isCustomer
	        ? customerController.getCustomer(accountId)?.name ?? 'عميل غير معروف'
	        : supplierController.getSupplier(accountId)?.name ?? 'مورد غير معروف';
	    final currentBalance = isCustomer
	        ? customerController.getCustomer(accountId)?.currentBalance ?? 0.0
	        : supplierController.getSupplier(accountId)?.currentBalance ?? 0.0;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'كشف حساب: $accountName',
        showBackButton: true,
      ),
      body: FutureBuilder<List<Transaction>>(
	        future: isCustomer
	            ? customerController.getAccountStatement(accountId)
	            : supplierController.getAccountStatement(accountId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('حدث خطأ: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد حركات لهذا الحساب.'));
          }

          final transactions = snapshot.data!;

          return Column(
            children: [
              CustomCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('الرصيد الحالي:', style: AppStyles.headingSmall),
                    Text(
                      '${currentBalance.toStringAsFixed(2)} ر.س',
                      style: AppStyles.headingSmall.copyWith(
                        color: currentBalance >= 0 ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return ListTile(
                      title: Text(transaction.description),
                      subtitle: Text(DateFormat('yyyy-MM-dd').format(transaction.date)),
                      trailing: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'مدين: ${transaction.debit.toStringAsFixed(2)}',
                            style: AppStyles.bodyMedium.copyWith(color: AppColors.primary),
                          ),
                          Text(
                            'دائن: ${transaction.credit.toStringAsFixed(2)}',
                            style: AppStyles.bodyMedium.copyWith(color: AppColors.error),
                          ),
                          Text(
                            'الرصيد: ${transaction.balance.toStringAsFixed(2)}',
                            style: AppStyles.bodyMedium.copyWith(
                              color: transaction.balance >= 0 ? AppColors.success : AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
