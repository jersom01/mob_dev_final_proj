import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class Transfer extends StatefulWidget {
  const Transfer({super.key});

  @override
  State<Transfer> createState() => _TransferState();
}

class _TransferState extends State<Transfer> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _accountHandler = AccountHandler();

  String _destination = 'Bank account';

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

  void _submitTransfer() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = double.parse(_amountController.text.trim());

    final debited = _accountHandler.debitAccountBalance(
      amount,
      'Transferred \$${amount.toStringAsFixed(2)} to $_destination',
    );

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();

    if (!debited) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Insufficient balance. Available: '
            '\$${_accountHandler.accountBalance.toStringAsFixed(2)}.',
          ),
        ),
      );
      return;
    }

    _amountController.clear();
    setState(() {});
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Moved \$${amount.toStringAsFixed(2)} to $_destination.',
        ),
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
    final hasBalance = _accountHandler.accountBalance > 0;
    return AjiCashPage(
      title: 'Transfer',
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
                      'Move funds to your account',
                      style: TextStyle(
                        color: Colors.blueGrey.shade100,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.bold,
                        fontSize: 24.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Cash out from AjiCash to a bank account or e-wallet of '
                      'your own. To pay another person, use Send instead.',
                      style: TextStyle(
                        color: Colors.blueGrey.shade400,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'From AjiCash balance: '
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
                            initialValue: _destination,
                            decoration: _inputDecoration(
                              label: 'Destination',
                              hint: 'Choose where to move the funds',
                              icon: Icons.account_balance,
                            ),
                            dropdownColor: Colors.blueGrey.shade900,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Bank account',
                                child: Text('Bank account'),
                              ),
                              DropdownMenuItem(
                                value: 'Other e-wallet',
                                child: Text('Other e-wallet'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _destination = value);
                              }
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Select a destination.';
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
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: _inputDecoration(
                              label: 'Amount to move',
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
                          SizedBox(height: 18.h),
                          SizedBox(
                            height: 50.h,
                            child: ElevatedButton.icon(
                              onPressed: hasBalance ? _submitTransfer : null,
                              icon: const Icon(Icons.account_balance_wallet),
                              label: Text(
                                'Move funds',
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
                    if (!hasBalance) ...[
                      SizedBox(height: 14.h),
                      Text(
                        'Add funds with Deposit before moving them out.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.blueGrey.shade500,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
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
