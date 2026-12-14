// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext context) {
    final account = AccountHandler();
    return AjiCashPage(
      title: 'Profile',
      selectedIndex: 2,
      body: Center(
        child: ReviewSummaryButton(
          label: 'Review profile',
          summary:
              'Account holder: ${account.accountHolderName}\n'
              'Account ID: ${account.accountId}\n'
              'Account type: ${account.accountType}',
        ),
      ),
    );
  }
}
