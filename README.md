# PeraGo

A comprehensive personal finance app built with Flutter, covering expense/income
tracking, multi-account wallets (cash, bank, credit cards, loans, assets,
stocks, crypto), category budgets, savings goals, debt and receivable
tracking, local (offline) bill splitting, recurring transactions and
installment plans, reports and cashflow forecasting, a customizable Home
dashboard, an offline rule-based "Tarsi" chat assistant and coaching lessons,
money tools (currency conversion, invoice generator, Philippine tax
calculator), notes/shopping lists/warranty tracking, and full local JSON/CSV
backup and restore.

## Architecture

- **State/persistence**: a single `AppStore` (`lib/state/app_store.dart`)
  holds all app data in memory and persists it as one JSON document per
  local profile (`lib/data/repositories/local_store.dart`), which also
  doubles as the full-fidelity backup format. Up to 4 local profiles are
  supported.
- **Models**: `lib/data/models/` — plain Dart classes with manual
  `toJson`/`fromJson`, no code generation required.
- **Features**: `lib/features/` is organized by domain (wallet, transactions,
  budgets, goals, debts, splitting, reports, tarsi, tools, settings, etc.),
  each with its own screens.

## Tarsi Cloud

The core app works fully offline and does not require an account. Tarsi
Cloud (profile sync, Shared Groups, Cloud bill splitting, Cloud AI) is an
optional subscription layer that requires a hosted backend; this build ships
the Cloud screens as clearly-labeled, disabled placeholders since no backend
is configured here.

## Getting started

```
flutter pub get
flutter run
```

Targets iOS and Android (`flutter create --platforms=android,ios`). Some
features are iPhone-only per the product spec (on-device receipt OCR, Apple
Intelligence assistance, dictation) and are guarded appropriately at the UI
level where platform-specific.
