class AccountHandler {
  static final AccountHandler _demoUser = AccountHandler._();

  /// Demo reward codes and the wallet credit each one is worth.
  static const rewardCodes = <String, double>{
    'AJI5': 5.0,
    'WELCOME10': 10.0,
    'AJICASH20': 20.0,
  };

  String accountId;
  String accountHolderName;
  double accountBalance;
  String accountType;

  final List<Map<String, dynamic>> _transactionHistory = [];
  final Set<String> _redeemedCodes = {};

  factory AccountHandler() => _demoUser;

  /// Normalizes a user supplied code so it matches the keys of [rewardCodes].
  static String normalizeCode(String code) => code.trim().toUpperCase();

  /// The credit a [code] is worth, or null when the code is unknown.
  static double? creditForCode(String code) =>
      rewardCodes[normalizeCode(code)];

  AccountHandler._()
    : accountId = '0001',
      accountHolderName = 'John Michael Suresca',
      accountBalance = 0.0,
      accountType = 'Savings';

  void updateAccountDetails(Map<String, dynamic> details) {
    if (details.containsKey('accountHolderName')) {
      final value = details['accountHolderName'];
      if (value is! String || value.trim().isEmpty) {
        throw ArgumentError('accountHolderName must be a non-empty String');
      }
      accountHolderName = value.trim();
    }

    if (details.containsKey('accountHolder')) {
      final value = details['accountHolder'];
      if (value is! String || value.trim().isEmpty) {
        throw ArgumentError('accountHolder must be a non-empty String');
      }
      accountHolderName = value.trim();
    }

    if (details.containsKey('accountBalance')) {
      final value = details['accountBalance'];
      if (value is! num) {
        throw ArgumentError('accountBalance must be a number');
      }
      updateAccountBalance(value.toDouble());
    }

    if (details.containsKey('accountType')) {
      final value = details['accountType'];
      if (value is! String || value.trim().isEmpty) {
        throw ArgumentError('accountType must be a non-empty String');
      }
      accountType = value.trim();
    }
  }

  double updateAccountBalance(double newBalance) {
    if (!newBalance.isFinite || newBalance < 0) {
      throw ArgumentError('Account balance must be a non-negative number');
    }

    accountBalance = newBalance;
    return accountBalance;
  }

  void transactionHistory(String transactionInformation) {
    if (transactionInformation.trim().isEmpty) {
      throw ArgumentError('transactionInformation must be a non-empty String');
    }

    _addTransaction(transactionInformation);
  }

  bool debitAccountBalance(
    double amount,
    String transactionInformation,
  ) {
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError('Debit amount must be a positive finite number');
    }
    if (transactionInformation.trim().isEmpty) {
      throw ArgumentError('transactionInformation must be a non-empty String');
    }
    if (amount > accountBalance) return false;

    accountBalance -= amount;
    _addTransaction(transactionInformation);
    return true;
  }

  /// Whether [code] has already been redeemed on this account.
  bool isCodeRedeemed(String code) =>
      _redeemedCodes.contains(normalizeCode(code));

  /// Credits the wallet with the value of [code].
  ///
  /// Returns false when the code is unknown or has already been redeemed.
  bool redeemCode(String code) {
    final normalized = normalizeCode(code);
    final credit = rewardCodes[normalized];
    if (credit == null || _redeemedCodes.contains(normalized)) return false;

    final newBalance = accountBalance + credit;
    if (!newBalance.isFinite) return false;

    _redeemedCodes.add(normalized);
    accountBalance = newBalance;
    _addTransaction(
      'Redeemed \$${credit.toStringAsFixed(2)} with code $normalized',
    );
    return true;
  }

  void _addTransaction(String transactionInformation) {
    _transactionHistory.add({
      'accountId': accountId,
      'information': transactionInformation.trim(),
      'timestamp': DateTime.now(),
    });
  }

  List<Map<String, dynamic>> getTransactionHistory() {
    return List<Map<String, dynamic>>.unmodifiable(
      _transactionHistory.map(
        (transaction) => Map<String, dynamic>.unmodifiable(transaction),
      ),
    );
  }
}
