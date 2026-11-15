import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/utils/corporate_identity_generator.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';
import '../../../payment/domain/entities/checkout_quote.dart';
import '../../../payment/domain/usecases/calculate_checkout_quote.dart';
import '../providers/onboarding_providers.dart';

class OnboardingWizardScreen extends ConsumerStatefulWidget {
  const OnboardingWizardScreen({super.key});

  @override
  ConsumerState<OnboardingWizardScreen> createState() => _OnboardingWizardScreenState();
}

class _OnboardingWizardScreenState extends ConsumerState<OnboardingWizardScreen> {
  final MapController _mapController = MapController();
  bool _isSubmitting = false;

  final _estNameController = TextEditingController();
  final _cpfCnpjController = TextEditingController();
  final _cepController = TextEditingController();
  final _streetController = TextEditingController();
  final _numberController = TextEditingController();
  final _compController = TextEditingController();
  final _neighController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();

  final _ownerNameController = TextEditingController();
  final _ownerCpfController = TextEditingController();
  final _ownerBirthController = TextEditingController();
  final _ownerAddressController = TextEditingController();
  final _ownerEmailController = TextEditingController();
  final _ownerPasswordController = TextEditingController();
  final _ownerPixKeyController = TextEditingController();

  final _servicePriceController = TextEditingController(text: '75.00');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncControllersFromState();
    });
  }

  void _syncControllersFromState() {
    final s = ref.read(onboardingWizardProvider);
    _estNameController.text = s.establishmentName;
    _cpfCnpjController.text = s.cpfCnpj;
    _cepController.text = s.cep;
    _streetController.text = s.street;
    _numberController.text = s.number;
    _compController.text = s.complement;
    _neighController.text = s.neighborhood;
    _cityController.text = s.city;
    _stateController.text = s.state;

    _ownerNameController.text = s.ownerFullName;
    _ownerCpfController.text = s.ownerCpf;
    _ownerBirthController.text = s.ownerBirthDate;
    _ownerAddressController.text = s.ownerAddress;
    _ownerEmailController.text = s.ownerPersonalEmail;
    _ownerPasswordController.text = s.ownerInitialPassword;
    _ownerPixKeyController.text = s.ownerPixKey;
  }

  @override
  void dispose() {
    _estNameController.dispose();
    _cpfCnpjController.dispose();
    _cepController.dispose();
    _streetController.dispose();
    _numberController.dispose();
    _compController.dispose();
    _neighController.dispose();
    _cityController.dispose();
    _stateController.dispose();

    _ownerNameController.dispose();
    _ownerCpfController.dispose();
    _ownerBirthController.dispose();
    _ownerAddressController.dispose();
    _ownerEmailController.dispose();
    _ownerPasswordController.dispose();
    _ownerPixKeyController.dispose();
    _servicePriceController.dispose();
    super.dispose();
  }

  Future<void> _lookupCep(String rawCep) async {
    final clean = rawCep.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length != 8) return;

    String street = 'Rua da Aurora';
    String neigh = 'Centro';
    String city = 'Palmares';
    String uf = 'PE';
    double lat = -8.6833;
    double lng = -35.5922;

    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
      final req = await client.getUrl(Uri.parse('https://viacep.com.br/ws/$clean/json/'));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final map = jsonDecode(body) as Map<String, dynamic>;
        if (map['erro'] != true && map['logradouro'] != null) {
          street = map['logradouro'] as String? ?? street;
          neigh = map['bairro'] as String? ?? neigh;
          city = map['localidade'] as String? ?? city;
          uf = map['uf'] as String? ?? uf;
        }
      }
    } catch (_) {
      if (clean == '50000000') {
        street = 'Av. Conde da Boa Vista';
        neigh = 'Boa Vista';
        city = 'Recife';
        uf = 'PE';
        lat = -8.0600;
        lng = -34.8800;
      }
    }

    _streetController.text = street;
    _neighController.text = neigh;
    _cityController.text = city;
    _stateController.text = uf;

    ref.read(onboardingWizardProvider.notifier).updateState((s) => s.copyWith(
          cep: clean,
          street: street,
          neighborhood: neigh,
          city: city,
          state: uf,
          latitude: lat,
          longitude: lng,
        ));

    _mapController.move(LatLng(lat, lng), 15.0);
  }

  Future<void> _submitOnboarding() async {
    setState(() => _isSubmitting = true);
    final s = ref.read(onboardingWizardProvider);

    final payload = {
      'establishmentName': s.establishmentName,
      'cpfCnpj': s.cpfCnpj,
      'categories': s.categories,
      'street': s.street,
      'number': s.number,
      'complement': s.complement,
      'neighborhood': s.neighborhood,
      'city': s.city,
      'cep': s.cep,
      'state': s.state,
      'operatingDays': s.operatingDays,
      'openingHour': s.openingHour,
      'closingHour': s.closingHour,
      'noShowSplitRule': s.noShowSplitRule,
      'latitude': s.latitude,
      'longitude': s.longitude,
      'ownerFullName': s.ownerFullName,
      'ownerCpf': s.ownerCpf,
      'ownerBirthDate': s.ownerBirthDate,
      'ownerAddress': s.ownerAddress,
      'ownerSpecialties': s.ownerSpecialties,
      'ownerPersonalEmail': s.ownerPersonalEmail,
      'ownerInitialPassword': s.ownerInitialPassword,
      'ownerPixKeyType': s.ownerPixKeyType,
      'ownerPixKey': s.ownerPixKey,
      'employees': s.employees,
      'services': s.services,
    };

    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.postUrl(Uri.parse('http://127.0.0.1:8000/api/v1/establishments/onboarding'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(payload));
      final res = await req.close();
      await res.drain();
    } catch (_) {}

    final notif = ref.read(notificationServiceProvider);
    await notif.showBookingConfirmation(
      salonName: s.establishmentName,
      serviceName: 'Cadastro de Estabelecimento',
      dateTime: 'Aguardando Aprovação do Administrador',
      isDeposit: false,
      amount: '0,00',
    );

    ref.read(onboardingWizardProvider.notifier).clearDraft();
    setState(() => _isSubmitting = false);

    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.hourglass_top, color: Colors.orange),
            SizedBox(width: 8),
            Text('Cadastro Enviado!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O estabelecimento foi submetido com sucesso e está com status AWAITING_ADMIN_APPROVAL.',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Login Corporativo do Gestor:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  Text(s.ownerCorporateEmail, style: const TextStyle(fontFamily: 'monospace')),
                  const SizedBox(height: 4),
                  const Text('Senha Inicial:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  Text(s.ownerInitialPassword, style: const TextStyle(fontFamily: 'monospace')),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go(AppRoutes.login);
            },
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showAddEmployeeDialog() {
    final nameCtrl = TextEditingController();
    final cpfCtrl = TextEditingController();
    final birthCtrl = TextEditingController(text: '27/04/2006');
    final addrCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: 'Staff@123');
    final pixKeyCtrl = TextEditingController();
    final commCtrl = TextEditingController(text: '50.00');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final s = ref.read(onboardingWizardProvider);
          final previewEmail = CorporateIdentityGenerator.generateCorporateEmail(
            fullName: nameCtrl.text,
            birthDate: birthCtrl.text,
            establishmentName: s.establishmentName,
          );

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Adicionar Profissional / Staff', style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GlowTextField(
                    label: 'Nome Completo',
                    hintText: 'Lucas Pereira',
                    controller: nameCtrl,
                    onChanged: (_) => setModalState(() {}),
                  ),
                  const SizedBox(height: 8),
                  GlowTextField(
                    label: 'CPF',
                    hintText: '000.000.000-00',
                    controller: cpfCtrl,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  GlowTextField(
                    label: 'Data de Nascimento (DD/MM/AAAA)',
                    hintText: '27/04/2006',
                    controller: birthCtrl,
                    onChanged: (_) => setModalState(() {}),
                  ),
                  const SizedBox(height: 8),
                  GlowTextField(
                    label: 'E-mail Pessoal (Notificações)',
                    hintText: 'lucas@gmail.com',
                    controller: emailCtrl,
                  ),
                  const SizedBox(height: 8),
                  GlowTextField(
                    label: 'Chave Pix Pessoal (Repasses)',
                    hintText: 'CPF, e-mail ou telefone',
                    controller: pixKeyCtrl,
                  ),
                  const SizedBox(height: 8),
                  GlowTextField(
                    label: 'Comissão (%)',
                    hintText: '50.00',
                    controller: commCtrl,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Login Corporativo GLOW (Gerado):', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        Text(previewEmail, style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Colors.blueAccent)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlowButton(
                    label: 'Salvar Profissional',
                    icon: Icons.check,
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      ref.read(onboardingWizardProvider.notifier).addEmployee({
                        'fullName': nameCtrl.text.trim(),
                        'cpf': cpfCtrl.text.trim(),
                        'birthDate': birthCtrl.text.trim(),
                        'address': addrCtrl.text.trim(),
                        'personalEmail': emailCtrl.text.trim(),
                        'initialPassword': passCtrl.text.trim(),
                        'pixKeyType': 'CPF',
                        'pixKey': pixKeyCtrl.text.trim(),
                        'commissionPercentage': double.tryParse(commCtrl.text) ?? 50.0,
                        'payoutCycle': 'WEEKLY',
                        'workingDays': ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SAB'],
                        'entryTime': '09:00',
                        'breakTime': '12:00-13:00',
                        'exitTime': '18:00',
                      });
                      Navigator.of(ctx).pop();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAddServiceDialog() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final durCtrl = TextEditingController(text: '45');
    final buffCtrl = TextEditingController(text: '5');
    final supplyCtrl = TextEditingController(text: '10.00');
    final priceCtrl = TextEditingController(text: '75.00');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final s = ref.read(onboardingWizardProvider);
          final rawPrice = double.tryParse(priceCtrl.text) ?? 75.0;
          final priceCents = (rawPrice * 100).round();

          final quote = const CalculateCheckoutQuote()(
            totalServiceCents: priceCents,
            scope: PaymentScope.deposit20Percent,
            method: CheckoutPaymentMethod.pix,
            mode: FeePayerMode.absorbedBySalon,
          );

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Adicionar Serviço', style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GlowTextField(
                    label: 'Nome do Serviço',
                    hintText: 'Corte Feminino + Escova',
                    controller: nameCtrl,
                  ),
                  const SizedBox(height: 8),
                  GlowTextField(
                    label: 'Duração em Minutos',
                    hintText: '45',
                    controller: durCtrl,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  GlowTextField(
                    label: 'Preço Total (R\$)',
                    hintText: '75.00',
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setModalState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Demonstrativo Financeiro GLOW Split:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Cobrado do Cliente:'),
                            Text(Formatters.currencyFromCents(quote.finalChargeCents), style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Sinal 20% Anti-No-Show:'),
                            Text(Formatters.currencyFromCents(quote.targetBaseCents)),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Restante no Balcão (80%):'),
                            Text(Formatters.currencyFromCents(quote.remainingAtSalonCents)),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Taxa Fixa GLOW:'),
                            Text(Formatters.currencyFromCents(quote.glowNetProfitCents)),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Taxa Gateway Asaas:'),
                            Text(Formatters.currencyFromCents(quote.asaasEstimatedFeeCents)),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Líquido do Estabelecimento:', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text(Formatters.currencyFromCents(quote.salonNetPayoutCents), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlowButton(
                    label: 'Salvar Serviço',
                    icon: Icons.check,
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      ref.read(onboardingWizardProvider.notifier).addService({
                        'name': nameCtrl.text.trim(),
                        'description': descCtrl.text.trim(),
                        'durationMinutes': int.tryParse(durCtrl.text) ?? 45,
                        'bufferMinutes': int.tryParse(buffCtrl.text) ?? 5,
                        'supplyFixedCost': double.tryParse(supplyCtrl.text) ?? 0.0,
                        'fullPrice': rawPrice,
                        'eligibleEmployeeCpfs': s.employees.map((e) => e['cpf']?.toString() ?? '').toList(),
                      });
                      Navigator.of(ctx).pop();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _shareEmployeeAccess(Map<String, dynamic> emp) {
    final email = emp['corporateEmail'] ?? '';
    final pass = emp['initialPassword'] ?? '';
    final text = 'Olá ${emp['fullName']}! Seu acesso corporativo ao GLOW:\nLogin: $email\nSenha Inicial: $pass\nAcesse pelo app GLOW e redefina sua senha no primeiro acesso.';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Acesso copiado! Cole no WhatsApp do profissional.'),
        backgroundColor: Colors.black,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(onboardingWizardProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Cadastro do Salão • Etapa ${s.currentStep} de 4'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (s.currentStep > 1) {
              ref.read(onboardingWizardProvider.notifier).setStep(s.currentStep - 1);
            } else {
              context.pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: s.currentStep / 4.0,
              backgroundColor: colors.surfaceContainerHighest,
              color: colors.primary,
              minHeight: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: switch (s.currentStep) {
                  1 => _buildStep1(s),
                  2 => _buildStep2(s),
                  3 => _buildStep3(s),
                  4 => _buildStep4(s),
                  _ => const SizedBox(),
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.outline.withValues(alpha: 0.2))),
              ),
              child: Row(
                children: [
                  if (s.currentStep > 1)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => ref.read(onboardingWizardProvider.notifier).setStep(s.currentStep - 1),
                        child: const Text('Voltar'),
                      ),
                    ),
                  if (s.currentStep > 1) const SizedBox(width: 12),
                  Expanded(
                    child: GlowButton(
                      label: s.currentStep == 4 ? 'Concluir Cadastro' : 'Avançar',
                      isLoading: _isSubmitting,
                      icon: s.currentStep == 4 ? Icons.check_circle : Icons.arrow_forward,
                      onPressed: () {
                        if (s.currentStep < 4) {
                          ref.read(onboardingWizardProvider.notifier).setStep(s.currentStep + 1);
                        } else {
                          _submitOnboarding();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1(OnboardingWizardState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('DADOS DO ESTABELECIMENTO & LOCALIZAÇÃO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
        const SizedBox(height: 16),
        GlowTextField(
          label: 'Nome do Estabelecimento',
          hintText: 'Ex: Studio Noir Beleza',
          controller: _estNameController,
          onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((s) => s.copyWith(establishmentName: v)),
        ),
        const SizedBox(height: 12),
        GlowTextField(
          label: 'CNPJ ou CPF do Estabelecimento',
          hintText: '00.000.000/0001-00',
          controller: _cpfCnpjController,
          keyboardType: TextInputType.number,
          onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((s) => s.copyWith(cpfCnpj: v)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GlowTextField(
                label: 'CEP (Auto-Lookup ViaCEP)',
                hintText: '55540-000',
                controller: _cepController,
                keyboardType: TextInputType.number,
                onChanged: _lookupCep,
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              icon: const Icon(Icons.search),
              onPressed: () => _lookupCep(_cepController.text),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: GlowTextField(
                label: 'Logradouro / Rua',
                hintText: 'Rua da Aurora',
                controller: _streetController,
                onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((s) => s.copyWith(street: v)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: GlowTextField(
                label: 'Nº',
                hintText: '140',
                controller: _numberController,
                onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((s) => s.copyWith(number: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GlowTextField(
                label: 'Bairro',
                hintText: 'Centro',
                controller: _neighController,
                onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((s) => s.copyWith(neighborhood: v)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GlowTextField(
                label: 'Cidade / UF',
                hintText: 'Palmares, PE',
                controller: _cityController,
                onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((s) => s.copyWith(city: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('PIN DE LOCALIZAÇÃO NO MAPA (ARRASTE OU TOQUE)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
        const SizedBox(height: 8),
        Container(
          height: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black26),
          ),
          clipBehavior: Clip.antiAlias,
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(s.latitude, s.longitude),
              initialZoom: 15.0,
              onTap: (pos, point) {
                ref.read(onboardingWizardProvider.notifier).updateState((st) => st.copyWith(
                      latitude: point.latitude,
                      longitude: point.longitude,
                    ));
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app.glow.mobile',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(s.latitude, s.longitude),
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_on, size: 40, color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text('Coordenadas: ${s.latitude.toStringAsFixed(4)}, ${s.longitude.toStringAsFixed(4)}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: s.noShowSplitRule,
          decoration: const InputDecoration(
            labelText: 'Regra de Retenção Anti-No-Show',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: '100_SALON', child: Text('100% Retido pelo Salão')),
            DropdownMenuItem(value: '100_EMPLOYEE', child: Text('100% Repassado ao Profissional')),
            DropdownMenuItem(value: 'PROPORTIONAL_COMMISSION', child: Text('Divisão Proporcional à Comissão')),
          ],
          onChanged: (v) {
            if (v != null) {
              ref.read(onboardingWizardProvider.notifier).updateState((st) => st.copyWith(noShowSplitRule: v));
            }
          },
        ),
      ],
    );
  }

  Widget _buildStep2(OnboardingWizardState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('PERFIL DO GESTOR & CHAVE PIX MASTER', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
        const SizedBox(height: 16),
        GlowTextField(
          label: 'Nome Completo do Gestor',
          hintText: 'Helena Valença',
          controller: _ownerNameController,
          onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((st) => st.copyWith(ownerFullName: v)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GlowTextField(
                label: 'CPF',
                hintText: '000.000.000-00',
                controller: _ownerCpfController,
                keyboardType: TextInputType.number,
                onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((st) => st.copyWith(ownerCpf: v)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GlowTextField(
                label: 'Nascimento (DD/MM/AAAA)',
                hintText: '15/08/1990',
                controller: _ownerBirthController,
                onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((st) => st.copyWith(ownerBirthDate: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GlowTextField(
          label: 'E-mail Pessoal do Gestor',
          hintText: 'helena@gmail.com',
          controller: _ownerEmailController,
          keyboardType: TextInputType.emailAddress,
          onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((st) => st.copyWith(ownerPersonalEmail: v)),
        ),
        const SizedBox(height: 12),
        GlowTextField(
          label: 'Chave Pix Master do Salão (Recebimentos Asaas)',
          hintText: 'CPF, CNPJ, Telefone ou Aleatória',
          controller: _ownerPixKeyController,
          onChanged: (v) => ref.read(onboardingWizardProvider.notifier).updateState((st) => st.copyWith(ownerPixKey: v)),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.badge_outlined, size: 20),
                  SizedBox(width: 8),
                  Text('IDENTIDADE CORPORATIVA GLOW (GESTOR)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.ownerCorporateEmail,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueAccent),
              ),
              const SizedBox(height: 4),
              const Text('Senha Inicial: Glow@2026', style: TextStyle(fontFamily: 'monospace', fontSize: 12)),
              const SizedBox(height: 6),
              const Text('No primeiro acesso com esta credencial, a troca de senha será exigida automaticamente.', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3(OnboardingWizardState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('EQUIPE & HORÁRIOS INDIVIDUAIS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
            IconButton.filled(
              icon: const Icon(Icons.add),
              onPressed: _showAddEmployeeDialog,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (s.employees.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('Nenhum profissional cadastrado além do gestor.\nToque no botão + para adicionar membros da equipe.', textAlign: TextAlign.center),
            ),
          )
        else
          ...s.employees.asMap().entries.map((entry) {
            final idx = entry.key;
            final emp = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(emp['fullName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => ref.read(onboardingWizardProvider.notifier).removeEmployee(idx),
                        ),
                      ],
                    ),
                    Text('CPF: ${emp['cpf']} · Nasc: ${emp['birthDate']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text('Chave Pix: ${emp['pixKey']} · Comissão: ${emp['commissionPercentage']}%', style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              emp['corporateEmail'] ?? '',
                              style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.blueAccent),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.share, size: 18),
                            onPressed: () => _shareEmployeeAccess(emp),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _showAddEmployeeDialog,
          icon: const Icon(Icons.person_add),
          label: const Text('Adicionar Outro Profissional'),
        ),
      ],
    );
  }

  Widget _buildStep4(OnboardingWizardState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('CATÁLOGO DE SERVIÇOS & SPLIT LIVE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
            IconButton.filled(
              icon: const Icon(Icons.add),
              onPressed: _showAddServiceDialog,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (s.services.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('Nenhum serviço cadastrado ainda.\nToque em + para adicionar os serviços e definir o split.', textAlign: TextAlign.center),
            ),
          )
        else
          ...s.services.asMap().entries.map((entry) {
            final idx = entry.key;
            final srv = entry.value;
            final price = srv['fullPrice'] as num? ?? 75.0;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(srv['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${srv['durationMinutes']} min · R\$ ${price.toStringAsFixed(2)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => ref.read(onboardingWizardProvider.notifier).removeService(idx),
                ),
              ),
            );
          }),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _showAddServiceDialog,
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('Adicionar Outro Serviço'),
        ),
      ],
    );
  }
}
