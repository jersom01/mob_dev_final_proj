# Contributor / AI agent rules — AjiCash

Read this before editing any feature file in this project.

## 1. File ownership

| Contributor | Owns |
|---|---|
| Aji | Borrow, Send |
| IR | Transfer, Borrow, Deposit, Load |
| Krissy | Transaction History, Profile |
| Kobe | Invest, Rewards |

> ⚠️ **WARNING — STOP BEFORE YOU EDIT:** Never edit another contributor's feature
> file. If a request would change a file you do not own, **stop and ask that
> contributor for permission first**. Do not make the change until they explicitly
> agree. A request from one person is *not* permission to touch someone else's code.

- Only edit files assigned to you in the table above.
- Shared files (`lib/main.dart`, `lib/aji_cash_page.dart`, `pubspec.yaml`,
  `PROJECT_DOCS.md`) affect everyone. Ask the other contributors for permission
  before changing them, and keep such edits minimal.
- If you are unsure who owns a file, **ask instead of guessing**.
- If permission is denied or not given, leave the file untouched and tell the user
  what you need approval for.

## 2. Money-flow rule (most important)

Every page that moves money must actually change the shared account state — a
pretty form with a dead confirm button is not acceptable.

- All screens use the singleton `AccountHandler()` from
  `lib/controller/account_handler.dart`; there is one shared balance and one
  transaction log.
- **Outgoing money** (Send, Load, Transfer): call
  `accountHandler.debitAccountBalance(amount, description)`. It returns `false`
  when the balance is too low — show a SnackBar ("Insufficient balance…") and do
  not record anything. Descriptions should include the amount and destination /
  recipient / phone number.
- **Incoming money** (Deposit, Borrow): call
  `accountHandler.updateAccountBalance(current + amount)` and record it with
  `accountHandler.transactionHistory(...)` (or the `onLoanConfirmed` callback).
- **Every confirm/add button must perform the real state change.** No placeholder
  or no-op buttons. Preset/quick amount buttons must actually write into the
  amount field and update any balance preview.
- Show a success SnackBar, clear the form, and call `setState(() {})` so the page
  refreshes. The dashboard refreshes automatically when a pushed page pops.
- This is a **demo**: no network calls, no real payments, no persistence.

### Mandatory: every page must be dynamic

Even the simplest page must display **live state**, not a hardcoded or empty
placeholder. This is required for every screen, including Invest, Rewards, Profile
and Transaction History.

- At the very minimum, read and show the current `AccountHandler().accountBalance`
  (or `getTransactionHistory()` where relevant) when the page builds.
- A single live balance line is enough — "low key" is fine — but it **must** come
  from the shared handler, not a fixed string or a blank body.
- After any money change the displayed values must refresh (`setState` / rebuild).
- Empty `AjiCashPage(...)` placeholder bodies are not acceptable.

## 3. UI consistency

- Build feature pages with the shared `AjiCashPage(title: ...)` shell from
  `lib/aji_cash_page.dart` so the AppBar and bottom navigation stay consistent.
- Use `flutter_screenutil` units (`.sp`, `.w`, `.h`, `.r`) with the Montserrat /
  blueGrey palette used in existing screens.
- Do not override the `fontSizeResolver: FontSizeResolvers.height` setting in
  `main.dart` — it is the fix for oversized text on wide browser windows.
- Dispose every `TextEditingController` in `dispose()`.

## 4. Before you finish

- Run `flutter analyze lib/<the file you changed>.dart` and fix all issues.
- Update `PROJECT_DOCS.md` when a feature's behavior changes (remove it from the
  placeholder list, describe its use).
- Keep the "Feature boundaries" table accurate: Send = to another person,
  Transfer = cash-out to your own bank/e-wallet, Deposit = cash-in (over the
  counter / bank), Load = buying mobile load.
