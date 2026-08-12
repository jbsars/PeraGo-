import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/streaks.dart';
import '../../state/app_store.dart';
import '../../widgets/common.dart';
import 'coach_lessons.dart';

class TarsiCoachScreen extends StatelessWidget {
  const TarsiCoachScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final streak = store.data.streak.currentStreak;
    final unlocked = streak >= 7;

    return Scaffold(
      appBar: AppBar(title: const Text('Tarsi Coach')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CardBox(
            child: Row(children: [
              const Icon(Icons.local_fire_department, color: Colors.deepOrange),
              const SizedBox(width: 8),
              Expanded(child: Text('$streak-day streak')),
              if (!unlocked) const Text('Reach a 7-day streak to unlock advanced lessons', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Foundations', style: TextStyle(fontWeight: FontWeight.bold)),
          ...kCoachLessons.where((l) => l.foundation).map((l) => _lessonTile(context, store, l, true)),
          const SizedBox(height: 20),
          const Text('Advanced', style: TextStyle(fontWeight: FontWeight.bold)),
          ...kCoachLessons.where((l) => !l.foundation).map((l) => _lessonTile(context, store, l, unlocked)),
        ],
      ),
    );
  }

  Widget _lessonTile(BuildContext context, AppStore store, CoachLesson lesson, bool available) {
    final progress = store.data.coachProgress.where((p) => p.lessonId == lesson.id).firstOrNull;
    final done = progress?.completed ?? false;
    return ListTile(
      leading: Icon(done ? Icons.check_circle : (available ? Icons.play_circle_outline : Icons.lock_outline), color: done ? Colors.green : null),
      title: Text(lesson.title),
      subtitle: Text(lesson.summary),
      enabled: available,
      onTap: available ? () => _openLesson(context, store, lesson) : null,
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
              Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              const SizedBox(height: 12),
              Text(lesson.content),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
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
                  child: const Text('Mark as complete'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
