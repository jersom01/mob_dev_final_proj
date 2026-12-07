import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class Load extends StatefulWidget {
  const Load({super.key});

  @override
  State<Load> createState() => _LoadState();
}

class _LoadState extends State<Load> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  final _accountHandler = AccountHandler();

  static const _quickAmounts = [10, 20, 50, 100, 500];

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

  void _addAmount(int value) {
    final current = double.tryParse(_amountController.text.trim()) ?? 0;
    final next = current + value;
    _amountController.text = next.toStringAsFixed(2);
    setState(() {});
  }

  void _clearAmount() {
    _amountController.clear();
    setState(() {});
  }

  void _confirmLoad() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final phone = _phoneController.text.trim().replaceAll(RegExp(r'[\s-]'), '');
    final amount = double.parse(_amountController.text.trim());
    final currentBalance = _accountHandler.accountBalance;

    final debited = _accountHandler.debitAccountBalance(
      amount,
      'Mobile load \$${amount.toStringAsFixed(2)} for $phone',
    );

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();

    if (!debited) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Insufficient balance. Available: '
            '\$${currentBalance.toStringAsFixed(2)}.',
          ),
        ),
      );
      return;
    }

    _phoneController.clear();
    _amountController.clear();
    setState(() {});
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Load of \$${amount.toStringAsFixed(2)} for $phone completed.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasBalance = _accountHandler.accountBalance > 0;
    final entered = double.tryParse(_amountController.text.trim());
    final hasAmount = entered != null && entered > 0 && entered.isFinite;
    final remaining =
        hasAmount ? _accountHandler.accountBalance - entered : null;

    return AjiCashPage(
      title: 'Load',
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
                      'Buy mobile load',
                      style: TextStyle(
                        color: Colors.blueGrey.shade100,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.bold,
                        fontSize: 24.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Pick a load amount, enter the mobile number, then '
                      'confirm to deduct it from your balance.',
                      style: TextStyle(
                        color: Colors.blueGrey.shade400,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Available balance: '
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
                          Text(
                            'Load amount',
                            style: TextStyle(
                              color: Colors.blueGrey.shade200,
                              fontFamily: 'Montserrat',
                              fontSize: 14.sp,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: [
                              for (final value in _quickAmounts)
                                SizedBox(
                                  width: 78.w,
                                  child: OutlinedButton(
                                    onPressed:
                                        hasBalance
                                            ? () => _addAmount(value)
                                            : null,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.blueGrey.shade200,
                                      side: BorderSide(
                                        color: Colors.blueGrey.shade600,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      '+ \$$value',
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                  ),
                                ),
                              TextButton(
                                onPressed: hasBalance ? _clearAmount : null,
                                child: Text(
                                  'Clear',
                                  style: TextStyle(
                                    color: Colors.blueGrey.shade300,
                                    fontFamily: 'Montserrat',
                                    fontSize: 13.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: _inputDecoration(
                              label: 'Mobile number',
                              hint: 'e.g. 09171234567',
                              icon: Icons.phone_android,
                            ),
                            validator: (value) {
                              final phone = (value ?? '').replaceAll(
                                RegExp(r'[\s-]'),
                                '',
                              );
                              if (!RegExp(r'^\+?\d{8,15}$').hasMatch(phone)) {
                                return 'Enter a valid mobile number.';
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
                              label: 'Load amount',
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
                          if (remaining != null) ...[
                            SizedBox(height: 12.h),
                            Text(
                              remaining < 0
                                  ? 'Not enough balance for this load.'
                                  : 'Balance after load: '
                                      '\$${remaining.toStringAsFixed(2)}',
                              style: TextStyle(
                                color:
                                    remaining < 0
                                        ? Colors.red.shade300
                                        : Colors.blueGrey.shade300,
                                fontSize: 13.sp,
                              ),
                            ),
                          ],
                          SizedBox(height: 18.h),
                          SizedBox(
                            height: 50.h,
                            child: ElevatedButton.icon(
                              onPressed: hasBalance ? _confirmLoad : null,
                              icon: const Icon(Icons.phone_android),
                              label: Text(
                                'Confirm load',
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
                        'Add funds with Deposit before buying load.',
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
