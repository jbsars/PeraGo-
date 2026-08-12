class Badge {
  final String id;
  final String name;
  final String description;
  final int streakDaysRequired;
  DateTime? earnedAt;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.streakDaysRequired,
    this.earnedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'streakDaysRequired': streakDaysRequired,
        'earnedAt': earnedAt?.toIso8601String(),
      };

  factory Badge.fromJson(Map<String, dynamic> j) => Badge(
        id: j['id'],
        name: j['name'],
        description: j['description'],
        streakDaysRequired: j['streakDaysRequired'],
        earnedAt: j['earnedAt'] != null ? DateTime.parse(j['earnedAt']) : null,
      );
}

class StreakState {
  int currentStreak;
  DateTime? lastCompletedDay;
  List<Badge> badges;
  String? unlockedMascotBackground;

  StreakState({
    this.currentStreak = 0,
    this.lastCompletedDay,
    List<Badge>? badges,
    this.unlockedMascotBackground,
  }) : badges = badges ?? defaultBadges();

  static List<Badge> defaultBadges() => [
        Badge(id: 'b3', name: 'Getting Started', description: '3-day streak', streakDaysRequired: 3),
        Badge(id: 'b7', name: 'One Week Strong', description: '7-day streak', streakDaysRequired: 7),
        Badge(id: 'b14', name: 'Two Weeks In', description: '14-day streak', streakDaysRequired: 14),
        Badge(id: 'b30', name: 'Monthly Habit', description: '30-day streak', streakDaysRequired: 30),
        Badge(id: 'b60', name: 'Two Month Grind', description: '60-day streak', streakDaysRequired: 60),
        Badge(id: 'b100', name: 'Century Tracker', description: '100-day streak', streakDaysRequired: 100),
        Badge(id: 'b365', name: 'Full Year', description: '365-day streak', streakDaysRequired: 365),
      ];

  Map<String, dynamic> toJson() => {
        'currentStreak': currentStreak,
        'lastCompletedDay': lastCompletedDay?.toIso8601String(),
        'badges': badges.map((e) => e.toJson()).toList(),
        'unlockedMascotBackground': unlockedMascotBackground,
      };

  factory StreakState.fromJson(Map<String, dynamic> j) => StreakState(
        currentStreak: j['currentStreak'] ?? 0,
        lastCompletedDay: j['lastCompletedDay'] != null
            ? DateTime.parse(j['lastCompletedDay'])
            : null,
        badges: (j['badges'] as List?)?.map((e) => Badge.fromJson(e)).toList() ??
            defaultBadges(),
        unlockedMascotBackground: j['unlockedMascotBackground'],
      );
}

class CoachLessonProgress {
  final String lessonId;
  bool completed;
  DateTime? completedAt;

  CoachLessonProgress({
    required this.lessonId,
    this.completed = false,
    this.completedAt,
  });

  Map<String, dynamic> toJson() => {
        'lessonId': lessonId,
        'completed': completed,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory CoachLessonProgress.fromJson(Map<String, dynamic> j) =>
      CoachLessonProgress(
        lessonId: j['lessonId'],
        completed: j['completed'] ?? false,
        completedAt: j['completedAt'] != null
            ? DateTime.parse(j['completedAt'])
            : null,
      );
}
