import 'account.dart';
import 'budget.dart';
import 'category.dart';
import 'chat.dart';
import 'debt.dart';
import 'goal.dart';
import 'installment.dart';
import 'note_shopping_warranty.dart';
import 'profile_settings.dart';
import 'recurring.dart';
import 'split_bill.dart';
import 'streaks.dart';
import 'tag.dart';
import 'transaction.dart';

/// The full local data set for a single profile. Serialized as one JSON
/// document per profile for the "simple local JSON store" persistence
/// approach, which also doubles as the full-fidelity backup format.
class AppData {
  int schemaVersion;
  List<Account> accounts;
  List<Category> categories;
  List<Tag> tags;
  List<Contact> contacts;
  List<Trip> trips;
  List<Tx> transactions;
  List<TxTemplate> templates;
  List<Budget> budgets;
  List<RecurringSchedule> recurringSchedules;
  List<PlannedItem> plannedItems;
  List<InstallmentPlan> installmentPlans;
  List<Goal> goals;
  List<DebtRecord> debts;
  List<SplitBill> splitBills;
  List<AppNote> notes;
  List<ShoppingListModel> shoppingLists;
  List<Warranty> warranties;
  List<ChatMessage> chatHistory;
  AppSettings settings;
  BusinessInfo businessInfo;
  StreakState streak;
  List<CoachLessonProgress> coachProgress;

  AppData({
    this.schemaVersion = 1,
    List<Account>? accounts,
    List<Category>? categories,
    List<Tag>? tags,
    List<Contact>? contacts,
    List<Trip>? trips,
    List<Tx>? transactions,
    List<TxTemplate>? templates,
    List<Budget>? budgets,
    List<RecurringSchedule>? recurringSchedules,
    List<PlannedItem>? plannedItems,
    List<InstallmentPlan>? installmentPlans,
    List<Goal>? goals,
    List<DebtRecord>? debts,
    List<SplitBill>? splitBills,
    List<AppNote>? notes,
    List<ShoppingListModel>? shoppingLists,
    List<Warranty>? warranties,
    List<ChatMessage>? chatHistory,
    AppSettings? settings,
    BusinessInfo? businessInfo,
    StreakState? streak,
    List<CoachLessonProgress>? coachProgress,
  })  : accounts = accounts ?? [],
        categories = categories ?? [],
        tags = tags ?? [],
        contacts = contacts ?? [],
        trips = trips ?? [],
        transactions = transactions ?? [],
        templates = templates ?? [],
        budgets = budgets ?? [],
        recurringSchedules = recurringSchedules ?? [],
        plannedItems = plannedItems ?? [],
        installmentPlans = installmentPlans ?? [],
        goals = goals ?? [],
        debts = debts ?? [],
        splitBills = splitBills ?? [],
        notes = notes ?? [],
        shoppingLists = shoppingLists ?? [],
        warranties = warranties ?? [],
        chatHistory = chatHistory ?? [],
        settings = settings ?? AppSettings(),
        businessInfo = businessInfo ?? BusinessInfo(),
        streak = streak ?? StreakState(),
        coachProgress = coachProgress ?? [];

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'accounts': accounts.map((e) => e.toJson()).toList(),
        'categories': categories.map((e) => e.toJson()).toList(),
        'tags': tags.map((e) => e.toJson()).toList(),
        'contacts': contacts.map((e) => e.toJson()).toList(),
        'trips': trips.map((e) => e.toJson()).toList(),
        'transactions': transactions.map((e) => e.toJson()).toList(),
        'templates': templates.map((e) => e.toJson()).toList(),
        'budgets': budgets.map((e) => e.toJson()).toList(),
        'recurringSchedules':
            recurringSchedules.map((e) => e.toJson()).toList(),
        'plannedItems': plannedItems.map((e) => e.toJson()).toList(),
        'installmentPlans': installmentPlans.map((e) => e.toJson()).toList(),
        'goals': goals.map((e) => e.toJson()).toList(),
        'debts': debts.map((e) => e.toJson()).toList(),
        'splitBills': splitBills.map((e) => e.toJson()).toList(),
        'notes': notes.map((e) => e.toJson()).toList(),
        'shoppingLists': shoppingLists.map((e) => e.toJson()).toList(),
        'warranties': warranties.map((e) => e.toJson()).toList(),
        'chatHistory': chatHistory.map((e) => e.toJson()).toList(),
        'settings': settings.toJson(),
        'businessInfo': businessInfo.toJson(),
        'streak': streak.toJson(),
        'coachProgress': coachProgress.map((e) => e.toJson()).toList(),
      };

  factory AppData.fromJson(Map<String, dynamic> j) => AppData(
        schemaVersion: j['schemaVersion'] ?? 1,
        accounts: (j['accounts'] as List?)
                ?.map((e) => Account.fromJson(e))
                .toList() ??
            [],
        categories: (j['categories'] as List?)
                ?.map((e) => Category.fromJson(e))
                .toList() ??
            [],
        tags: (j['tags'] as List?)?.map((e) => Tag.fromJson(e)).toList() ??
            [],
        contacts: (j['contacts'] as List?)
                ?.map((e) => Contact.fromJson(e))
                .toList() ??
            [],
        trips:
            (j['trips'] as List?)?.map((e) => Trip.fromJson(e)).toList() ??
                [],
        transactions: (j['transactions'] as List?)
                ?.map((e) => Tx.fromJson(e))
                .toList() ??
            [],
        templates: (j['templates'] as List?)
                ?.map((e) => TxTemplate.fromJson(e))
                .toList() ??
            [],
        budgets: (j['budgets'] as List?)
                ?.map((e) => Budget.fromJson(e))
                .toList() ??
            [],
        recurringSchedules: (j['recurringSchedules'] as List?)
                ?.map((e) => RecurringSchedule.fromJson(e))
                .toList() ??
            [],
        plannedItems: (j['plannedItems'] as List?)
                ?.map((e) => PlannedItem.fromJson(e))
                .toList() ??
            [],
        installmentPlans: (j['installmentPlans'] as List?)
                ?.map((e) => InstallmentPlan.fromJson(e))
                .toList() ??
            [],
        goals: (j['goals'] as List?)?.map((e) => Goal.fromJson(e)).toList() ??
            [],
        debts: (j['debts'] as List?)
                ?.map((e) => DebtRecord.fromJson(e))
                .toList() ??
            [],
        splitBills: (j['splitBills'] as List?)
                ?.map((e) => SplitBill.fromJson(e))
                .toList() ??
            [],
        notes: (j['notes'] as List?)?.map((e) => AppNote.fromJson(e)).toList() ??
            [],
        shoppingLists: (j['shoppingLists'] as List?)
                ?.map((e) => ShoppingListModel.fromJson(e))
                .toList() ??
            [],
        warranties: (j['warranties'] as List?)
                ?.map((e) => Warranty.fromJson(e))
                .toList() ??
            [],
        chatHistory: (j['chatHistory'] as List?)
                ?.map((e) => ChatMessage.fromJson(e))
                .toList() ??
            [],
        settings: j['settings'] != null
            ? AppSettings.fromJson(j['settings'])
            : AppSettings(),
        businessInfo: j['businessInfo'] != null
            ? BusinessInfo.fromJson(j['businessInfo'])
            : BusinessInfo(),
        streak:
            j['streak'] != null ? StreakState.fromJson(j['streak']) : StreakState(),
        coachProgress: (j['coachProgress'] as List?)
                ?.map((e) => CoachLessonProgress.fromJson(e))
                .toList() ??
            [],
      );
}
