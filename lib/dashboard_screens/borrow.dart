import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controller/account_handler.dart';

class Borrow extends StatefulWidget {
  const Borrow({
    super.key,
    this.borrowedByProvider = const {},
    this.onLoanConfirmed,
  });

  final Map<String, double> borrowedByProvider;
  final void Function(String provider, double amount)? onLoanConfirmed;

  @override
  State<Borrow> createState() => _BorrowState();
}

class _BorrowState extends State<Borrow> {
  final _emailController = TextEditingController();
  final _amountController = TextEditingController();
  final _accountHandler = AccountHandler();

  bool _confirming = false;

  Future<void> _reviewLoan(
    BuildContext dialogContext,
    String provider,
  ) async {
    if (_confirming) return;

    final email = _emailController.text.trim();
    final amountText = _amountController.text.trim().replaceAll(',', '');
    final amount = double.tryParse(amountText);

    final validGmail = RegExp(
      r'^[A-Za-z0-9._%+-]+@gmail\.com$',
    ).hasMatch(email);

    final alreadyBorrowed = widget.borrowedByProvider[provider] ?? 0;
    final remainingLimit = 50000 - alreadyBorrowed;
    final balance = _accountHandler.accountBalance;

    String? error;

    if (!validGmail) {
      error = 'Enter a valid Gmail address.';
    } else if (amount == null || !amount.isFinite || amount <= 0) {
      error = 'Enter a valid amount greater than 0.';
    } else if (!balance.isFinite || balance < 0 ||
        !(balance + amount).isFinite) {
      error = 'Unable to process this loan amount.';
    } else if (amount > remainingLimit || remainingLimit <= 0) {
      error =
          'This provider has only '
          '\$${remainingLimit.toStringAsFixed(2)} remaining.';
    }

    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(error)),
        );
      return;
    }

    _confirming = true;

    final confirmed = await showDialog<bool>(
      context: dialogContext,
      builder: (previewContext) {
        return AlertDialog(
          backgroundColor: Colors.blueGrey.shade900,
          title: Text(
            'Loan preview',
            style: TextStyle(
              color: Colors.blueGrey.shade100,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _previewRow('Provider', provider),
              SizedBox(height: 10.h),
              _previewRow('Email', email),
              SizedBox(height: 10.h),
              _previewRow(
                'Loan amount',
                '\$${amount!.toStringAsFixed(2)}',
              ),
              SizedBox(height: 10.h),
              _previewRow(
                'Remaining provider limit',
                '\$${(remainingLimit - amount).toStringAsFixed(2)}',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(previewContext, false),
              child: Text(
                'Back',
                style: TextStyle(color: Colors.blueGrey.shade200),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(previewContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey.shade300,
                foregroundColor: Colors.black,
              ),
              child: const Text('Confirm loan'),
            ),
          ],
        );
      },
    );

    if (!mounted || !dialogContext.mounted) return;

    if (confirmed != true) {
      _confirming = false;
      return;
    }

    widget.onLoanConfirmed?.call(provider, amount!);

    Navigator.pop(dialogContext);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Check your Gmail for loan payment deadline and details.',
          ),
          duration: Duration(seconds: 5),
        ),
      );

    _confirming = false;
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
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<void> _openLoanDialog({
    required String provider,
    required String image,
    required String fontFamily,
    double imageSize = 52,
  }) async {
    _emailController.clear();
    _amountController.clear();
    _confirming = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.blueGrey.shade500,
          insetPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 24.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        image,
                        width: imageSize.w,
                        height: imageSize.w,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          'Loan Money',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontFamily: fontFamily,
                            fontSize: 20.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),
                  Text(
                    'Email',
                    style: TextStyle(
                      color: Colors.blueGrey.shade100,
                      fontFamily: 'Montserrat',
                      fontSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: TextStyle(
                      color: Colors.blueGrey.shade100,
                      fontSize: 16.sp,
                    ),
                    cursorColor: Colors.blueGrey.shade200,
                    decoration: InputDecoration(
                      hintText: 'Enter your Gmail address',
                      hintStyle: TextStyle(
                        color: Colors.blueGrey.shade400,
                        fontSize: 14.sp,
                      ),
                      filled: true,
                      fillColor: Colors.blueGrey.shade700,
                      border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Amount',
                    style: TextStyle(
                      color: Colors.blueGrey.shade100,
                      fontFamily: 'Montserrat',
                      fontSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                    style: TextStyle(
                      color: Colors.blueGrey.shade100,
                      fontSize: 16.sp,
                    ),
                    cursorColor: Colors.blueGrey.shade200,
                    decoration: InputDecoration(
                      hintText: '0.00',
                      hintStyle: TextStyle(
                        color: Colors.blueGrey.shade400,
                        fontSize: 16.sp,
                      ),
                      filled: true,
                      fillColor: Colors.blueGrey.shade700,
                      border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  SizedBox(
                    height: 50.h,
                    child: ElevatedButton(
                      onPressed: () => _reviewLoan(
                        dialogContext,
                        provider,
                      ),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: Text(
                        'Review loan',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.bold,
                          fontSize: 18.sp,
                          color: Colors.blueGrey.shade800,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.blueGrey.shade100,
                    ),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _providerCard({
    required String provider,
    required String image,
    required String fontFamily,
    double imageSize = 70,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.r),
        ),
        backgroundColor: Colors.blueGrey.shade200,
        padding: EdgeInsets.symmetric(
          horizontal: 12.w,
          vertical: 10.h,
        ),
      ),
      onPressed: () => _openLoanDialog(
        provider: provider,
        image: image,
        fontFamily: fontFamily,
        imageSize: imageSize,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 90.h,
        child: Row(
          children: [
            Image.asset(
              image,
              width: imageSize.w,
              height: imageSize.w,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                provider,
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: Colors.black,
                  fontSize: provider == 'Leave me a Loan' ? 25.sp : 32.sp,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'images/koalalogo.png',
              width: 35.w,
              height: 35.w,
            ),
            SizedBox(width: 5.w),
            Text(
              'Borrow',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.bold,
                fontSize: 20.sp,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blueGrey.shade300,
      ),
      body: ListView(
        padding: EdgeInsets.all(15.r),
        children: [
          Text(
            'Default',
            style: TextStyle(
              color: Colors.blueGrey.shade300,
              fontFamily: 'Montserrat',
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 6.h),
          _providerCard(
            provider: 'AjiLoan',
            image: 'images/koalalogo.png',
            fontFamily: 'Montserrat',
            imageSize: 70,
          ),
          SizedBox(height: 24.h),
          Text(
            'Supported Loan Apps',
            style: TextStyle(
              color: Colors.blueGrey.shade300,
              fontFamily: 'Montserrat',
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 6.h),
          _providerCard(
            provider: 'LoanCheetah',
            image: 'images/cheetah.png',
            fontFamily: 'FasterOne',
            imageSize: 75,
          ),
          SizedBox(height: 8.h),
          _providerCard(
            provider: 'Leave me a Loan',
            image: 'images/sit.png',
            fontFamily: 'DMSerifDisplay',
            imageSize: 68,
          ),
        ],
      ),
    );
  }
}