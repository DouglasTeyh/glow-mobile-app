import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';

class ExecutionSignatureScreen extends ConsumerStatefulWidget {
  const ExecutionSignatureScreen({super.key});

  @override
  ConsumerState<ExecutionSignatureScreen> createState() =>
      _ExecutionSignatureScreenState();
}

class _ExecutionSignatureScreenState
    extends ConsumerState<ExecutionSignatureScreen> {
  final _notesController = TextEditingController();
  bool _hasBeforePhoto = false;
  bool _hasAfterPhoto = false;
  bool _isFinalizing = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _finishService() async {
    setState(() => _isFinalizing = true);
    final completed = ref
        .read(bookingFlowProvider.notifier)
        .completeCurrentBooking(notes: _notesController.text);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _isFinalizing = false);

    if (completed == null) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Nenhum atendimento em andamento'),
          content: const Text(
            'Faça o check-in de um agendamento para iniciar a execução do serviço.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Fechar'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Theme.of(ctx).colorScheme.primary),
            const SizedBox(width: 8),
            const Text('Serviço Concluído!'),
          ],
        ),
        content: Text(
          'Atendimento de ${completed['service']} finalizado e registrado no histórico. Recibo disponível na aba Concluídos.',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go(AppRoutes.history);
            },
            child: const Text('Ver no Histórico'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final flow = ref.watch(bookingFlowProvider);
    final current = flow.bookingsHistory
        .where((b) => b['isScheduled'] == true)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('EXECUÇÃO DO ATENDIMENTO'),
        leading: Semantics(
          label: 'Voltar para o Painel',
          button: true,
          child: Tooltip(
            message: 'Voltar para o Painel',
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go(AppRoutes.dashboard),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      'ORDEM DE SERVIÇO',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  Text(
                    'Registro de Procedimento',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      current?['service']?.toString() ??
                          flow.service.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      current == null
                          ? 'Nenhum agendamento em atendimento'
                          : 'Profissional: ${current['professional']}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      current == null
                          ? 'Faça o check-in para iniciar a execução.'
                          : 'Data: ${current['date']} às ${current['time']} · Valor: ${current['total']}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              GlowTextField(
                label: 'Anotações da Fórmula e Produtos Utilizados',
                hintText:
                    'Descreva os produtos aplicados, dosagens e instruções...',
                controller: _notesController,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              Text(
                'FOTOS COMPROBATÓRIAS DO PROCEDIMENTO',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      label: _hasBeforePhoto
                          ? 'Foto do antes anexada. Toque para remover'
                          : 'Adicionar foto do antes',
                      button: true,
                      child: Tooltip(
                        message: _hasBeforePhoto
                            ? 'Remover foto do antes'
                            : 'Anexar foto do antes',
                        child: InkWell(
                          onTap: () =>
                              setState(() => _hasBeforePhoto = !_hasBeforePhoto),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 90,
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest.withValues(
                                alpha: 0.4,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: colors.outline.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _hasBeforePhoto
                                      ? Icons.check_circle
                                      : Icons.add_a_photo_outlined,
                                  size: 26,
                                  color: _hasBeforePhoto
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _hasBeforePhoto
                                      ? 'Foto "Antes" anexada'
                                      : 'Adicionar "Antes"',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      label: _hasAfterPhoto
                          ? 'Foto do depois anexada. Toque para remover'
                          : 'Adicionar foto do depois',
                      button: true,
                      child: Tooltip(
                        message: _hasAfterPhoto
                            ? 'Remover foto do depois'
                            : 'Anexar foto do depois',
                        child: InkWell(
                          onTap: () =>
                              setState(() => _hasAfterPhoto = !_hasAfterPhoto),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 90,
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest.withValues(
                                alpha: 0.4,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: colors.outline.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _hasAfterPhoto
                                      ? Icons.check_circle
                                      : Icons.add_a_photo_outlined,
                                  size: 26,
                                  color: _hasAfterPhoto
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _hasAfterPhoto
                                      ? 'Foto "Depois" anexada'
                                      : 'Adicionar "Depois"',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Semantics(
                label: 'Concluir atendimento e gerar recibo em PDF',
                button: true,
                child: Tooltip(
                  message: 'Finalizar atendimento e gerar recibo fiscal em PDF',
                  child: GlowButton(
                    label: 'Concluir Atendimento & Gerar Recibo PDF',
                    isLoading: _isFinalizing,
                    icon: Icons.picture_as_pdf_outlined,
                    onPressed: _finishService,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
