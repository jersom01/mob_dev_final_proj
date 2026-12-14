import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class Transfer extends StatefulWidget {
  const Transfer({super.key});

  static const banks = [
    'BDO',
    'BPI',
    'EastWest Bank',
    'China Bank',
    'UnionBank',
  ];

  @override
  State<Transfer> createState() => _TransferState();
}

class _TransferState extends State<Transfer> {
  final _formKey = GlobalKey<FormState>();
  final _accountNumberController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _accountHandler = AccountHandler();

  String? _bank;

  void _showTransferPreview() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    final amount = double.parse(_amountController.text.trim());
    final canConfirm = amount <= _accountHandler.accountBalance;
    final accountNumber = _accountNumberController.text.trim();
    final note = _noteController.text.trim();
    final bank = _bank!;

    final historyRecipient =
        '$bank account ending in '
        '${accountNumber.substring(accountNumber.length - 4)}';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.blueGrey.shade900,
        scrollable: true,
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
            PreviewDetail('Bank', bank),
            SizedBox(height: 10.h),

            PreviewDetail('Account number', accountNumber),
            SizedBox(height: 10.h),

            PreviewDetail(
              'Amount',
              '\$${amount.toStringAsFixed(2)}',
            ),
            SizedBox(height: 10.h),

            PreviewDetail(
              'Available balance',
              '\$${_accountHandler.accountBalance.toStringAsFixed(2)}',
            ),

            if (note.isNotEmpty) ...[
              SizedBox(height: 10.h),
              PreviewDetail('Note', note),
            ],

            SizedBox(height: 16.h),

            if (!canConfirm)
              const Text(
                'Insufficient balance. Deposit funds or enter a smaller amount.',
                style: TextStyle(
                  color: Colors.orangeAccent,
                ),
              ),

            Text(
              'Please review your transfer details before confirming.',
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
                ? () => _confirmTransfer(
                      dialogContext,
                      recipient: historyRecipient,
                      amount: amount,
                      note: note,
                    )
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey.shade300,
              foregroundColor: Colors.black,
            ),
            child: const Text('Confirm transfer'),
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
    if (ModalRoute.of(dialogContext)?.isCurrent != true) return;

    final currentBalance = _accountHandler.accountBalance;

    final noteDetails =
        note.isEmpty ? '' : ' (note: $note)';

    final debited = _accountHandler.debitAccountBalance(
      amount,
      'Sent \$${amount.toStringAsFixed(2)} to $recipient$noteDetails',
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
          content: Text('Transfer completed successfully.'),
        ),
      );
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AjiCashPage(
      title: 'Transfer',

      bottomAction: ReviewButton(
        label: 'Review transfer',
        onPressed: _showTransferPreview,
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
                      'Transfer to a bank',
                      style: TextStyle(
                        color: Colors.blueGrey.shade100,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.bold,
                        fontSize: 24.sp,
                      ),
                    ),

                    SizedBox(height: 6.h),

                    Text(
                      'Choose a bank and enter the recipient’s account number.',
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
                          // Bank selection
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            dropdownColor: Colors.blueGrey.shade900,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: walletInputDecoration(
                              label: 'Bank',
                              hint: 'Select a bank',
                              icon: Icons.account_balance_outlined,
                            ),
                            items: [
                              for (final option in Transfer.banks)
                                DropdownMenuItem(
                                  value: option,
                                  child: Text(option),
                                ),
                            ],
                            onChanged: (option) {
                              setState(() => _bank = option);
                            },
                            validator: (option) {
                              return option != null
                                  ? null
                                  : 'Select a bank.';
                            },
                          ),

                          SizedBox(height: 16.h),

                          // Account number
                          TextFormField(
                            controller: _accountNumberController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: walletInputDecoration(
                              label: 'Account number',
                              hint: 'Enter bank account number',
                              icon: Icons.numbers,
                            ),
                            validator: (value) {
                              final account = value?.trim() ?? '';

                              return RegExp(r'^\d{4,}$')
                                      .hasMatch(account)
                                  ? null
                                  : 'Enter an account number with at least 4 digits.';
                            },
                          ),

                          SizedBox(height: 16.h),

                          // Transfer amount
                          TextFormField(
                            controller: _amountController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.next,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: walletInputDecoration(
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

                          // Optional note
                          TextFormField(
                            controller: _noteController,
                            maxLength: 100,
                            maxLines: 3,
                            textInputAction: TextInputAction.newline,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: walletInputDecoration(
                              label: 'Note (optional)',
                              hint: 'Add a message',
                              icon: Icons.notes_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 14.h),

                    Text(
                      _accountHandler.accountBalance > 0
                          ? 'Your account balance and transaction history '
                              'will be updated after the transfer.'
                          : 'Add funds to your account before transferring.',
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