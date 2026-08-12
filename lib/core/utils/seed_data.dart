import '../../data/models/category.dart';
import '../../data/models/enums.dart';
import '../utils/id.dart';

List<Category> builtInCategories() {
  final expense = <Category>[
    _cat('Food & Dining', CategoryKind.expense, 'food', '#FF7A59', [
      'Groceries', 'Restaurants', 'Coffee & Snacks', 'Delivery',
    ]),
    _cat('Transportation', CategoryKind.expense, 'transport', '#4F8EF7', [
      'Fuel', 'Ride-hailing', 'Public Transit', 'Parking', 'Maintenance',
    ]),
    _cat('Shopping', CategoryKind.expense, 'shopping', '#B368F7', [
      'Clothing', 'Electronics', 'Home Goods', 'Personal Care',
    ]),
    _cat('Bills & Utilities', CategoryKind.expense, 'utilities', '#F7B84F', [
      'Electricity', 'Water', 'Internet', 'Mobile Load', 'Rent',
    ]),
    _cat('Entertainment', CategoryKind.expense, 'entertainment', '#F75E7A', [
      'Streaming', 'Movies', 'Games', 'Events',
    ]),
    _cat('Health', CategoryKind.expense, 'health', '#4FD1C5', [
      'Doctor', 'Pharmacy', 'Insurance', 'Fitness',
    ]),
    _cat('Education', CategoryKind.expense, 'education', '#68A0F7', [
      'Tuition', 'Books', 'Courses',
    ]),
    _cat('Travel', CategoryKind.expense, 'travel', '#F79A4F', [
      'Flights', 'Hotels', 'Tours',
    ]),
    _cat('Family & Kids', CategoryKind.expense, 'kids', '#F76E9E', [
      'Childcare', 'School', 'Allowance',
    ]),
    _cat('Pets', CategoryKind.expense, 'pets', '#8DBF5A', ['Food', 'Vet']),
    _cat('Subscriptions', CategoryKind.expense, 'subscription', '#A0A0F7', []),
    _cat('Insurance', CategoryKind.expense, 'insurance', '#5AA9E6', []),
    _cat('Taxes & Fees', CategoryKind.expense, 'taxes', '#E65A5A', []),
    _cat('Donations & Gifts', CategoryKind.expense, 'gift', '#E6C25A', []),
    _cat('Other Expense', CategoryKind.expense, 'other', '#9AA0A6', []),
  ];

  final income = <Category>[
    _cat('Salary', CategoryKind.income, 'salary', '#3DBE7A', ['Base Pay', 'Overtime', 'Bonus']),
    _cat('Business', CategoryKind.income, 'business', '#3D9BE6', ['Sales', 'Services']),
    _cat('Investments', CategoryKind.income, 'investmentIncome', '#B36AE6', ['Dividends', 'Interest']),
    _cat('Freelance', CategoryKind.income, 'freelance', '#E6A93D', []),
    _cat('Gifts', CategoryKind.income, 'gift', '#E65A9E', []),
    _cat('Other Income', CategoryKind.income, 'other', '#9AA0A6', []),
  ];

  return [...expense, ...income];
}

Category _cat(String name, CategoryKind kind, String icon, String color, List<String> subs) {
  final c = Category(
    id: newId(),
    name: name,
    kind: kind,
    icon: icon,
    color: color,
    builtIn: true,
  );
  c.subcategories = subs
      .asMap()
      .entries
      .map((e) => Subcategory(id: newId(), name: e.value, sortOrder: e.key))
      .toList();
  return c;
}
