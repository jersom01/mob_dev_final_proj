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

  void _reviewPurchase() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    final phone = _phoneController.text
        .trim()
        .replaceAll(RegExp(r'[\s-]'), '');

    final amount = double.parse(_amountController.text.trim());
    final availableBalance = _accountHandler.accountBalance;
    final canConfirm = amount <= availableBalance;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        backgroundColor: Colors.blueGrey.shade900,
        title: Text(
          'Confirm load purchase',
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
            _previewRow('Mobile number', phone),
            SizedBox(height: 10.h),
            _previewRow(
              'Load amount',
              '\$${amount.toStringAsFixed(2)}',
            ),
            SizedBox(height: 10.h),
            _previewRow(
              'Available balance',
              '\$${availableBalance.toStringAsFixed(2)}',
            ),
            SizedBox(height: 16.h),

            if (!canConfirm)
              const Text(
                'Insufficient balance. Deposit funds or enter a smaller amount.',
                style: TextStyle(
                  color: Colors.orangeAccent,
                ),
              ),

            Text(
              'Please review your purchase details before confirming.',
              style: TextStyle(
                color: Colors.blueGrey.shade300,
                fontSize: 13.sp,
              ),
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
            onPressed: canConfirm
                ? () => _confirmPurchase(
                      dialogContext,
                      phone: phone,
                      amount: amount,
                    )
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey.shade300,
              foregroundColor: Colors.black,
            ),
            child: const Text('Confirm purchase'),
          ),
        ],
      ),
    );
  }

  void _confirmPurchase(
    BuildContext dialogContext, {
    required String phone,
    required double amount,
  }) {
    final currentBalance = _accountHandler.accountBalance;

    final debited = _accountHandler.debitAccountBalance(
      amount,
      'Mobile load \$${amount.toStringAsFixed(2)} for $phone',
    );

    if (!debited) {
      Navigator.pop(dialogContext);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Insufficient balance. Available: '
              '\$${currentBalance.toStringAsFixed(2)}.',
            ),
          ),
        );

      return;
    }

    Navigator.pop(dialogContext);

    if (!mounted) return;

    setState(() {});

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Load purchase completed successfully.'),
        ),
      );
  }

  Widget _previewRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.blueGrey.shade400,
            fontSize: 12.sp,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          style: TextStyle(
            color: Colors.blueGrey.shade100,
            fontSize: 15.sp,
          ),
        ),
      ],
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

    return AjiCashPage(
      title: 'Load',
      bottomAction: ReviewButton(
        label: 'Review purchase',
        onPressed: _reviewPurchase,
      ),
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
                      'Enter the mobile number and load amount.',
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
                        color: Colors.blueGrey.shade800.withValues(
                          alpha: 0.35,
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: Colors.blueGrey.shade700,
                          width: 1.w,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Mobile number
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: walletInputDecoration(
                              label: 'Mobile number',
                              hint: 'e.g. 09171234567',
                              icon: Icons.phone_android,
                            ),
                            validator: (value) {
                              final phone = (value ?? '').replaceAll(
                                RegExp(r'[\s-]'),
                                '',
                              );

                              if (!RegExp(r'^\+?\d{8,15}$')
                                  .hasMatch(phone)) {
                                return 'Enter a valid mobile number.';
                              }

                              return null;
                            },
                          ),

                          SizedBox(height: 16.h),

                          // Load amount
                          TextFormField(
                            controller: _amountController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.done,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: walletInputDecoration(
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
                        ],
                      ),
                    ),

                    SizedBox(height: 14.h),

                    Text(
                      hasBalance
                          ? 'Your account balance and transaction history '
                              'will be updated after purchase.'
                          : 'Add funds to your account before purchasing load.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.blueGrey.shade500,
                        fontSize: 12.sp,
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