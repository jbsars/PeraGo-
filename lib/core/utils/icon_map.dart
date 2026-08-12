import 'package:flutter/material.dart';

/// Maps a stored icon-name string to a Material [IconData]. New icons can
/// be added here without touching model/storage code since only the name
/// string is persisted.
const Map<String, IconData> kIconMap = {
  'wallet': Icons.account_balance_wallet,
  'cash': Icons.payments,
  'bank': Icons.account_balance,
  'card': Icons.credit_card,
  'ewallet': Icons.smartphone,
  'loan': Icons.handshake,
  'asset': Icons.home_work,
  'stock': Icons.show_chart,
  'crypto': Icons.currency_bitcoin,
  'category': Icons.category,
  'tag': Icons.label,
  'food': Icons.restaurant,
  'groceries': Icons.local_grocery_store,
  'transport': Icons.directions_car,
  'shopping': Icons.shopping_bag,
  'bills': Icons.receipt_long,
  'entertainment': Icons.movie,
  'health': Icons.local_hospital,
  'education': Icons.school,
  'travel': Icons.flight,
  'flight': Icons.flight_takeoff,
  'gift': Icons.card_giftcard,
  'home': Icons.home,
  'salary': Icons.work,
  'business': Icons.storefront,
  'investmentIncome': Icons.trending_up,
  'freelance': Icons.laptop_mac,
  'other': Icons.more_horiz,
  'pets': Icons.pets,
  'kids': Icons.child_care,
  'fitness': Icons.fitness_center,
  'subscription': Icons.subscriptions,
  'utilities': Icons.bolt,
  'insurance': Icons.security,
  'taxes': Icons.request_quote,
  'donation': Icons.volunteer_activism,
  'person': Icons.person,
  'people': Icons.people,
  'goal': Icons.flag,
  'star': Icons.star,
  'debt': Icons.trending_down,
  'receivable': Icons.trending_up,
  'note': Icons.note,
  'reminder': Icons.alarm,
  'warranty': Icons.verified_user,
  'invoice': Icons.description,
  'calculator': Icons.calculate,
  'currency': Icons.currency_exchange,
  'coach': Icons.school,
  'chat': Icons.chat_bubble,
  'streak': Icons.local_fire_department,
  'badge': Icons.military_tech,
};

IconData iconFor(String name) => kIconMap[name] ?? Icons.circle;

const List<String> kExpenseCategoryIcons = [
  'food', 'groceries', 'transport', 'shopping', 'bills', 'entertainment',
  'health', 'education', 'travel', 'home', 'pets', 'kids', 'fitness',
  'subscription', 'utilities', 'insurance', 'taxes', 'donation', 'gift', 'other',
];

const List<String> kIncomeCategoryIcons = [
  'salary', 'business', 'investmentIncome', 'freelance', 'gift', 'other',
];
