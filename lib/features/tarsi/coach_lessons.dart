class CoachLesson {
  final String id;
  final String title;
  final String summary;
  final String content;
  final bool foundation;
  const CoachLesson({required this.id, required this.title, required this.summary, required this.content, this.foundation = true});
}

const kCoachLessons = <CoachLesson>[
  CoachLesson(
    id: 'budget-50-30-20',
    title: 'Realistic 50/30/20 Budgeting',
    summary: 'Split income into needs, wants, and savings.',
    content: 'The 50/30/20 rule allocates 50% of income to needs (rent, food, bills), 30% to wants (entertainment, dining out), and 20% to savings and debt repayment. Use it as a starting point, not a strict rule — adjust the ratios to fit your real cost of living.',
  ),
  CoachLesson(
    id: 'emergency-fund',
    title: 'Emergency Funds',
    summary: 'Build a cushion for the unexpected.',
    content: 'An emergency fund covers 3-6 months of essential expenses, kept in an easily accessible account. Start small — even one week of expenses is progress — and automate contributions until you reach your target.',
  ),
  CoachLesson(
    id: 'compound-interest',
    title: 'Compound Interest',
    summary: 'How your money grows on its own over time.',
    content: 'Compound interest means you earn returns not just on your original investment, but also on the returns it has already generated. The earlier you start, the more time compounding has to work in your favor.',
  ),
  CoachLesson(
    id: 'avalanche-vs-snowball',
    title: 'Debt Avalanche vs. Debt Snowball',
    summary: 'Two strategies for paying off multiple debts.',
    content: 'The avalanche method pays off the highest-interest debt first, minimizing total interest paid. The snowball method pays off the smallest balance first, building motivation through quick wins. Either beats making only minimum payments.',
    foundation: false,
  ),
  CoachLesson(
    id: 'systems-not-motivation',
    title: 'Building Systems Instead of Relying on Motivation',
    summary: 'Make good money habits automatic.',
    content: 'Motivation fades, but systems persist. Automate transfers to savings, set up recurring bill payments, and use budgets with rollover so good decisions happen by default, not by willpower alone.',
    foundation: false,
  ),
  CoachLesson(
    id: 'investing-basics',
    title: 'Investing Basics and Risk',
    summary: 'Understand the relationship between risk and return.',
    content: 'Higher potential returns generally come with higher risk and volatility. Diversifying across asset types (stocks, bonds, cash) and time horizons helps manage risk while still growing your money.',
    foundation: false,
  ),
  CoachLesson(
    id: 'sinking-funds',
    title: 'Sinking Funds',
    summary: 'Save gradually for known future expenses.',
    content: 'A sinking fund sets aside a little money each month for a specific, predictable future expense — like an annual insurance premium or a holiday trip — so it never becomes a surprise.',
    foundation: false,
  ),
  CoachLesson(
    id: 'credit-utilization',
    title: 'Credit Utilization and Interest Traps',
    summary: 'Keep credit card debt from working against you.',
    content: 'Credit utilization is the percentage of your credit limit currently in use. Keeping it low protects your credit health, and paying your statement in full each cycle avoids high-interest carrying charges.',
    foundation: false,
  ),
  CoachLesson(
    id: 'net-worth-cashflow',
    title: 'Net-Worth and Cashflow Thinking',
    summary: 'Track the two numbers that matter most.',
    content: 'Net worth (what you own minus what you owe) shows your overall financial position. Cashflow (money in vs. money out) shows your day-to-day trajectory. Track both to understand not just where you stand, but where you\'re headed.',
    foundation: false,
  ),
];
