import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';

class ScheduleSelectionScreen extends StatefulWidget {
  const ScheduleSelectionScreen({super.key});

  @override
  State<ScheduleSelectionScreen> createState() =>
      _ScheduleSelectionScreenState();
}

class _ScheduleSelectionScreenState extends State<ScheduleSelectionScreen> {
  String _selectedProfessional = 'Lucas P.';
  int _selectedDayIndex = 1;
  String _selectedSlot = '10:30';

  final List<String> _professionals = ['Lucas P.', 'Carla M.'];

  final List<Map<String, String>> _days = [
    {'day': 'SEG', 'num': '26'},
    {'day': 'TER', 'num': '27'},
    {'day': 'QUA', 'num': '28'},
    {'day': 'QUI', 'num': '29'},
    {'day': 'SEX', 'num': '30'},
    {'day': 'SÁB', 'num': '31'},
  ];

  final List<Map<String, dynamic>> _slots = [
    {'time': '09:00', 'available': true},
    {'time': '09:45', 'available': false},
    {'time': '10:30', 'available': true},
    {'time': '11:15', 'available': true},
    {'time': '13:30', 'available': true},
    {'time': '14:15', 'available': false},
    {'time': '15:00', 'available': true},
    {'time': '15:45', 'available': true},
    {'time': '16:30', 'available': false},
    {'time': '17:15', 'available': true},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HORÁRIOS DISPONÍVEIS'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.service),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'AGENDAMENTO',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  Text(
                    'Studio Noir Beleza',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Procedimento: Corte Feminino + Escova (45 min)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'PROFISSIONAL DESIGNADO',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                children: _professionals.map((pro) {
                  final isSelected = pro == _selectedProfessional;
                  return ChoiceChip(
                    avatar: Icon(
                      Icons.person_outline,
                      size: 16,
                      color: isSelected ? colors.onPrimary : colors.onSurface,
                    ),
                    label: Text(pro),
                    selected: isSelected,
                    onSelected: (_) =>
                        setState(() => _selectedProfessional = pro),
                    selectedColor: colors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? colors.onPrimary : colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text(
                'DATA (OUTUBRO / 2026)',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _days.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final item = _days[index];
                    final isSelected = index == _selectedDayIndex;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _selectedDayIndex = index),
                      child: Container(
                        width: 58,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.primary
                              : colors.surfaceContainerHighest.withValues(
                                  alpha: 0.35,
                                ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? colors.primary
                                : colors.outline.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item['day']!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? colors.onPrimary
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item['num']!,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: isSelected
                                    ? colors.onPrimary
                                    : colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'GRADE DE SLOTS VAGOS',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    'Duração: 45 min',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.3,
                ),
                itemCount: _slots.length,
                itemBuilder: (context, index) {
                  final slot = _slots[index];
                  final time = slot['time'] as String;
                  final available = slot['available'] as bool;
                  final isSelected = time == _selectedSlot && available;

                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: available
                        ? () => setState(() => _selectedSlot = time)
                        : null,
                    child: Container(
                      decoration: BoxDecoration(
                        color: !available
                            ? colors.surfaceContainerHighest.withValues(
                                alpha: 0.2,
                              )
                            : isSelected
                            ? colors.primary
                            : colors.surfaceContainerHighest.withValues(
                                alpha: 0.35,
                              ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? colors.primary
                              : colors.outline.withValues(
                                  alpha: available ? 0.3 : 0.1,
                                ),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        time,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: !available
                              ? colors.onSurfaceVariant.withValues(alpha: 0.4)
                              : isSelected
                              ? colors.onPrimary
                              : colors.onSurface,
                          decoration: available
                              ? null
                              : TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 36),
              GlowButton(
                label: 'Avançar para Sinal →',
                icon: Icons.lock_outline,
                onPressed: () => context.go(AppRoutes.checkout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
