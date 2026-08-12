import 'enums.dart';

class Profile {
  final String id;
  String name;
  String icon;
  DateTime createdAt;

  Profile({
    required this.id,
    required this.name,
    this.icon = 'person',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        id: j['id'],
        name: j['name'],
        icon: j['icon'] ?? 'person',
        createdAt: j['createdAt'] != null
            ? DateTime.parse(j['createdAt'])
            : DateTime.now(),
      );
}

class HomeSectionConfig {
  HomeSection section;
  bool visible;

  HomeSectionConfig({required this.section, this.visible = true});

  Map<String, dynamic> toJson() => {'section': section.name, 'visible': visible};

  factory HomeSectionConfig.fromJson(Map<String, dynamic> j) =>
      HomeSectionConfig(
        section: HomeSection.values.byName(j['section']),
        visible: j['visible'] ?? true,
      );

  static List<HomeSectionConfig> defaults() =>
      HomeSection.values.map((s) => HomeSectionConfig(section: s)).toList();
}

class AppSettings {
  String baseCurrency;
  AppearanceMode appearance;
  bool showDecimals;
  AppLanguage language;
  bool soundsAndHaptics;
  PlusButtonAction plusButtonTap;
  PlusButtonAction plusButtonHold;
  bool biometricLockEnabled;
  bool balancesHidden;
  bool netWorthIncludeDebts;
  bool netWorthIncludeReceivables;
  bool netWorthIncludeCreditCardDebt;
  bool showRunningBalance;
  List<HomeSectionConfig> homeSections;
  String homeSummaryGranularity; // day/week/month
  bool autoBackupEnabled;
  int dailySpendingCapForStreak; // 0 = no-spend streak
  bool streakEnabled;

  AppSettings({
    this.baseCurrency = 'PHP',
    this.appearance = AppearanceMode.system,
    this.showDecimals = true,
    this.language = AppLanguage.english,
    this.soundsAndHaptics = true,
    this.plusButtonTap = PlusButtonAction.expense,
    this.plusButtonHold = PlusButtonAction.chat,
    this.biometricLockEnabled = false,
    this.balancesHidden = false,
    this.netWorthIncludeDebts = true,
    this.netWorthIncludeReceivables = true,
    this.netWorthIncludeCreditCardDebt = true,
    this.showRunningBalance = true,
    List<HomeSectionConfig>? homeSections,
    this.homeSummaryGranularity = 'month',
    this.autoBackupEnabled = true,
    this.dailySpendingCapForStreak = 0,
    this.streakEnabled = true,
  }) : homeSections = homeSections ?? HomeSectionConfig.defaults();

  Map<String, dynamic> toJson() => {
        'baseCurrency': baseCurrency,
        'appearance': appearance.name,
        'showDecimals': showDecimals,
        'language': language.name,
        'soundsAndHaptics': soundsAndHaptics,
        'plusButtonTap': plusButtonTap.name,
        'plusButtonHold': plusButtonHold.name,
        'biometricLockEnabled': biometricLockEnabled,
        'balancesHidden': balancesHidden,
        'netWorthIncludeDebts': netWorthIncludeDebts,
        'netWorthIncludeReceivables': netWorthIncludeReceivables,
        'netWorthIncludeCreditCardDebt': netWorthIncludeCreditCardDebt,
        'showRunningBalance': showRunningBalance,
        'homeSections': homeSections.map((e) => e.toJson()).toList(),
        'homeSummaryGranularity': homeSummaryGranularity,
        'autoBackupEnabled': autoBackupEnabled,
        'dailySpendingCapForStreak': dailySpendingCapForStreak,
        'streakEnabled': streakEnabled,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        baseCurrency: j['baseCurrency'] ?? 'PHP',
        appearance: j['appearance'] != null
            ? AppearanceMode.values.byName(j['appearance'])
            : AppearanceMode.system,
        showDecimals: j['showDecimals'] ?? true,
        language: j['language'] != null
            ? AppLanguage.values.byName(j['language'])
            : AppLanguage.english,
        soundsAndHaptics: j['soundsAndHaptics'] ?? true,
        plusButtonTap: j['plusButtonTap'] != null
            ? PlusButtonAction.values.byName(j['plusButtonTap'])
            : PlusButtonAction.expense,
        plusButtonHold: j['plusButtonHold'] != null
            ? PlusButtonAction.values.byName(j['plusButtonHold'])
            : PlusButtonAction.chat,
        biometricLockEnabled: j['biometricLockEnabled'] ?? false,
        balancesHidden: j['balancesHidden'] ?? false,
        netWorthIncludeDebts: j['netWorthIncludeDebts'] ?? true,
        netWorthIncludeReceivables: j['netWorthIncludeReceivables'] ?? true,
        netWorthIncludeCreditCardDebt:
            j['netWorthIncludeCreditCardDebt'] ?? true,
        showRunningBalance: j['showRunningBalance'] ?? true,
        homeSections: (j['homeSections'] as List?)
                ?.map((e) => HomeSectionConfig.fromJson(e))
                .toList() ??
            HomeSectionConfig.defaults(),
        homeSummaryGranularity: j['homeSummaryGranularity'] ?? 'month',
        autoBackupEnabled: j['autoBackupEnabled'] ?? true,
        dailySpendingCapForStreak: j['dailySpendingCapForStreak'] ?? 0,
        streakEnabled: j['streakEnabled'] ?? true,
      );
}

class BusinessInfo {
  String businessName;
  String ownerName;
  String? contactDetails;
  String? address;
  String? taxId;
  String? website;
  String? paymentDetails;

  BusinessInfo({
    this.businessName = '',
    this.ownerName = '',
    this.contactDetails,
    this.address,
    this.taxId,
    this.website,
    this.paymentDetails,
  });

  Map<String, dynamic> toJson() => {
        'businessName': businessName,
        'ownerName': ownerName,
        'contactDetails': contactDetails,
        'address': address,
        'taxId': taxId,
        'website': website,
        'paymentDetails': paymentDetails,
      };

  factory BusinessInfo.fromJson(Map<String, dynamic> j) => BusinessInfo(
        businessName: j['businessName'] ?? '',
        ownerName: j['ownerName'] ?? '',
        contactDetails: j['contactDetails'],
        address: j['address'],
        taxId: j['taxId'],
        website: j['website'],
        paymentDetails: j['paymentDetails'],
      );
}
