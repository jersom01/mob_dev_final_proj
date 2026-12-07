import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dashboard_screens/borrow.dart';
import 'dashboard_screens/send.dart';
import 'dashboard_screens/load.dart';
import 'dashboard_screens/transfer.dart';
import 'dashboard_screens/invest.dart';
import 'dashboard_screens/rewards.dart';
import 'dashboard_screens/deposit.dart';
import 'navbar/profile.dart';
import 'navbar/transaction_history.dart';
import 'controller/account_handler.dart';

void main() {
  runApp(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      // .sp must not scale by window width: on desktop/web the browser is much
      // wider than the 390px design, which made all text ~2.7x too large.
      fontSizeResolver: FontSizeResolvers.height,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            canvasColor: Colors.black,
            scaffoldBackgroundColor: Colors.black,
          ),
          home: child,
        );
      },
      child: const MyWidget(),
    ),
  );
}

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  int _selectedIndex = 0;
  final _accountHandler = AccountHandler();
  final Map<String, double> _borrowedByProvider = {
    'AjiLoan': 0,
    'LoanCheetah': 0,
    'Leave me a Loan': 0,
  };

  Future<void> _openPage(Widget page) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
    if (mounted) setState(() {});
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 104.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.blueGrey.shade300,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
            side: BorderSide(color: Colors.blueGrey.shade300),
          ),
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
        ),
        onPressed: onPressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 42.sp),
            SizedBox(height: 5.h),
            Text(
              label,
              style: TextStyle(
                color: Colors.blueGrey.shade300,
                fontFamily: 'Montserrat',
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('images/koalalogo.png', width: 35.w, height: 35.w),
            SizedBox(width: 5.w),
            Text(
              'AjiCash',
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
      body: Padding(
        padding: EdgeInsets.fromLTRB(15.w, 15.h, 15.w, 8.h),
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: [
            Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: 150.h),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade500,
                borderRadius: BorderRadius.circular(15.r),
              ),
              padding: EdgeInsets.all(15.r),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final balanceText = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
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
                        '\$${_accountHandler.accountBalance.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 34.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                  final depositButton = SizedBox(
                    height: 50.h,
                    child: ElevatedButton(
                      onPressed: () => _openPage(const Deposit()),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            color: Colors.blueGrey.shade800,
                            width: 2.w,
                          ),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        backgroundColor: Colors.blueGrey.shade600,
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                      ),
                      child: Text(
                        'Deposit',
                        style: TextStyle(
                          color: Colors.blueGrey.shade200,
                          fontFamily: 'Montserrat',
                          fontSize: 18.sp,
                        ),
                      ),
                    ),
                  );

                  if (constraints.maxWidth < 520) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        balanceText,
                        SizedBox(height: 12.h),
                        depositButton,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: balanceText),
                      SizedBox(width: 20.w),
                      SizedBox(width: 160.w, child: depositButton),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: 20.h),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 700 ? 3 : 2;
                return GridView.count(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12.h,
                  crossAxisSpacing: 12.w,
                  childAspectRatio: columns == 3 ? 1.8 : 1.45,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _actionButton(
                      icon: Icons.send,
                      label: 'Send',
                      onPressed: () => _openPage(const Send()),
                    ),
                    _actionButton(
                      icon: Icons.phone_android,
                      label: 'Load',
                      onPressed: () => _openPage(const Load()),
                    ),
                    _actionButton(
                      icon: Icons.swap_horiz,
                      label: 'Transfer',
                      onPressed: () => _openPage(const Transfer()),
                    ),
                    _actionButton(
                      icon: Icons.account_balance,
                      label: 'Borrow',
                      onPressed: () {
                        _openPage(
                          Borrow(
                            borrowedByProvider: _borrowedByProvider,
                            onLoanConfirmed: (provider, amount) {
                              setState(() {
                                _accountHandler.updateAccountBalance(
                                  _accountHandler.accountBalance + amount,
                                );
                                _accountHandler.transactionHistory(
                                  'Borrowed \$${amount.toStringAsFixed(2)} from '
                                  '$provider',
                                );
                                _borrowedByProvider[provider] =
                                    (_borrowedByProvider[provider] ?? 0) +
                                    amount;
                              });
                            },
                          ),
                        );
                      },
                    ),
                    _actionButton(
                      icon: Icons.trending_up,
                      label: 'Invest',
                      onPressed: () => _openPage(const Invest()),
                    ),
                    _actionButton(
                      icon: Icons.card_giftcard,
                      label: 'Rewards',
                      onPressed: () => _openPage(const Rewards()),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 28.h),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: Colors.blueGrey.shade300, width: 2.w),
              ),
              padding: EdgeInsets.all(18.r),
              child: Column(
                children: [
                  Text(
                    'About',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontFamily: 'Montserrat',
                      color: Colors.blueGrey.shade300,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'AjiCash is a convenient e-wallet designed to make everyday money tasks '
                    'simple and accessible. Check your balance, send money to others, transfer '
                    'funds, and buy mobile load from one dashboard. You can also explore '
                    'borrowing options, investment features, and rewards.',
                    style: TextStyle(
                      fontSize: 15.sp,
                      height: 1.4,
                      color: Colors.blueGrey.shade300,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 14.h),
                  Image.asset(
                    'images/koala.png',
                    width: 150.w,
                    height: 150.w,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(
              fontFamily: 'Montserrat',
              color: Colors.blueGrey.shade500,
            ),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: Colors.blueGrey.shade500, width: 2),
            ),
          ),
          child: NavigationBar(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            indicatorColor: Colors.blueGrey.shade100,
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              if (index == 0) {
                setState(() => _selectedIndex = 0);
              } else if (index == 1) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TransactionHistory()),
                );
              } else if (index == 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Profile()),
                );
              }
            },
            destinations: [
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
