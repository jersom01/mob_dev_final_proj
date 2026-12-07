import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AjiCashPage extends StatelessWidget {
  const AjiCashPage({
    super.key,
    required this.title,
    this.selectedIndex = 0,
    this.body,
  });

  final String title;
  final int selectedIndex;
  final Widget? body;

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
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
          ],
        ),
      ),
      body: body ?? const SizedBox.expand(),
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
              if (index == 0) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
              if (index == 1) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const _HistoryPage()),
                );
              }
              if (index == 2) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const _ProfilePage()),
                );
              }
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

class _HistoryPage extends StatelessWidget {
  const _HistoryPage();
  @override
  Widget build(BuildContext context) =>
      const AjiCashPage(title: 'Transaction', selectedIndex: 1);
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();
  @override
  Widget build(BuildContext context) =>
      const AjiCashPage(title: 'Profile', selectedIndex: 2);
}
