import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mob_dev_final_proj/controller/account_handler.dart';
import 'package:mob_dev_final_proj/main.dart';
import 'package:mob_dev_final_proj/navbar/transaction_history.dart';
import 'package:mob_dev_final_proj/navbar/profile.dart';
import 'package:mob_dev_final_proj/dashboard_screens/deposit.dart';
import 'package:mob_dev_final_proj/dashboard_screens/send.dart';
import 'package:mob_dev_final_proj/dashboard_screens/load.dart';
import 'package:mob_dev_final_proj/dashboard_screens/transfer.dart';
import 'package:mob_dev_final_proj/dashboard_screens/ajinvest.dart';
import 'package:mob_dev_final_proj/dashboard_screens/rewards.dart';

Widget app(Widget screen) => ScreenUtilInit(
  designSize: const Size(390, 844),
  fontSizeResolver: FontSizeResolvers.height,
  builder: (context, child) => MaterialApp(home: screen),
);

void main() {
  final account = AccountHandler();

  testWidgets('shows empty history and shared balance', (tester) async {
    account.updateAccountBalance(42.5);
    await tester.pumpWidget(app(const TransactionHistory()));
    await tester.pumpAndSettle();
    expect(find.text('\$42.50'), findsOneWidget);
    expect(find.text('0 transactions'), findsOneWidget);
    expect(find.text('No transactions yet'), findsOneWidget);
  });

  testWidgets('shows recorded transactions newest first', (tester) async {
    account.updateAccountBalance(100);
    account.transactionHistory('Deposited \$100.00');
    account.debitAccountBalance(20, 'Sent \$20.00 to Juan');
    account.debitAccountBalance(5, 'Mobile load \$5.00 for 09123456789');
    await tester.pumpWidget(app(const TransactionHistory()));
    await tester.pumpAndSettle();
    expect(find.text('\$75.00'), findsOneWidget);
    expect(find.text('3 transactions'), findsOneWidget);
    expect(find.text('+\$100.00'), findsOneWidget);
    expect(find.text('-\$20.00'), findsOneWidget);
    expect(find.text('-\$5.00'), findsOneWidget);
    expect(find.text('Sent to Juan'), findsOneWidget);
    expect(find.text('09123456789'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Mobile Load')).dy,
      lessThan(tester.getTopLeft(find.text('Deposit')).dy),
    );
  });

  testWidgets('loans record once for each provider and appear in history', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    account.updateAccountBalance(0);
    final initialCount = account.getTransactionHistory().length;
    await tester.pumpWidget(app(const MyWidget()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Borrow'));
    await tester.tap(find.text('Borrow'));
    await tester.pumpAndSettle();

    for (final provider in ['AjiLoan', 'LoanCheetah', 'Leave me a Loan']) {
      await tester.ensureVisible(find.text(provider));
      await tester.tap(find.text(provider));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'test@gmail.com');
      await tester.enterText(find.byType(TextField).last, '500');
      await tester.tap(find.text('Confirm'));
      await tester.tap(find.text('Confirm'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(
        account.getTransactionHistory().last['information'],
        'Borrowed \$500.00 from $provider',
      );
    }
    expect(account.accountBalance, 1500);
    expect(account.getTransactionHistory(), hasLength(initialCount + 3));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transaction'));
    await tester.pumpAndSettle();
    expect(find.text('Borrowed from AjiLoan'), findsOneWidget);
    expect(find.text('Borrowed from LoanCheetah'), findsOneWidget);
    expect(find.text('Borrowed from Leave me a Loan'), findsOneWidget);
    expect(find.text('+\$500.00'), findsNWidgets(3));
  });

  testWidgets('invalid and cancelled loans do not create records', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    account.updateAccountBalance(0);
    final count = account.getTransactionHistory().length;
    await tester.pumpWidget(app(const MyWidget()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Borrow'));
    await tester.tap(find.text('Borrow'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AjiLoan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'test@gmail.com');
    for (final amount in ['NaN', 'Infinity', '0', '50001']) {
      await tester.enterText(find.byType(TextField).last, amount);
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(account.getTransactionHistory(), hasLength(count));
      expect(account.accountBalance, 0);
    }
    await tester.tapAt(const Offset(4, 400));
    await tester.pumpAndSettle();
    expect(find.text('Confirm'), findsNothing);
    expect(account.getTransactionHistory(), hasLength(count));
  });

  for (final screen in <Widget>[
    const Deposit(),
    const Send(),
    const Load(),
    const Transfer(),
    const AjInvest(),
    const Rewards(),
    const Profile(),
  ]) {
    testWidgets('Transaction navigation from ${screen.runtimeType}', (
      tester,
    ) async {
      await tester.pumpWidget(app(screen));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transaction').last);
      await tester.pumpAndSettle();
      expect(find.byType(TransactionHistory), findsOneWidget);
      await tester.tap(find.text('Transaction').last);
      await tester.pumpAndSettle();
      expect(find.byType(TransactionHistory), findsOneWidget);
    });
  }
}
