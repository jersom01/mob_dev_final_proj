import 'dart:math';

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
  final _amountController = TextEditingController();
  final _accountHandler = AccountHandler();

  String _method = 'Over the counter';
  String _referenceCode = _generateReferenceCode();

  static String _generateReferenceCode() {
    final number = Random().nextInt(900000) + 100000;
    return 'AJC-$number';
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.blueGrey.shade300),
      labelStyle: TextStyle(
        color: Colors.blueGrey.shade200,
        fontFamily: 'Montserrat',
        fontSize: 14.sp,
      ),
      hintStyle: TextStyle(color: Colors.blueGrey.shade500, fontSize: 14.sp),
      filled: true,
      fillColor: Colors.blueGrey.shade900,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Colors.blueGrey.shade700),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Colors.blueGrey.shade700),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Colors.blueGrey.shade300, width: 1.5.w),
      ),
    );
  }

  void _submitDeposit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = double.parse(_amountController.text.trim());
    final newBalance = _accountHandler.accountBalance + amount;

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();

    if (!newBalance.isFinite) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Amount is too large.')),
      );
      return;
    }

    final methodDetails =
        _method == 'Over the counter'
            ? 'Over the counter (ref: $_referenceCode)'
            : 'Bank transfer';

    _accountHandler.updateAccountBalance(newBalance);
    _accountHandler.transactionHistory(
      'Cash-in \$${amount.toStringAsFixed(2)} via $methodDetails',
    );

    setState(() {
      _amountController.clear();
      _referenceCode = _generateReferenceCode();
    });
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Added \$${amount.toStringAsFixed(2)} via $_method.',
        ),
      ),
    );
  }

  Widget _methodDetails(String amountText) {
    if (_method == 'Bank transfer') {
      return Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.blueGrey.shade800.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deposit to your account:',
              style: TextStyle(
                color: Colors.blueGrey.shade300,
                fontSize: 13.sp,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'AjiCash •• 8901',
              style: TextStyle(
                color: Colors.blueGrey.shade100,
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.bold,
                fontSize: 17.sp,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'After transferring $amountText from your bank, tap the button '
              'below to credit your balance.',
              style: TextStyle(
                color: Colors.blueGrey.shade300,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade800.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Show this reference code at the outlet:',
            style: TextStyle(
              color: Colors.blueGrey.shade300,
              fontSize: 13.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            _referenceCode,
            style: TextStyle(
              color: Colors.blueGrey.shade100,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.bold,
              fontSize: 20.sp,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            '1. Go to any partner outlet.',
            style: TextStyle(color: Colors.blueGrey.shade200, fontSize: 13.sp),
          ),
          SizedBox(height: 4.h),
          Text(
            '2. Present the code and pay $amountText in cash.',
            style: TextStyle(color: Colors.blueGrey.shade200, fontSize: 13.sp),
          ),
          SizedBox(height: 4.h),
          Text(
            '3. Tap the button below to add the amount to your balance.',
            style: TextStyle(color: Colors.blueGrey.shade200, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entered = double.tryParse(_amountController.text.trim());
    final hasAmount = entered != null && entered > 0 && entered.isFinite;
    final amountText = hasAmount ? '\$${entered.toStringAsFixed(2)}' : 'the amount';
    final previewBalance =
        hasAmount ? _accountHandler.accountBalance + entered : null;

    return AjiCashPage(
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
                      'Cash in',
                      style: TextStyle(
                        color: Colors.blueGrey.shade100,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.bold,
                        fontSize: 24.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Add money to your AjiCash balance. Choose over the '
                      'counter or a bank transfer as your cash-in method.',
                      style: TextStyle(
                        color: Colors.blueGrey.shade400,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Current balance: '
                      '\$${_accountHandler.accountBalance.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.blueGrey.shade200,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 20.h),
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
                          DropdownButtonFormField<String>(
                            initialValue: _method,
                            decoration: _inputDecoration(
                              label: 'Cash-in method',
                              hint: 'Choose how to add money',
                              icon: Icons.account_balance,
                            ),
                            dropdownColor: Colors.blueGrey.shade900,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Over the counter',
                                child: Text('Over the counter'),
                              ),
                              DropdownMenuItem(
                                value: 'Bank transfer',
                                child: Text('Bank transfer'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _method = value);
                              }
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Select a cash-in method.';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16.h),
                          TextFormField(
                            controller: _amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: _inputDecoration(
                              label: 'Amount to cash in',
                              hint: '0.00',
                              icon: Icons.payments_outlined,
                            ).copyWith(prefixText: '\$ '),
                            validator: (value) {
                              final amount = double.tryParse(
                                value?.trim() ?? '',
                              );
                              if (amount == null ||
                                  !amount.isFinite ||
                                  amount <= 0) {
                                return 'Enter an amount greater than 0.';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16.h),
                          _methodDetails(amountText),
                          if (previewBalance != null && previewBalance.isFinite) ...[
                            SizedBox(height: 12.h),
                            Text(
                              'New balance: '
                              '\$${previewBalance.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: Colors.blueGrey.shade300,
                                fontSize: 14.sp,
                              ),
                            ),
                          ],
                          SizedBox(height: 18.h),
                          SizedBox(
                            height: 50.h,
                            child: ElevatedButton.icon(
                              onPressed: _submitDeposit,
                              icon: const Icon(Icons.add),
                              label: Text(
                                'I have paid',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15.sp,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueGrey.shade300,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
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
