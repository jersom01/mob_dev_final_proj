import 'package:flutter_test/flutter_test.dart';
import 'package:mob_dev_final_proj/controller/account_handler.dart';

void main() {
  final account = AccountHandler();

  setUp(() {
    account.updateAccountBalance(0);
  });

  test('does not debit or record a transaction when balance is zero', () {
    final transactionCount = account.getTransactionHistory().length;

    expect(account.debitAccountBalance(1, 'Send \$1.00'), isFalse);
    expect(account.accountBalance, 0);
    expect(account.getTransactionHistory(), hasLength(transactionCount));
  });

  test('does not allow a debit greater than the available balance', () {
    account.updateAccountBalance(5);
    final transactionCount = account.getTransactionHistory().length;

    expect(account.debitAccountBalance(6, 'Mobile load \$6.00'), isFalse);
    expect(account.accountBalance, 5);
    expect(account.getTransactionHistory(), hasLength(transactionCount));
  });

  test('debits the balance and records a successful transaction', () {
    account.updateAccountBalance(10);
    final transactionCount = account.getTransactionHistory().length;

    expect(account.debitAccountBalance(4, 'Mobile load \$4.00'), isTrue);
    expect(account.accountBalance, 6);
    expect(account.getTransactionHistory(), hasLength(transactionCount + 1));
    expect(
      account.getTransactionHistory().last['information'],
      'Mobile load \$4.00',
    );
  });
}
