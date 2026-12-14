import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class TransactionHistory extends StatelessWidget {
  const TransactionHistory({super.key});

  @override
  Widget build(BuildContext context) {
    // Newest first: the model stores them oldest-first.
    final transactions =
        AccountHandler().getTransactionHistory().reversed.toList();

    return AjiCashPage(
      title: 'Transaction',
      selectedIndex: 1,
      body: SafeArea(
        child:
            transactions.isEmpty
                ? _emptyState()
                : Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 520.w),
                    child: ListView.separated(
                      padding: EdgeInsets.all(16.r),
                      itemCount: transactions.length,
                      separatorBuilder:
                          (context, index) => SizedBox(height: 10.h),
                      itemBuilder:
                          (context, index) =>
                              _transactionTile(transactions[index]),
                    ),
                  ),
                ),
      ),
    );
  }

  // Shown when the history list is empty (fresh launch).
  Widget _emptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'images/koala.png',
              width: 140.w,
              height: 140.w,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 18.h),
            Text(
              'No transactions yet',
              style: TextStyle(
                color: Colors.blueGrey.shade100,
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.bold,
                fontSize: 20.sp,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Your activity will appear here after you send money or buy load.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blueGrey.shade400,
                fontSize: 13.sp,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // One row of the history list.
  Widget _transactionTile(Map<String, dynamic> transaction) {
    final information = transaction['information'] as String? ?? 'Transaction';
    final timestamp = transaction['timestamp'] as DateTime?;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade800.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.blueGrey.shade700, width: 1.w),
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: Colors.blueGrey.shade700,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long,
              size: 22.sp,
              color: Colors.blueGrey.shade100,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  information,
                  style: TextStyle(
                    color: Colors.blueGrey.shade100,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  timestamp == null ? '' : _formatTimestamp(timestamp),
                  style: TextStyle(
                    color: Colors.blueGrey.shade400,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // time set up
  String _formatTimestamp(DateTime timestamp) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = timestamp.hour % 12 == 0 ? 12 : timestamp.hour % 12;
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final period = timestamp.hour < 12 ? 'AM' : 'PM';
    return '${months[timestamp.month - 1]} ${timestamp.day}, '
        '${timestamp.year} · $hour:$minute $period';
  }
}
