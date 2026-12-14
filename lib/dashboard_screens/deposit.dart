// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class Deposit extends StatefulWidget {
  const Deposit({super.key});

  @override
  State<Deposit> createState() => _DepositState();
}

class _DepositState extends State<Deposit> {
  final _formKey = GlobalKey<FormState>();
  final _accountIdController = TextEditingController();
  final _amountController = TextEditingController();
  final _accountHandler = AccountHandler();
  bool _processing = false;

  String? _validateAmount(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter a deposit amount.';
    final amount = double.tryParse(text);
    if (amount == null || !amount.isFinite || amount <= 0) {
      return 'Enter an amount greater than 0.';
    }
    final balance = _accountHandler.accountBalance;
    if (!balance.isFinite || balance < 0 || !(balance + amount).isFinite) {
      return 'The resulting balance must be finite.';
    }
    return null;
  }

  Future<void> _reviewDeposit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final accountId = _accountIdController.text.trim();
    final amount = double.parse(_amountController.text.trim());
    final balance = _accountHandler.accountBalance;
    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            scrollable: true,
            backgroundColor: Colors.blueGrey.shade900,
            title: Text(
              'Review kiosk payment',
              style: TextStyle(
                color: Colors.blueGrey.shade100,
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.bold,
                fontSize: 20.sp,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PreviewDetail('AjiCash account ID', accountId),
                SizedBox(height: 10.h),
                PreviewDetail('Cash to pay', '\$${amount.toStringAsFixed(2)}'),
                SizedBox(height: 10.h),
                PreviewDetail(
                  'Balance after payment',
                  '\$${(balance + amount).toStringAsFixed(2)}',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: Colors.blueGrey.shade200,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => _confirmDeposit(dialogContext, amount),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey.shade300,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Confirm cash payment'),
              ),
            ],
          ),
    );
    _processing = false;
  }

  void _confirmDeposit(BuildContext dialogContext, double amount) {
    if (_processing) return;
    _processing = true;
    final balance = _accountHandler.accountBalance;
    final newBalance = balance + amount;
    if (!amount.isFinite ||
        amount <= 0 ||
        !balance.isFinite ||
        balance < 0 ||
        !newBalance.isFinite) {
      Navigator.pop(dialogContext);
      _formKey.currentState?.validate();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Unable to deposit this amount.')),
        );
      return;
    }
    _accountHandler.updateAccountBalance(newBalance);
    _accountHandler.transactionHistory(
      'Deposited \$${amount.toStringAsFixed(2)}',
    );
    Navigator.pop(dialogContext);
    _amountController.clear();
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Cash payment confirmed. Wallet balance updated.'),
        ),
      );
  }

  @override
  void dispose() {
    _accountIdController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AjiCashPage(
      bottomAction: ReviewButton(
        label: 'Review cash payment',
        onPressed: _reviewDeposit,
      ),
      title: 'Deposit',
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.r),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 520.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Convenience-store cash-in',
                      style: TextStyle(
                        color: Colors.blueGrey.shade100,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.bold,
                        fontSize: 24.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Go to a convenience store with a payment kiosk. On the kiosk, '
                      'choose AjiCash cash-in, enter your account ID and amount, '
                      'then pay in cash and keep your receipt.',
                      style: TextStyle(
                        color: Colors.blueGrey.shade400,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Container(
                      padding: EdgeInsets.all(15.r),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.shade500,
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your AjiCash Balance:',
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 16.sp,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '\$${_accountHandler.accountBalance.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 34.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'Your AjiCash account ID: ${_accountHandler.accountId}',
                      style: TextStyle(
                        color: Colors.blueGrey.shade200,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Container(
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.shade800.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: Colors.blueGrey.shade700,
                          width: 1.w,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _accountIdController,
                            textInputAction: TextInputAction.next,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: InputDecoration(
                              labelText: 'AjiCash account ID',
                              labelStyle: TextStyle(
                                color: Colors.blueGrey.shade200,
                              ),
                              prefixIcon: Icon(
                                Icons.badge_outlined,
                                color: Colors.blueGrey.shade300,
                              ),
                              filled: true,
                              fillColor: Colors.blueGrey.shade900,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            validator:
                                (value) =>
                                    value?.trim() == _accountHandler.accountId
                                        ? null
                                        : 'Enter the AjiCash account ID shown above.',
                          ),
                          SizedBox(height: 16.h),
                          TextFormField(
                            controller: _amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: _validateAmount,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: InputDecoration(
                              hintText: '0.00',
                              hintStyle: TextStyle(
                                color: Colors.blueGrey.shade500,
                                fontSize: 14.sp,
                              ),
                              prefixText: '\$ ',
                              labelText: 'Cash-in amount',
                              labelStyle: TextStyle(
                                color: Colors.blueGrey.shade200,
                                fontFamily: 'Montserrat',
                                fontSize: 14.sp,
                              ),
                              prefixIcon: Icon(
                                Icons.payments_outlined,
                                color: Colors.blueGrey.shade300,
                              ),
                              filled: true,
                              fillColor: Colors.blueGrey.shade900,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: BorderSide(
                                  color: Colors.blueGrey.shade700,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: BorderSide(
                                  color: Colors.blueGrey.shade700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
