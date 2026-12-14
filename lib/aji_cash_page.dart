// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'navbar/transaction_history.dart';
import 'navbar/profile.dart';

class AjiCashPage extends StatelessWidget {
  const AjiCashPage({
    super.key,
    required this.title,
    this.selectedIndex = 0,
    this.body,
    this.bottomAction,
  });

  final String title;
  final int selectedIndex;
  final Widget? body;
  final Widget? bottomAction;

  @override
  Widget build(BuildContext context) {
    final accent = Colors.blueGrey.shade300;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: accent,
        title: Row(
          children: [
            Image.asset('images/koalalogo.png', width: 35.w, height: 35.w),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
            ),
          ],
        ),
      ),
      body:
          bottomAction == null
              ? body
              : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: body ?? const SizedBox.shrink()),
                  SafeArea(
                    top: false,
                    minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: bottomAction!,
                  ),
                ],
              ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.blueGrey.shade500, width: 2),
          ),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStatePropertyAll(
              TextStyle(
                fontFamily: 'Montserrat',
                color: Colors.blueGrey.shade500,
              ),
            ),
          ),
          child: NavigationBar(
            backgroundColor: Colors.black,
            indicatorColor: Colors.blueGrey.shade100,
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              final navigator = Navigator.of(context);
              if (index == 0) {
                navigator.popUntil((route) => route.isFirst);
                return;
              }
              if (index == selectedIndex) return;
              final page =
                  index == 1 ? const TransactionHistory() : const Profile();
              navigator.pushReplacement(
                MaterialPageRoute(builder: (_) => page),
              );
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
              NavigationDestination(
                icon: Icon(Icons.history),
                label: 'Transaction',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_3),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReviewButton extends StatelessWidget {
  const ReviewButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_forward),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.blueGrey.shade300,
        foregroundColor: Colors.black,
      ),
    );
  }
}

InputDecoration walletInputDecoration({
  required String label,
  required String hint,
  required IconData icon,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12.r),
    borderSide: BorderSide(color: Colors.blueGrey.shade700),
  );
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
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: BorderSide(color: Colors.blueGrey.shade300, width: 1.5.w),
    ),
  );
}

class PreviewDetail extends StatelessWidget {
  const PreviewDetail(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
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
}

class ReviewSummaryButton extends StatelessWidget {
  const ReviewSummaryButton({
    super.key,
    required this.label,
    required this.summary,
  });

  final String label;
  final String summary;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed:
          () => showDialog<void>(
            context: context,
            builder:
                (dialogContext) => AlertDialog(
                  title: Text(label),
                  content: Text(summary),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Close'),
                    ),
                  ],
                ),
          ),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.blueGrey.shade300,
        foregroundColor: Colors.black,
      ),
      child: Text(label),
    );
  }
}
