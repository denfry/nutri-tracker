import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/macro_ring.dart';
import '../../profile/presentation/profile_providers.dart';
import 'dashboard_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final consumedAsync = ref.watch(consumedTodayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Сегодня'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (profile) {
          if (profile == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Заполните профиль, чтобы рассчитать цель'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.go('/profile'),
                    child: const Text('Заполнить профиль'),
                  ),
                ],
              ),
            );
          }
          final goal = profile.goal;
          final totals = consumedAsync.asData?.value ?? DayTotals.zero;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text('Калории',
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          '${totals.kcal.round()} / ${goal.calories} ккал',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    MacroRing(
                        label: 'Белки',
                        value: totals.protein,
                        goal: goal.proteinG.toDouble()),
                    MacroRing(
                        label: 'Жиры',
                        value: totals.fat,
                        goal: goal.fatG.toDouble()),
                    MacroRing(
                        label: 'Углеводы',
                        value: totals.carbs,
                        goal: goal.carbsG.toDouble()),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
