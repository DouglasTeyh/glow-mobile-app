import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_bottom_nav.dart';

class HistoryReceiptsScreen extends StatefulWidget {
  const HistoryReceiptsScreen({super.key, this.showStandaloneNav = true});

  final bool showStandaloneNav;

  @override
  State<HistoryReceiptsScreen> createState() => _HistoryReceiptsScreenState();
}

class _HistoryReceiptsScreenState extends State<HistoryReceiptsScreen> {
  int _tabIndex = 0;

  final _bookings = [
    {
      'id': 'bk-01',
      'salon': 'Studio Noir Beleza',
      'service': 'Corte Feminino + Escova',
      'professional': 'Lucas P.',
      'date': 'Hoje, 31 de Outubro',
      'time': '10:30',
      'total': 'R\$ 75,00',
      'deposit': 'R\$ 15,00 (Pago via Pix)',
      'status': 'Confirmado',
      'isScheduled': true,
    },
    {
      'id': 'bk-02',
      'salon': 'Studio Noir Beleza',
      'service': 'Hidratação Profunda Argan',
      'professional': 'Carla M.',
      'date': '18 de Outubro, 2026',
      'time': '14:00',
      'total': 'R\$ 80,00',
      'deposit': 'R\$ 16,00 (Pago via Pix)',
      'status': 'Concluído',
      'isScheduled': false,
      'hasReceipt': true,
      'rating': 5.0,
    },
    {
      'id': 'bk-03',
      'salon': 'Barbearia Imperial',
      'service': 'Barboterapia & Toalha Quente',
      'professional': 'Mateus Silva',
      'date': '05 de Outubro, 2026',
      'time': '16:30',
      'total': 'R\$ 45,00',
      'deposit': 'R\$ 9,00 (Pago via Pix)',
      'status': 'Concluído',
      'isScheduled': false,
      'hasReceipt': true,
      'rating': 4.8,
    },
  ];

  void _downloadReceipt(String id) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Comprovante PDF do agendamento $id gerado com chave criptográfica!',
        ),
        action: SnackBarAction(label: 'OK', onPressed: () {}),
      ),
    );
  }

  void _showRatingDialog(String salon) {
    double currentRating = 5.0;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text('Avaliar $salon'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Como foi sua experiência no atendimento?'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < currentRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () =>
                        setDlgState(() => currentRating = index + 1.0),
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Avaliação registrada com sucesso!'),
                  ),
                );
              },
              child: const Text('Enviar Avaliação'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final displayedList = _bookings.where((b) {
      if (_tabIndex == 0) return b['isScheduled'] == true;
      if (_tabIndex == 1) return b['isScheduled'] == false;
      return false;
    }).toList();

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'HISTÓRICO & RECIBOS',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                    child: Row(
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
                            'RECIBOS & COMPROVANTES',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        Text(
                          'Documentos Fiscais',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Segmented filter tabs
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Agendados (1)')),
                            selected: _tabIndex == 0,
                            onSelected: (_) => setState(() => _tabIndex = 0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Concluídos (2)')),
                            selected: _tabIndex == 1,
                            onSelected: (_) => setState(() => _tabIndex = 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      clipBehavior: Clip.none,
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                      itemCount: displayedList.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final b = displayedList[index];
                        final isScheduled = b['isScheduled'] == true;

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colors.outline.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    b['salon'] as String,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isScheduled
                                          ? Colors.blue.withValues(alpha: 0.15)
                                          : Colors.green.withValues(
                                              alpha: 0.15,
                                            ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      b['status'] as String,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isScheduled
                                            ? Colors.blue
                                            : Colors.green,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${b['service']} com ${b['professional']}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${b['date']} às ${b['time']}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 18),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Valor: ${b['total']}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    b['deposit'] as String,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  if (isScheduled) ...[
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        icon: const Icon(
                                          Icons.qr_code_scanner,
                                          size: 16,
                                        ),
                                        label: const Text('Fazer Check-in'),
                                        onPressed: () =>
                                            context.go(AppRoutes.scanner),
                                      ),
                                    ),
                                  ] else ...[
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        icon: const Icon(
                                          Icons.picture_as_pdf,
                                          size: 16,
                                        ),
                                        label: const Text('Recibo PDF'),
                                        onPressed: () =>
                                            _downloadReceipt(b['id'] as String),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: FilledButton.tonalIcon(
                                        icon: const Icon(Icons.star, size: 16),
                                        label: const Text('Avaliar'),
                                        onPressed: () => _showRatingDialog(
                                          b['salon'] as String,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.showStandaloneNav)
            const Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: GlowBottomNav(currentIndex: 1),
            ),
        ],
      ),
    );
  }
}
