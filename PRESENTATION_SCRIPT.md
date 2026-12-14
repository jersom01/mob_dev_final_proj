# AjiCash: Five-Person Presentation Script

**Recording plan:** Each member records their own screen and voice while showing the running app and the source code. Put the five recordings in the order below. Aim for **8:45 total** and keep the final video under **10:00**. Skip typing pauses, app startup, and file searches by opening the listed files before recording.

| Presenter | Assigned contribution and app demo | Code to explain | Clip target |
|---|---|---|---|
| JM | Home and Deposit | Dashboard navigation and kiosk payment | 1:45 |
| Kobe | Send and Borrow | Recipient checks, provider limits, and balance updates | 1:45 |
| IR | Transfer and Load | Bank and phone inputs, payment previews, and wallet debits | 1:50 |
| Aji | Transaction History and Profile | Shared account data, sorting, and record display | 1:35 |
| Krissy | AjInvest and Rewards | Standalone investment form and reward redemption | 1:50 |

**Contribution statements:** Each speaker’s assigned modules are named in their spoken lines. Show the corresponding code and explain how it produces the result shown in the demo. If asked who implemented a specific change, describe your own work accurately.

**Demo setup:** The amounts assume the same app session, starting at $0.00. If recording separately, replay the preceding actions off camera to reach the right balance, transaction history, and rewards points. Bracketed text is an on-screen cue. Use **Home** to return to the dashboard, or the back arrow on Borrow.

## 1. JM — Home Dashboard and Deposit

**User flow:** Launch app → Home Dashboard → Deposit → Enter account ID and cash-in amount → Review cash payment → Confirm cash payment → Home.

[Open AjiCash. Point to the feature buttons and bottom navigation, then tap **Review wallet**.]

“Good day, everyone. We’re presenting AjiCash, a Flutter e-wallet prototype. I’m JM, and my contribution covers the Home Dashboard and the Deposit flow. The dashboard shows the wallet balance and gives us access to the main features. Our demo starts with an empty wallet, so let’s add funds.”

[Close the wallet summary. Open **Deposit** and point to the kiosk instructions.]

“To cash in, you go to a convenience store and choose AjiCash on the payment kiosk. You enter your wallet account ID and the amount, pay in cash, and keep your receipt. We’ll simulate those kiosk steps here.”

[Enter `0001` and `500`, then tap **Review cash payment**. Point to the account ID, cash amount, and balance after payment.]

“The preview shows which wallet will receive the money and how much cash to pay. Our balance doesn’t change until the payment is confirmed.”

[Tap **Confirm cash payment**, then **Home**. Point to the updated $500.00 balance.]

“That completes the kiosk demo. We now have $500.00 in our wallet.”

[Switch to `lib/main.dart`, then `lib/dashboard_screens/deposit.dart`. Show `_openPage`, `_reviewDeposit`, and `_confirmDeposit`.]

“In the dashboard, `_openPage` opens the selected feature and refreshes the balance when we come back. In Deposit, `_reviewDeposit` checks the account ID and amount before showing the preview. `_confirmDeposit` adds the funds and writes the history entry.”

“Kobe will show how to use that balance.”

## 2. Kobe — Send and Borrow

**User flow:** Home → Send → Review send → Confirm send → Home → Borrow → AjiLoan → Review loan → Confirm loan → Back to Home.

[Tap **Send**. Enter `demo_user` as the recipient and `100` as the amount while explaining the fields.]

“I’m Kobe, and my contribution covers Send and Borrow. On the Send screen, users enter a recipient and the amount they want to send. They can also add a note.”

[Tap **Review send**. Point to the recipient and amount in the preview.]

“The preview lets us double-check who will receive the money and how much we’re sending.”

[Tap **Confirm send**.]

“The app deducts $100.00 from our demo wallet, leaving $400.00. No real money is sent.”

[Tap **Home**, then **Borrow**. Point to the provider cards.]

“Borrow lists AjiLoan, LoanCheetah, and Leave me a Loan. I’ll choose AjiLoan and request $200.00 in demo funds.”

[Tap **AjiLoan**, enter `ajicash.demo@gmail.com` and `200`, then tap **Review loan**.]

“Before showing the preview, the app checks the Gmail address format, the amount, and the provider’s remaining limit.”

[Tap **Confirm loan**, then use the back arrow and point to the $600.00 balance on Home.]

“The demo loan brings the balance to $600.00. No email is sent and no real loan is issued.”

[Show `_confirmTransfer` in `lib/dashboard_screens/transfer.dart`, `_reviewLoan` in `lib/dashboard_screens/borrow.dart`, and `_recordLoan` in `lib/main.dart`.]

“Send calls `debitAccountBalance`, which checks the available funds before deducting money and recording the send. In Borrow, after `_reviewLoan` gets confirmation, `_recordLoan` adds the funds, logs the loan, and updates the amount borrowed from that provider.”

“Next, IR will demonstrate a bank transfer and a mobile load purchase.”

## 3. IR — Transfer and Load

**User flow:** Home → Transfer → Choose bank and enter details → Review transfer → Confirm transfer → Home → Load → Review purchase → Confirm purchase → Home.

[Open **Transfer** and tap the bank dropdown.]

“I’m IR, and my contribution covers bank Transfer and mobile Load. I’ll start with Transfer. Here, we choose a bank and enter the recipient’s account number. The demo supports BDO, BPI, EastWest Bank, China Bank, and UnionBank.”

[Choose **BPI**, enter account number `1234567890` and amount `50`, then tap **Review transfer**. Point to the bank, account number, and amount.]

“I’m sending $50.00 to a sample BPI account. Before confirming, I can check the bank and account number to make sure I entered them correctly.”

[Tap **Confirm transfer** and point to the remaining $550.00 balance.]

“Confirmation deducts $50.00 from our demo wallet, leaving $550.00. No real money goes to the bank.”

[Tap **Home**, then **Load**. Enter `09171234567` and `50`.]

“Load lets us buy prepaid mobile credit. I’ll enter a sample mobile number and a $50.00 load amount.”

[Tap **Review purchase** and point to the mobile number and amount. Tap **Confirm purchase**, then **Home**.]

“The preview lets me double-check the number. Confirming deducts another $50.00, leaving $500.00. No actual mobile load is purchased.”

[Show the bank list in `lib/dashboard_screens/transfer.dart`, then `_reviewPurchase` and `_confirmPurchase` in `lib/dashboard_screens/load.dart`.]

“Transfer is its own screen with its own bank list, account-number validation, and preview. Bank mode saves only its last four digits in history. In Load, the form validates the phone number and amount before `_reviewPurchase` shows the preview. After confirmation, `_confirmPurchase` uses `debitAccountBalance` to deduct the amount, record the purchase, and award points.”

“Aji will show where those transactions appear.”

## 4. Aji — Transaction History and Profile

**User flow:** Home → Transaction → Review recent activity → Profile → Home.

[From Home, tap **Transaction**. Point to the balance, then scroll through the five entries as you name them.]

“I’m Aji, and my contribution covers Transaction History and Profile. History shows our balance and recent activity, with the newest entry first. We can see the load purchase, the BPI transfer, the loan, the send, and the deposit.”

[Tap **Review activity** to show the transaction count and balance, then close it. Tap **Profile** and choose **Review profile**.]

“Review profile shows the demo account holder, account ID, and account type.”

[Show `lib/navbar/transaction_history.dart` and `lib/navbar/profile.dart`. Point to the sort and `_TransactionCard.fromRecord`.]

“Transaction History reads the shared `AccountHandler` records and sorts them newest first. `_TransactionCard.fromRecord` uses each record’s transaction type to decide which label, icon, and amount sign to display. Profile reads the same account data for its summary.”

[Close the profile summary and return the app to **Home**.]

“Krissy will show AjInvest and Rewards.”

## 5. Krissy — AjInvest and Rewards

**User flow:** Home → AjInvest → Choose company → Review investment → Confirm investment → Home → Rewards → Enter code → Review redemption → Confirm redemption → Home for closing.

[From Home, tap **AjInvest** and open the company dropdown.]

“I’m Krissy, and my contribution covers AjInvest and Rewards. AjInvest lets users try investing demo funds in fictional companies. I’ll choose KoaVolt Energy and enter $100.00.”

[Select **KoaVolt Energy**, enter `100`, and tap **Review investment**. Point to the company and amount.]

“The preview shows the company and the amount before we confirm. This is a simulation, so there’s no real investment.”

[Tap **Confirm investment** and point to the remaining $400.00 balance.]

“The app deducts $100.00 from the demo wallet and records the investment in Transaction History.”

[Return Home and open **Rewards**. Point to the code field and the list of demo codes.]

“Rewards now uses redeemable codes instead of points. I’ll enter the demo code AJI5, which is worth $5.00 in wallet credit.”

[Enter `AJI5` and tap **Review redemption**. Point to the code and amount in the preview.]

“The preview shows which code we’re redeeming and how much credit it adds before we confirm.”

[Tap **Confirm redemption**. Point to the updated status, then tap **Home** and point to the $405.00 balance.]

[Show `lib/dashboard_screens/rewards.dart`, then `redeemCode` in `lib/controller/account_handler.dart`.]

“AjInvest is its own screen with its own company dropdown and investment preview, so the debit flow records `Invested $X in <company>`. In Rewards, `redeemCode` normalizes the code, checks that it exists and hasn’t been used, then adds the credit and records the redemption in history.”

[Switch back to Home for the closing.]

“Redeeming the code brings our demo balance to $405.00. That concludes our AjiCash demo. Thank you.”
