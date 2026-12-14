// ignore: deprecated_member_use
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

  static final _formats = [
    (
      pattern: RegExp(r'^Deposited \$(\S+)$'),
      type: 'Deposit',
      description: (RegExpMatch _) => 'Money added to account',
      icon: Icons.south_west,
      incoming: true,
    ),
    (
      pattern: RegExp(r'^Sent \$(\S+) to ([\s\S]+)$'),
      type: 'Send',
      description: (RegExpMatch match) => 'Sent to ${match.group(2)}',
      icon: Icons.north_east,
      incoming: false,
    ),
    (
      pattern: RegExp(r'^Mobile load \$(\S+) for ([\s\S]+)$'),
      type: 'Mobile Load',
      description: (RegExpMatch match) => match.group(2)!,
      icon: Icons.phone_android,
      incoming: false,
    ),
    (
      pattern: RegExp(r'^Borrowed \$(\S+) from ([\s\S]+)$'),
      type: 'Borrow',
      description: (RegExpMatch match) => 'Borrowed from ${match.group(2)}',
      icon: Icons.account_balance_outlined,
      incoming: true,
    ),
    (
      pattern: RegExp(r'^Invested \$(\S+) in ([\s\S]+)$'),
      type: 'Investment',
      description: (RegExpMatch match) => 'Invested in ${match.group(2)}',
      icon: Icons.show_chart,
      incoming: false,
    ),
    (
      pattern: RegExp(r'^Redeemed \$(\S+) with code (\S+)$'),
      type: 'Reward',
      description: (RegExpMatch match) => 'Redeemed code ${match.group(2)}',
      icon: Icons.card_giftcard_outlined,
      incoming: true,
    ),
  ];

  factory _TransactionCard.fromRecord(Map<String, dynamic> record) {
    final info = record['information'] as String;
    final timestamp = (record['timestamp'] as DateTime).toLocal();
    var type = 'Transaction';
    var description = info;
    var amount = '';
    var icon = Icons.receipt_long_outlined;
    bool? incoming;
    for (final format in _formats) {
      final match = format.pattern.firstMatch(info);
      if (match == null) continue;
      final amountText = match.group(1)!;
      if (double.tryParse(amountText)?.isFinite != true) break;
      type = format.type;
      description = format.description(match);
      amount = '${format.incoming ? "+" : "-"}\$$amountText';
      icon = format.icon;
      incoming = format.incoming;
      break;
    }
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
      type: type,
      description: description,
      amount: amount,
      date:
          '${months[timestamp.month - 1]} ${timestamp.day}, ${timestamp.year}',
      time:
          '$hour:${timestamp.minute.toString().padLeft(2, "0")} ${timestamp.hour < 12 ? "AM" : "PM"}',
      icon: icon,
      incoming: incoming,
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
