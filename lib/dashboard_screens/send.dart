import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class Send extends StatefulWidget {
  const Send({super.key});

  @override
  State<Send> createState() => _SendState();
}

class _SendState extends State<Send> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _accountHandler = AccountHandler();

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

  void _showTransferPreview() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = double.parse(_amountController.text.trim());
    final recipient = _recipientController.text.trim();
    final note = _noteController.text.trim();

    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: Colors.blueGrey.shade900,
            title: Text(
              'Transfer preview',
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
                _previewRow('Recipient', recipient),
                SizedBox(height: 10.h),
                _previewRow('Amount', '\$${amount.toStringAsFixed(2)}'),
                SizedBox(height: 10.h),
                _previewRow(
                  'Available balance',
                  '\$${_accountHandler.accountBalance.toStringAsFixed(2)}',
                ),
                if (note.isNotEmpty) ...[
                  SizedBox(height: 10.h),
                  _previewRow('Note', note),
                ],
                SizedBox(height: 16.h),
                Text(
                  'Demo only. Confirming updates the demo account balance and '
                  'transaction history; no real money is sent.',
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
                  'Done',
                  style: TextStyle(
                    color: Colors.blueGrey.shade200,
                    fontFamily: 'Montserrat',
                  ),
                ),
              ),
              ElevatedButton(
                onPressed:
                    () => _confirmTransfer(
                      dialogContext,
                      recipient: recipient,
                      amount: amount,
                      note: note,
                    ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey.shade300,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Confirm send'),
              ),
            ],
          ),
    );
  }

  void _confirmTransfer(
    BuildContext dialogContext, {
    required String recipient,
    required double amount,
    required String note,
  }) {
    final currentBalance = _accountHandler.accountBalance;
    final noteDetails = note.isEmpty ? '' : ' (note: $note)';
    final debited = _accountHandler.debitAccountBalance(
      amount,
      'Sent \$${amount.toStringAsFixed(2)} to $recipient$noteDetails',
    );
    if (!debited) {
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
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Demo transfer completed.')));
  }

  Widget _previewRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 12.sp),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          style: TextStyle(color: Colors.blueGrey.shade100, fontSize: 15.sp),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AjiCashPage(
      title: 'Send',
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
                      'Send money',
                      style: TextStyle(
                        color: Colors.blueGrey.shade100,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.bold,
                        fontSize: 24.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Enter the recipient and payment details.',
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
                          TextFormField(
                            controller: _recipientController,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: _inputDecoration(
                              label: 'Recipient',
                              hint: 'Mobile, username, or email',
                              icon: Icons.person_outline,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter a recipient.';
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
                            textInputAction: TextInputAction.next,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: _inputDecoration(
                              label: 'Amount',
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
                          TextFormField(
                            controller: _noteController,
                            maxLength: 100,
                            maxLines: 3,
                            textInputAction: TextInputAction.newline,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: _inputDecoration(
                              label: 'Note (optional)',
                              hint: 'Add a message',
                              icon: Icons.notes_outlined,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          SizedBox(
                            height: 50.h,
                            child: ElevatedButton.icon(
                              onPressed:
                                  _accountHandler.accountBalance > 0
                                      ? _showTransferPreview
                                      : null,
                              icon: const Icon(Icons.arrow_forward),
                              label: Text(
                                'Review transfer',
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
                    SizedBox(height: 14.h),
                    Text(
                      _accountHandler.accountBalance > 0
                          ? 'Demo only — the predefined account balance and '
                              'history will be updated; no real money will be sent.'
                          : 'Add funds to the demo account before sending.',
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
