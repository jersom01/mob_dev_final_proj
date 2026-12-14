import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    // AccountHandler() is a singleton: every call returns the same demo account.
    final account = AccountHandler();

    return AjiCashPage(
      title: 'Profile',
      selectedIndex: 2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.r),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 520.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _headerCard(account),
                  SizedBox(height: 16.h),
                  _balanceCard(account),
                  SizedBox(height: 16.h),
                  _detailsCard(account),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Who the account belongs to.
  Widget _headerCard(AccountHandler account) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade800.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.blueGrey.shade700, width: 1.w),
      ),
      child: Row(
        children: [
          ClipOval(
            child: Image.asset(
              'images/aji_suresca.png',
              width: 64.w,
              height: 64.w,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.accountHolderName,
                  style: TextStyle(
                    color: Colors.blueGrey.shade100,
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.bold,
                    fontSize: 20.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'ID ${account.accountId} · ${account.accountType}',
                  style: TextStyle(
                    color: Colors.blueGrey.shade400,
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Same look as the balance card on Home.
  Widget _balanceCard(AccountHandler account) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade500,
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available balance',
            style: TextStyle(
              color: Colors.blueGrey.shade100,
              fontFamily: 'Montserrat',
              fontSize: 15.sp,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            '\$${account.accountBalance.toStringAsFixed(2)}',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 32.sp,
            ),
          ),
        ],
      ),
    );
  }

  // The account fields the model already provides.
  Widget _detailsCard(AccountHandler account) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.blueGrey.shade300, width: 2.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Account details',
            style: TextStyle(
              color: Colors.blueGrey.shade300,
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            ),
          ),
          SizedBox(height: 12.h),
          _detailRow('Account holder', account.accountHolderName),
          _detailRow('Account ID', account.accountId),
          _detailRow('Account type', account.accountType),
        ],
      ),
    );
  }

  // One label/value row, reused three times above.
  Widget _detailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120.w,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.blueGrey.shade400,
                fontSize: 13.sp,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.blueGrey.shade100,
                fontSize: 14.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

