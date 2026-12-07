import 'package:flutter/material.dart';
import '../aji_cash_page.dart';

class TransactionHistory extends StatelessWidget {
  const TransactionHistory({super.key});
  @override
  Widget build(BuildContext context) => const AjiCashPage(title: 'Transaction', selectedIndex: 1);
}
