// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../aji_cash_page.dart';
import '../controller/account_handler.dart';

class Rewards extends StatefulWidget {
  const Rewards({super.key});

  @override
  State<Rewards> createState() => _RewardsState();
}

class _RewardsState extends State<Rewards> {
  final _account = AccountHandler();
  final _codeController = TextEditingController();
  String? _error;

  String _credit(double amount) => '\$${amount.toStringAsFixed(2)}';

  /// Validates the entered code, then asks for confirmation.
  Future<void> _reviewRedemption() async {
    final code = AccountHandler.normalizeCode(_codeController.text);
    if (code.isEmpty) {
      setState(() => _error = 'Enter a reward code.');
      return;
    }
    final credit = AccountHandler.creditForCode(code);
    if (credit == null) {
      setState(() => _error = 'That reward code is not valid.');
      return;
    }
    if (_account.isCodeRedeemed(code)) {
      setState(() => _error = 'This code has already been redeemed.');
      return;
    }
    setState(() => _error = null);

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Redemption preview'),
            content: Text(
              'Redeem $code for ${_credit(credit)} in wallet credit.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (ModalRoute.of(dialogContext)?.isCurrent == true) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Confirm redemption'),
              ),
            ],
          ),
    );
    if (!mounted || confirmed != true) return;

    final redeemed = _account.redeemCode(code);
    if (redeemed) {
      _codeController.clear();
      setState(() => _error = null);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          redeemed
              ? '${_credit(credit)} added to your wallet.'
              : 'Unable to redeem this reward.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final foreground = Colors.blueGrey.shade100;
    final hint = TextStyle(color: Colors.blueGrey.shade500, fontSize: 13);
    return AjiCashPage(
      title: 'Rewards',
      bottomAction: ReviewButton(
        label: 'Review redemption',
        onPressed: _reviewRedemption,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Redeem a reward code',
            style: TextStyle(
              color: foreground,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter a code to add wallet credit. Each code works once.',
            style: TextStyle(color: foreground),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            style: TextStyle(color: foreground, fontSize: 16),
            decoration: InputDecoration(
              labelText: 'Reward code',
              hintText: 'e.g. AJI5',
              labelStyle: TextStyle(color: foreground),
              hintStyle: hint,
              errorText: _error,
              errorMaxLines: 2,
              filled: true,
              fillColor: Colors.blueGrey.shade900,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blueGrey.shade700),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blueGrey.shade700),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.blueGrey.shade300),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Available codes',
            style: TextStyle(
              color: foreground,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          for (final entry in AccountHandler.rewardCodes.entries) ...[
            ListTile(
              tileColor: Colors.blueGrey.shade900,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: Icon(Icons.card_giftcard_outlined, color: foreground),
              title: Text(entry.key, style: TextStyle(color: foreground)),
              subtitle: Text(
                '${_credit(entry.value)} wallet credit',
                style: TextStyle(color: foreground),
              ),
              trailing: Text(
                _account.isCodeRedeemed(entry.key) ? 'Redeemed' : 'Ready',
                style: TextStyle(
                  color:
                      _account.isCodeRedeemed(entry.key)
                          ? Colors.blueGrey.shade500
                          : Colors.green.shade300,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
