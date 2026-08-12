import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/streaks.dart';
import '../../state/app_store.dart';
import '../../widgets/glass.dart';
import '../more/more_screen.dart';
import 'coach_lessons.dart';

const _lessonIcons = <String, IconData>{
  'budget-50-30-20': Icons.pie_chart_outline,
  'emergency-fund': Icons.medical_services_outlined,
  'compound-interest': Icons.trending_up,
  'avalanche-vs-snowball': Icons.ac_unit,
  'systems-not-motivation': Icons.autorenew,
  'investing-basics': Icons.account_balance_outlined,
  'sinking-funds': Icons.savings_outlined,
  'credit-utilization': Icons.credit_card,
  'net-worth-cashflow': Icons.insights_outlined,
};

const _lessonColors = <String, Color>{
  'budget-50-30-20': Color(0xFF4EDEA3),
  'emergency-fund': Color(0xFFADC6FF),
  'compound-interest': Color(0xFF4EDEA3),
  'avalanche-vs-snowball': Color(0xFFFFB4AB),
  'systems-not-motivation': Color(0xFFBEC6E0),
  'investing-basics': Color(0xFF9BA2BB),
  'sinking-funds': Color(0xFF4EDEA3),
  'credit-utilization': Color(0xFFFFB4AB),
  'net-worth-cashflow': Color(0xFFADC6FF),
};

class TarsiCoachScreen extends StatelessWidget {
  const TarsiCoachScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final scheme = Theme.of(context).colorScheme;
    final streak = store.data.streak.currentStreak;
    final unlocked = streak >= 7;
    final completedIds = store.data.coachProgress.where((p) => p.completed).map((p) => p.lessonId).toSet();
    final upNext = kCoachLessons.firstWhere(
      (l) => !completedIds.contains(l.id) && (l.foundation || unlocked),
      orElse: () => kCoachLessons.first,
    );
    final earnedBadges = store.data.streak.badges.where((b) => b.earnedAt != null).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('PeraGo!', style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 24, color: scheme.primary)),
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: CircleAvatar(radius: 16, backgroundColor: scheme.surfaceContainerHigh, child: Icon(Icons.person, size: 18, color: scheme.onSurfaceVariant)),
        ),
        leadingWidth: 56,
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MoreScreen()))),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Coach', style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 4),
                    Text('Your financial training ground', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                borderRadius: BorderRadius.circular(999),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.local_fire_department, color: Colors.deepOrange, size: 20),
                  const SizedBox(width: 6),
                  Text('$streak', style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w700, fontSize: 18, color: scheme.primary)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 20),
          MascotBubble(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MascotAvatar(size: 64),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: scheme.primary.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)),
                            child: Text('UP NEXT', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.primary)),
                          ),
                          const SizedBox(height: 8),
                          Text(upNext.title, style: Theme.of(context).textTheme.headlineMedium),
                          const SizedBox(height: 4),
                          Text(upNext.summary, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GradientButton(label: 'Start Lesson', onPressed: () => _openLesson(context, store, upNext)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Learning Progress', style: Theme.of(context).textTheme.headlineSmall),
                  Text('${completedIds.length} / ${kCoachLessons.length} Lessons', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: kCoachLessons.isEmpty ? 0 : completedIds.length / kCoachLessons.length,
                    minHeight: 10,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Lesson Library', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: kCoachLessons.map((l) {
              final available = l.foundation || unlocked;
              final done = completedIds.contains(l.id);
              final color = _lessonColors[l.id] ?? scheme.primary;
              return Opacity(
                opacity: available ? 1 : 0.5,
                child: GlassCard(
                  onTap: available ? () => _openLesson(context, store, l) : null,
                  child: Stack(
                    children: [
                      if (!available) const Positioned(top: 0, right: 0, child: Icon(Icons.lock_outline, size: 16, color: Colors.grey)),
                      if (done) Positioned(top: 0, right: 0, child: Icon(Icons.check_circle, size: 16, color: scheme.primary)),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GlassIconBadge(icon: _lessonIcons[l.id] ?? Icons.school, color: color, size: 48),
                          const SizedBox(height: 10),
                          Text(l.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelLarge),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text('Your Rewards', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          if (earnedBadges.isEmpty)
            GlassCard(child: Text('Build a streak to earn your first badge.', style: Theme.of(context).textTheme.bodySmall))
          else
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: earnedBadges.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final b = earnedBadges[i];
                  return SizedBox(
                    width: 110,
                    child: GlassCard(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.military_tech, size: 36, color: Colors.amber),
                          const SizedBox(height: 6),
                          Text(b.name, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelMedium),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _openLesson(BuildContext context, AppStore store, CoachLesson lesson) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lesson.title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(lesson.content, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 20),
              GradientButton(
                label: 'Mark as complete',
                expand: true,
                onPressed: () {
                  final idx = store.data.coachProgress.indexWhere((p) => p.lessonId == lesson.id);
                  if (idx == -1) {
                    store.data.coachProgress.add(CoachLessonProgress(lessonId: lesson.id, completed: true, completedAt: DateTime.now()));
                  } else {
                    store.data.coachProgress[idx].completed = true;
                    store.data.coachProgress[idx].completedAt = DateTime.now();
                  }
                  store.updateSettings((s) => s);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
