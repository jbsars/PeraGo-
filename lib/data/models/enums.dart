enum AccountKind {
  cash,
  debit,
  bank,
  ewallet,
  creditCard,
  loan,
  asset,
  usStock,
  phStock,
  crypto,
}

enum TxType {
  expense,
  income,
  transfer,
  cardPayment,
  loanPayment,
  installmentPayment,
  goalDeposit,
  goalWithdrawal,
  debtBorrow,
  debtPayment,
  receivableAdvance,
  receivableCollection,
  splitSettlementIn,
  splitSettlementOut,
  balanceAdjustment,
}

bool txIsExpenseLike(TxType t) => t == TxType.expense ||
    t == TxType.cardPayment ||
    t == TxType.loanPayment ||
    t == TxType.installmentPayment ||
    t == TxType.debtPayment;

bool txIsIncomeLike(TxType t) =>
    t == TxType.income || t == TxType.receivableCollection;

enum CategoryKind { expense, income }

enum BudgetPeriod { daily, weekly, biweekly, monthly, yearly }

enum BudgetAmountType { fixed, percentOfIncome }

enum RecurrenceFrequency {
  daily,
  weekly,
  biweekly,
  twiceMonthly,
  quarterly,
  monthly,
  yearly,
}

enum RecurrenceKind { expense, income }

enum InterestType { flat, reducingBalance }

enum ReceivableInterestType { none, oneTime, monthly }

enum DebtDirection { debt, receivable }

enum SplitPaidBy { me, other }

enum HomeSection {
  summary,
  activityChart,
  upcoming,
  cardDues,
  forecast,
  budgets,
  goals,
  debts,
  recent,
}

enum AppearanceMode { system, light, dark }

enum AppLanguage { english, filipino }

enum PlusButtonAction { expense, income, transfer, chat }
