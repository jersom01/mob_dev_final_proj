# AjiCash — Project Documentation

A Flutter e-wallet app prototype with a mobile dashboard, demo money-movement flows,
and a shared in-memory account handler.

## Quick start

```powershell
flutter pub get          # install dependencies
flutter run              # run on a connected device/emulator
flutter run -d chrome    # run in the browser
flutter test             # run unit tests
flutter analyze          # static analysis
```

> **Contributors and their AI agents:** read `AGENTS.md` at the repo root before
> editing any feature file. It defines file ownership, the money-flow rule, UI
> conventions, and verification steps.

## Tech stack

| Item | Version / value |
|---|---|
| Framework | Flutter 3.47.5 (stable) |
| Dart SDK | `^3.7.2` (toolchain ships Dart 3.13.4) |
| Key package | `flutter_screenutil: ^5.9.3` (responsive sizing: `.w`, `.h`, `.sp`, `.r`) |
| Other deps | `cupertino_icons`, `flutter_test`, `flutter_lints` |
| Design size | `390 x 844` (via `ScreenUtilInit`) |
| App version | `1.0.0+1` |

## Project structure

```
lib/
├── main.dart                     # App entry, dashboard, navigation, action buttons
├── aji_cash_page.dart            # Shared Scaffold + AppBar + bottom NavigationBar for subpages
├── controller/
│   └── account_handler.dart      # Singleton account state, balance debits, transaction log
├── dashboard_screens/
│   ├── deposit.dart              # Deposit funds flow (form + balance update)
│   ├── send.dart                 # Send money flow (form + preview + debit)
│   ├── load.dart                 # Mobile load purchase flow (form + preview + debit)
│   ├── transfer.dart             # Transfer funds flow (form + debit)
│   ├── borrow.dart               # Loan providers, Gmail check, per-provider limit
│   ├── invest.dart               # Placeholder page
│   └── rewards.dart              # Placeholder page
└── navbar/
    ├── profile.dart              # Profile page (placeholder body)
    └── transaction_history.dart  # Transaction page (placeholder body)

test/controller/account_handler_test.dart   # Unit tests for balance/debit rules
fonts/  images/                              # Bundled assets (see pubspec.yaml)
```

## Features

- **Dashboard** — shows the demo account balance and a Deposit button; a responsive
  grid of action buttons (Send, Load, Transfer, Borrow, Invest, Rewards); bottom
  navigation for Home / Transaction / Profile.
- **Send** — recipient, amount and optional note; preview dialog confirms before
  debiting; updates balance and transaction history; shows a SnackBar result.
- **Load** — quick amount buttons (+₱10/20/50/100/500) that add into the amount
  field, a Clear button, phone-number validation (8–15 digits), a live
  "balance after load" preview, and a **Confirm load** button that debits the demo
  balance and records the transaction (same rule as Transfer).
- **Borrow** — three providers (AjiLoan, LoanCheetah, Leave me a Loan); validates a
  Gmail address and enforces a 50,000 per-provider cap; confirmed loans add to the
  balance and record a loan transaction via `onLoanConfirmed`.
- **Transfer** — *cash-out to your own account*: choose a destination (bank account
  or other e-wallet), enter an amount, and move funds out of the AjiCash balance.
  Distinct from Send, which pays another person.
- **Deposit** — *GCash-style cash-in*: choose a method (over the counter or bank
  transfer). Over-the-counter shows a generated reference code and payment steps
  (go to an outlet, present the code, pay cash), then "I have paid" credits the demo
  balance; bank transfer shows a demo account number instead. This is how the zero
  starting balance is seeded.
- **Placeholders** — Invest, Rewards, Profile and Transaction
  History currently render an empty shared page body.

### Feature boundaries (why three similar-looking flows exist)

| Feature | Direction | Counterparty | Extra field |
|---|---|---|---|
| Send | Out | Another person | Optional note |
| Transfer | Out | Your own bank / e-wallet | Destination selector |
| Deposit | In | Cash outlet / your bank | Method selector, reference code + balance preview |

All three share the same `AccountHandler` balance and transaction log, and all show
a SnackBar result, but each models a different real-world action.

## Architecture notes

- `AccountHandler` is a **factory singleton** (`AccountHandler() => _demoUser`). Every
  screen shares the same in-memory account: ID `0001`, holder "John Michael Suresca",
  type "Savings", balance starting at `0.0`.
- `updateAccountBalance` / `debitAccountBalance` reject negative, non-finite or
  insufficient amounts; successful debits append an unmodifiable transaction record
  with a timestamp. `getTransactionHistory()` returns an unmodifiable copy.
- All feature pages are pushed with `Navigator.push` from the dashboard and use
  `AjiCashPage` as a common layout shell. `main.dart` calls `setState` after a page
  pops so the balance displayed on the dashboard refreshes.
- Money movement is simulated locally: no network calls, no persistence, no real
  payments. Feature pages no longer show "demo only" disclaimers.
- **Text scaling:** `ScreenUtilInit` uses `fontSizeResolver: FontSizeResolvers.height`.
  ScreenUtil 5.9.3 otherwise resolves `.sp` by *width*, which makes text ~2.7x too
  large in a wide desktop/browser window (design width is only 390px). Height-based
  resolution keeps `.sp` text at design size while `.w`/`.h` still adapt the layout.

## Android build configuration

| File | Value |
|---|---|
| `android/settings.gradle.kts` | AGP `8.11.1`, Kotlin Gradle Plugin `2.2.20` |
| `android/app/build.gradle.kts` | Java 11 compile options, SDK versions from Flutter |
| `android/local.properties` | `flutter.sdk=C:\\flutter` |
| `android/gradle/wrapper/gradle-wrapper.properties` | **currently `gradle-9.7.1-bin.zip` (uncommitted change)** |

**Version compatibility warning:** Kotlin 2.2.20 and AGP 8.11.1 support Gradle up to
**8.14.x**. Gradle 9.7.1 is outside that range and will break Android sync/build.
Pick one of:

1. Revert the wrapper to `gradle-8.14-all.zip` — the known-good pairing with the
   current AGP/KGP (already cached locally).
2. Upgrade fully to Flutter 3.47.5 defaults: Gradle **9.3.1**, AGP **9.1.0**, KGP
   **2.4.0** (9.7.1 is newer than even those templates support).

Also ensure the IDE/terminal uses JDK 21 via `JAVA_HOME` — the `PATH` `java` on this
machine is 1.8, which is too old for Gradle 9.

## Contributors

| Contributor | Contributions |
|---|---|
| Aji | Borrow and Send screens/flows |
| IR | Transfer, Borrow, Deposit and Load screens/flows |
| Krissy | Transaction History and Profile screens |
| Kobe | Invest and Rewards screens |

_Additional contributors can be added here as needed._

## Known issues / cleanup

- `pubspec.yaml` line 67 uses `asset: fonts\FasterOne-Regular.ttf` with a Windows
  backslash. Change to `fonts/FasterOne-Regular.ttf` for cross-platform builds.
- Balance starts at `0`; Deposit and Borrow are the two ways to seed it before
  using Send, Load, or Transfer.
- Transaction History and Profile pages are empty placeholders.
- `flutter analyze` currently reports **no issues**.
