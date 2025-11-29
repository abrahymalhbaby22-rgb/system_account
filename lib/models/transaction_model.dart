class Transaction {
  final String id;
  final DateTime date;
  final String description;
  final double debit; // مدين (زيادة في رصيد العميل، نقص في رصيد المورد)
  final double credit; // دائن (نقص في رصيد العميل، زيادة في رصيد المورد)
  final double balance; // الرصيد بعد الحركة
  final String referenceType; // Invoice, Receipt, Payment
  final String referenceId;

  Transaction({
    required this.id,
    required this.date,
    required this.description,
    required this.debit,
    required this.credit,
    required this.balance,
    required this.referenceType,
    required this.referenceId,
  });
}
