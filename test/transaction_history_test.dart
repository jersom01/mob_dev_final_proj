// ignore: deprecated_member_use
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

    for (final provider in [
      'AjiLoan',
      'LoanCheetah',
      'Leave me a Loan',
    ]) {
      await tester.ensureVisible(find.text(provider));
      await tester.tap(find.text(provider));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).first,
        'test@gmail.com',
      );
      await tester.enterText(find.byType(TextField).last, '500');

      await tester.tap(find.text('Review loan'));
      await tester.pumpAndSettle();

      expect(
        account.getTransactionHistory(),
        hasLength(
          initialCount +
              ['AjiLoan', 'LoanCheetah', 'Leave me a Loan']
                  .indexOf(provider),
        ),
      );

      await tester.tap(find.text('Confirm loan'));
      await tester.tap(
        find.text('Confirm loan'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(
        account.getTransactionHistory().last['information'],
        'Borrowed \$500.00 from $provider',
      );
    }

    expect(account.accountBalance, 1500);
    expect(
      account.getTransactionHistory(),
      hasLength(initialCount + 3),
    );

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

    await tester.enterText(
      find.byType(TextField).first,
      'test@gmail.com',
    );

    for (final amount in ['NaN', 'Infinity', '0', '50001']) {
      await tester.enterText(find.byType(TextField).last, amount);
      await tester.tap(find.text('Review loan'));
      await tester.pump();

      expect(
        account.getTransactionHistory(),
        hasLength(count),
      );
      expect(account.accountBalance, 0);
    }

    await tester.tapAt(const Offset(4, 400));
    await tester.pumpAndSettle();

    expect(find.text('Review loan'), findsNothing);
    expect(account.getTransactionHistory(), hasLength(count));
  });

  testWidgets('redeems a valid code once and rejects invalid or reused codes', (
    tester,
  ) async {
    account.updateAccountBalance(20);
    final count = account.getTransactionHistory().length;

    await tester.pumpWidget(app(const Rewards()));
    await tester.pumpAndSettle();

    // Invalid code.
    await tester.enterText(
      find.byType(TextFormField),
      'NOTACODE',
    );
    await tester.tap(find.text('Review redemption'));
    await tester.pumpAndSettle();

    expect(
      find.text('That reward code is not valid.'),
      findsOneWidget,
    );
    expect(account.accountBalance, 20);

    // Valid code.
    await tester.enterText(find.byType(TextFormField), 'aji5');
    await tester.tap(find.text('Review redemption'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Redeem AJI5 for \$5.00'),
      findsOneWidget,
    );

    await tester.tap(find.text('Confirm redemption'));
    await tester.pumpAndSettle();

    expect(account.accountBalance, 25);
    expect(
      account.getTransactionHistory(),
      hasLength(count + 1),
    );
    expect(
      account.getTransactionHistory().last['information'],
      'Redeemed \$5.00 with code AJI5',
    );

    // Reused code.
    ScaffoldMessenger.of(
      tester.element(find.byType(Rewards)),
    ).hideCurrentSnackBar();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'AJI5');
    await tester.tap(find.text('Review redemption'));
    await tester.pumpAndSettle();

    expect(
      find.text('This code has already been redeemed.'),
      findsOneWidget,
    );
    expect(account.accountBalance, 25);
    expect(
      account.getTransactionHistory(),
      hasLength(count + 1),
    );

    // Check transaction history.
    await tester.tap(find.text('Transaction'));
    await tester.pumpAndSettle();

    expect(find.text('Redeemed code AJI5'), findsOneWidget);
    expect(find.text('+\$5.00'), findsOneWidget);
  });

  testWidgets('kiosk cash-in credits the wallet only after payment', (
    tester,
  ) async {
    account.updateAccountBalance(0);
    final count = account.getTransactionHistory().length;

    await tester.pumpWidget(app(const Deposit()));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);

    await tester.ensureVisible(fields.first);
    await tester.enterText(fields.first, '9999');

    await tester.ensureVisible(fields.last);
    await tester.enterText(fields.last, '500');

    await tester.tap(find.text('Review cash payment'));
    await tester.pumpAndSettle();

    expect(
      find.text('Enter the AjiCash account ID shown above.'),
      findsOneWidget,
    );
    expect(account.accountBalance, 0);

    // Enter the correct account ID.
    await tester.ensureVisible(fields.first);
    await tester.enterText(fields.first, account.accountId);

    await tester.tap(find.text('Review cash payment'));
    await tester.pumpAndSettle();

    expect(
      account.getTransactionHistory(),
      hasLength(count),
    );

    // Cancel payment.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(account.accountBalance, 0);

    // Confirm payment.
    await tester.tap(find.text('Review cash payment'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm cash payment'));
    await tester.pumpAndSettle();

    expect(account.accountBalance, 500);
    expect(
      account.getTransactionHistory(),
      hasLength(count + 1),
    );
    expect(
      account.getTransactionHistory().last['information'],
      'Deposited \$500.00',
    );
  });

  for (final isTransfer in [false, true]) {
    final review = isTransfer ? 'Review transfer' : 'Review send';
    final confirm = isTransfer ? 'Confirm transfer' : 'Confirm send';

    for (final balance in [0.0, 100.0]) {
      testWidgets('$review is visible and handles a $balance balance', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        account.updateAccountBalance(balance);
        final count = account.getTransactionHistory().length;

        await tester.pumpWidget(
          app(isTransfer ? const Transfer() : const Send()),
        );
        await tester.pumpAndSettle();

        expect(find.text(review).hitTestable(), findsOneWidget);

        if (isTransfer) {
          await tester.tap(
            find.byType(DropdownButtonFormField<String>),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text('BPI').last);
          await tester.pumpAndSettle();
        }

        final fields = find.byType(TextFormField);

        await tester.enterText(
          fields.at(0),
          isTransfer ? '1234567890' : 'Juan',
        );

        await tester.ensureVisible(fields.at(1));
        await tester.enterText(fields.at(1), '25');

        await tester.tap(find.text(review));
        await tester.pumpAndSettle();

        final confirmButton = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, confirm),
        );

        if (balance == 0) {
          expect(confirmButton.onPressed, isNull);
          expect(
            find.textContaining('Insufficient balance'),
            findsOneWidget,
          );
          expect(
            account.getTransactionHistory(),
            hasLength(count),
          );
        } else {
          await tester.tap(find.text(confirm));
          await tester.pumpAndSettle();

          expect(account.accountBalance, 75);
          expect(
            account.getTransactionHistory(),
            hasLength(count + 1),
          );

          expect(
            account.getTransactionHistory().last['information'],
            isTransfer
                ? 'Sent \$25.00 to BPI account ending in 7890'
                : 'Sent \$25.00 to Juan',
          );
        }
      });
    }
  }

  // Transaction navigation tests.
  for (final screen in <Widget>[
    const Deposit(),
    const Send(),
    const Load(),
    const Transfer(),
    const AjInvest(),
    const Rewards(),
    const Profile(),
  ]) {
    testWidgets(
      'Transaction navigation from ${screen.runtimeType}',
      (tester) async {
        await tester.pumpWidget(app(screen));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Transaction').last);
        await tester.pumpAndSettle();

        expect(
          find.byType(TransactionHistory),
          findsOneWidget,
        );

        await tester.tap(find.text('Transaction').last);
        await tester.pumpAndSettle();

        expect(
          find.byType(TransactionHistory),
          findsOneWidget,
        );
      },
    );
  }
}