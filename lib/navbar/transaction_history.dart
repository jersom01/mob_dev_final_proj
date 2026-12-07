import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class TransactionHistory extends StatelessWidget {
  const TransactionHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final account = AccountHandler();
    final indexed =
        account.getTransactionHistory().asMap().entries.toList()..sort((a, b) {
          final byTime = (b.value['timestamp'] as DateTime).compareTo(
            a.value['timestamp'] as DateTime,
          );
          return byTime != 0 ? byTime : b.key.compareTo(a.key);
        });
    final transactions = indexed.map((entry) => entry.value).toList();

    return AjiCashPage(
      title: 'Transaction',
      selectedIndex: 1,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.r),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 520.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Transaction History',
                    style: TextStyle(
                      color: Colors.blueGrey.shade100,
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.bold,
                      fontSize: 24.sp,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'View your recent account activity.',
                    style: TextStyle(
                      color: Colors.blueGrey.shade400,
                      fontSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    padding: EdgeInsets.all(15.r),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey.shade500,
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your AjiCash Balance:',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '\$${account.accountBalance.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 34.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12.w,
                    runSpacing: 6.h,
                    children: [
                      Text(
                        'Recent transactions',
                        style: TextStyle(
                          color: Colors.blueGrey.shade100,
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.bold,
                          fontSize: 18.sp,
                        ),
                      ),
                      Text(
                        '${transactions.length} ${transactions.length == 1 ? 'transaction' : 'transactions'}',
                        style: TextStyle(
                          color: Colors.blueGrey.shade400,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  if (transactions.isEmpty)
                    const _EmptyTransactions()
                  else
                    for (final transaction in transactions) ...[
                      _TransactionCard.fromRecord(transaction),
                      SizedBox(height: 10.h),
                    ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({
    required this.type,
    required this.description,
    required this.amount,
    required this.date,
    required this.time,
    required this.icon,
    required this.incoming,
  });

  final String type;
  final String description;
  final String amount;
  final String date;
  final String time;
  final IconData icon;
  final bool? incoming;

  factory _TransactionCard.fromRecord(Map<String, dynamic> record) {
    final info = record['information'] as String;
    final timestamp = (record['timestamp'] as DateTime).toLocal();
    final deposit = RegExp(r'^Deposited \$(\S+)$').firstMatch(info);
    final send = RegExp(r'^Sent \$(\S+) to ([\s\S]+)$').firstMatch(info);
    final load = RegExp(
      r'^Mobile load \$(\S+) for ([\s\S]+)$',
    ).firstMatch(info);
    final borrow = RegExp(
      r'^Borrowed \$(\S+) from ([\s\S]+)$',
    ).firstMatch(info);
    final match = deposit ?? send ?? load ?? borrow;
    final validAmount =
        match != null && double.tryParse(match.group(1)!)?.isFinite == true;
    final isDeposit = deposit != null && validAmount;
    final isSend = send != null && validAmount;
    final isLoad = load != null && validAmount;
    final isBorrow = borrow != null && validAmount;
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
    return _TransactionCard(
      type:
          isDeposit
              ? 'Deposit'
              : isSend
              ? 'Send'
              : isLoad
              ? 'Mobile Load'
              : isBorrow
              ? 'Borrow'
              : 'Transaction',
      description:
          isDeposit
              ? 'Money added to account'
              : isSend
              ? 'Sent to ${send.group(2)}'
              : isLoad
              ? load.group(2)!
              : isBorrow
              ? 'Borrowed from ${borrow.group(2)}'
              : info,
      amount:
          validAmount
              ? '${(isDeposit || isBorrow) ? "+" : "-"}\$${match.group(1)}'
              : '',
      date:
          '${months[timestamp.month - 1]} ${timestamp.day}, ${timestamp.year}',
      time:
          '$hour:${timestamp.minute.toString().padLeft(2, "0")} ${timestamp.hour < 12 ? "AM" : "PM"}',
      icon:
          isDeposit
              ? Icons.south_west
              : isSend
              ? Icons.north_east
              : isLoad
              ? Icons.phone_android
              : isBorrow
              ? Icons.account_balance_outlined
              : Icons.receipt_long_outlined,
      incoming: validAmount ? (isDeposit || isBorrow) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final amountColor =
        incoming == null
            ? Colors.blueGrey.shade200
            : incoming!
            ? Colors.green.shade300
            : Colors.red.shade300;
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade800.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.blueGrey.shade700, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: Colors.blueGrey.shade900,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: Colors.blueGrey.shade200, size: 22.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type,
                      style: TextStyle(
                        color: Colors.blueGrey.shade100,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.bold,
                        fontSize: 15.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.blueGrey.shade400,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  amount,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: amountColor,
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            '$date • $time',
            style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade800.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.blueGrey.shade700, width: 1.w),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            color: Colors.blueGrey.shade300,
            size: 36.sp,
          ),
          SizedBox(height: 12.h),
          Text(
            'No transactions yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.blueGrey.shade100,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.bold,
              fontSize: 16.sp,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Your transaction history will appear here once you make a transaction.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
}
