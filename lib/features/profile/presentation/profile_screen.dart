import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/goal_models.dart';
import 'profile_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  Sex _sex = Sex.male;
  ActivityLevel _activity = ActivityLevel.moderate;
  GoalType _goal = GoalType.maintain;
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final input = GoalInput(
      sex: _sex,
      age: int.parse(_age.text),
      heightCm: double.parse(_height.text),
      weightKg: double.parse(_weight.text),
      activity: _activity,
      goal: _goal,
    );
    await ref.read(profileRepositoryProvider).save(input);
    ref.invalidate(profileProvider);
    if (mounted) context.go('/');
  }

  String? _num(String? v) =>
      (v == null || double.tryParse(v) == null) ? 'Введите число' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<Sex>(
              initialValue: _sex,
              decoration: const InputDecoration(labelText: 'Пол'),
              items: const [
                DropdownMenuItem(value: Sex.male, child: Text('Мужской')),
                DropdownMenuItem(value: Sex.female, child: Text('Женский')),
              ],
              onChanged: (v) => setState(() => _sex = v!),
            ),
            TextFormField(
              controller: _age,
              decoration: const InputDecoration(labelText: 'Возраст'),
              keyboardType: TextInputType.number,
              validator: _num,
            ),
            TextFormField(
              controller: _height,
              decoration: const InputDecoration(labelText: 'Рост, см'),
              keyboardType: TextInputType.number,
              validator: _num,
            ),
            TextFormField(
              controller: _weight,
              decoration: const InputDecoration(labelText: 'Вес, кг'),
              keyboardType: TextInputType.number,
              validator: _num,
            ),
            DropdownButtonFormField<ActivityLevel>(
              initialValue: _activity,
              decoration: const InputDecoration(labelText: 'Активность'),
              items: const [
                DropdownMenuItem(
                    value: ActivityLevel.sedentary, child: Text('Сидячая')),
                DropdownMenuItem(
                    value: ActivityLevel.light, child: Text('Лёгкая')),
                DropdownMenuItem(
                    value: ActivityLevel.moderate, child: Text('Средняя')),
                DropdownMenuItem(
                    value: ActivityLevel.active, child: Text('Высокая')),
                DropdownMenuItem(
                    value: ActivityLevel.veryActive,
                    child: Text('Очень высокая')),
              ],
              onChanged: (v) => setState(() => _activity = v!),
            ),
            DropdownButtonFormField<GoalType>(
              initialValue: _goal,
              decoration: const InputDecoration(labelText: 'Цель'),
              items: const [
                DropdownMenuItem(
                    value: GoalType.lose, child: Text('Похудение')),
                DropdownMenuItem(
                    value: GoalType.maintain, child: Text('Поддержание')),
                DropdownMenuItem(value: GoalType.gain, child: Text('Набор')),
              ],
              onChanged: (v) => setState(() => _goal = v!),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
