// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class AjInvest extends StatefulWidget {
  const AjInvest({super.key});

  static const companies = [
    'KoaVolt Energy',
    'HarborSprout Foods',
    'LumaTrail Robotics',
  ];

  @override
  State<AjInvest> createState() => _AjInvestState();
}

class _AjInvestState extends State<AjInvest> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _accountHandler = AccountHandler();
  String? _company;

  void _showInvestmentPreview() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final amount = double.parse(_amountController.text.trim());
    final canConfirm = amount <= _accountHandler.accountBalance;
    final note = _noteController.text.trim();
    final company = _company!;

    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: Colors.blueGrey.shade900,
            scrollable: true,
            title: Text(
              'Investment preview',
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
                PreviewDetail('Company', company),
                SizedBox(height: 10.h),
                PreviewDetail('Amount', '\$${amount.toStringAsFixed(2)}'),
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
                    style: TextStyle(color: Colors.orangeAccent),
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
                onPressed:
                    !canConfirm
                        ? null
                        : () => _confirmInvestment(
                          dialogContext,
                          company: company,
                          amount: amount,
                          note: note,
                        ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey.shade300,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Confirm investment'),
              ),
            ],
          ),
    );
  }

  void _confirmInvestment(
    BuildContext dialogContext, {
    required String company,
    required double amount,
    required String note,
  }) {
    if (ModalRoute.of(dialogContext)?.isCurrent != true) return;
    final currentBalance = _accountHandler.accountBalance;
    final noteDetails = note.isEmpty ? '' : ' (note: $note)';
    final debited = _accountHandler.debitAccountBalance(
      amount,
      'Invested \$${amount.toStringAsFixed(2)} in $company$noteDetails',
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
      ..showSnackBar(
        const SnackBar(content: Text('Investment completed.')),
      );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AjiCashPage(
      bottomAction: ReviewButton(
        label: 'Review investment',
        onPressed: _showInvestmentPreview,
      ),
      title: 'AjInvest',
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
                      'Invest funds',
                      style: TextStyle(
                        color: Colors.blueGrey.shade100,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.bold,
                        fontSize: 24.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Choose a fictional company and enter an investment amount.',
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
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            dropdownColor: Colors.blueGrey.shade900,
                            style: TextStyle(
                              color: Colors.blueGrey.shade100,
                              fontSize: 15.sp,
                            ),
                            decoration: walletInputDecoration(
                              label: 'Company',
                              hint: 'Select a company',
                              icon: Icons.business,
                            ),
                            items: [
                              for (final option in AjInvest.companies)
                                DropdownMenuItem(
                                  value: option,
                                  child: Text(option),
                                ),
                            ],
                            onChanged: (option) => _company = option,
                            validator:
                                (option) =>
                                    option != null ? null : 'Select a company.',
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
                          ? 'Account Balance will be updated and transaction'
                              'history will be updated.'
                          : 'Add funds to the account before investing.',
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
