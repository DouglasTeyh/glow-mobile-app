import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:signature/signature.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';

class ExecutionSignatureScreen extends StatefulWidget {
  const ExecutionSignatureScreen({super.key});

  @override
  State<ExecutionSignatureScreen> createState() =>
      _ExecutionSignatureScreenState();
}

class _ExecutionSignatureScreenState extends State<ExecutionSignatureScreen> {
  late final SignatureController _signatureController;
  final _notesController = TextEditingController(
    text: 'Aplicação de shampoo nutritivo e hidratação com máscara de argan. Corte e escova modelada.',
  );
  bool _hasBeforePhoto = true;
  bool _hasAfterPhoto = true;
  bool _isFinalizing = false;

  @override
  void initState() {
    super.initState();
    _signatureController = SignatureController(
      penStrokeWidth: 3,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
  }

  @override
  void dispose() {
    _signatureController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _finishService() {
    setState(() => _isFinalizing = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() => _isFinalizing = false);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text('Serviço Concluído!'),
            ],
          ),
          content: const Text(
            'Atendimento finalizado com sucesso. O comprovante em PDF com chave criptográfica e assinatura digital foi emitido.',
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
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Execução & Assinatura'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.dashboard),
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
                      'TERMO DE CONSENTIMENTO',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  Text(
                    'Assinatura Digital',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Procedure summary card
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
                      'Corte Feminino + Escova',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cliente: Douglas Tranquilino · Profissional: Lucas P.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Data: Hoje, às 10:30 · Valor Total: R\$ 75,00',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Notes
              GlowTextField(
                label: 'Anotações da Fórmula e Produtos Utilizados',
                hintText:
                    'Descreva os produtos aplicados, dosagens e instruções...',
                controller: _notesController,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              // Photos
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
                                  ? Colors.green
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
                  const SizedBox(width: 12),
                  Expanded(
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
                                  ? Colors.green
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
                ],
              ),
              const SizedBox(height: 24),
              // Digital Signature Pad
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ASSINATURA DIGITAL DO CLIENTE',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _signatureController.clear(),
                    icon: const Icon(Icons.clear, size: 16),
                    label: const Text('Limpar'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Signature(
                  controller: _signatureController,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'O cliente deve assinar com o dedo ou caneta stylus na tela para formalizar o serviço prestado.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 32),
              GlowButton(
                label: 'Concluir Atendimento & Gerar Recibo PDF',
                isLoading: _isFinalizing,
                icon: Icons.picture_as_pdf_outlined,
                onPressed: _finishService,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
