import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/config/env.dart';

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/utils/corporate_identity_generator.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';
import '../../../payment/domain/entities/checkout_quote.dart';
import '../../../payment/domain/usecases/calculate_checkout_quote.dart';
import '../providers/onboarding_providers.dart';

class OnboardingWizardScreen extends ConsumerStatefulWidget {
  const OnboardingWizardScreen({super.key});

  @override
  ConsumerState<OnboardingWizardScreen> createState() =>
      _OnboardingWizardScreenState();
}

class _OnboardingWizardScreenState
    extends ConsumerState<OnboardingWizardScreen> {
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
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 3);
      final req = await client.getUrl(
        Uri.parse('https://viacep.com.br/ws/$clean/json/'),
      );
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final map = jsonDecode(body) as Map<String, dynamic>;
        if (map['erro'] != true && map['localidade'] != null) {
          final apiStreet = map['logradouro']?.toString() ?? '';
          final apiNeigh = map['bairro']?.toString() ?? '';
          final apiCity = map['localidade']?.toString() ?? '';
          final apiUf = map['uf']?.toString() ?? '';
          if (apiStreet.isNotEmpty) street = apiStreet;
          if (apiNeigh.isNotEmpty) neigh = apiNeigh;
          if (apiCity.isNotEmpty) city = apiCity;
          if (apiUf.isNotEmpty) uf = apiUf;
        }
      }
      client.close();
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

    // Geocode the ViaCEP city/street via Nominatim so the map moves automatically.
    try {
      final query = Uri.encodeComponent('$city, $uf, Brasil');
      final geoClient = HttpClient()
        ..connectionTimeout = const Duration(seconds: 4);
      final geoReq = await geoClient.getUrl(
        Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1',
        ),
      );
      geoReq.headers.set('User-Agent', 'GlowApp/1.0');
      final geoRes = await geoReq.close();
      if (geoRes.statusCode == 200) {
        final geoBody = await geoRes.transform(utf8.decoder).join();
        final list = jsonDecode(geoBody) as List<dynamic>;
        if (list.isNotEmpty) {
          final first = list.first as Map<String, dynamic>;
          final parsedLat = double.tryParse(first['lat']?.toString() ?? '');
          final parsedLng = double.tryParse(first['lon']?.toString() ?? '');
          if (parsedLat != null && parsedLng != null) {
            lat = parsedLat;
            lng = parsedLng;
          }
        }
      }
      geoClient.close();
    } catch (_) {}

    _streetController.text = street;
    _neighController.text = neigh;
    _cityController.text = city;
    _stateController.text = uf;

    ref
        .read(onboardingWizardProvider.notifier)
        .updateState(
          (s) => s.copyWith(
            cep: clean,
            street: street,
            neighborhood: neigh,
            city: city,
            state: uf,
            latitude: lat,
            longitude: lng,
          ),
        );

    _mapController.move(LatLng(lat, lng), 15.0);
  }

  Future<String?> _pickImageBase64({
    int maxWidth = 720,
    int quality = 75,
  }) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: maxWidth.toDouble(),
        imageQuality: quality,
      );
      if (picked == null) return null;
      final bytes = await picked.readAsBytes();
      return base64Encode(bytes);
    } catch (_) {
      return null;
    }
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
      'logoBase64': s.logoBase64,
      'bannerBase64': s.bannerBase64,
    };

    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 10);
      try {
        final req = await client.postUrl(
          Uri.parse('${Env.apiBaseUrl}/api/v1/establishments/onboarding'),
        );
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode(payload));
        final res = await req.close();
        final body = await res.transform(utf8.decoder).join();

        if (res.statusCode < 200 || res.statusCode >= 300) {
          String detail = 'HTTP ${res.statusCode}';
          try {
            final map = jsonDecode(body);
            if (map is Map && map['message'] != null) {
              detail = map['message'].toString();
            }
          } catch (_) {}
          throw Exception(detail);
        }
      } finally {
        client.close(force: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      GlowToast.error(
        context,
        'Não foi possível enviar o cadastro: $e. Seus dados foram mantidos, tente novamente.',
        title: 'Cadastro não enviado',
      );
      return;
    }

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

    final estName = s.establishmentName.trim().isNotEmpty
        ? s.establishmentName.trim()
        : 'seu estabelecimento';

    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFB8EB0E),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Color(0xFF242424),
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Solicitação enviada!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF242424),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recebemos o cadastro de $estName. Ele está em análise e será liberado após a aprovação.',
              style: const TextStyle(
                fontSize: 13.5,
                color: Color(0xFF52525B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F4F5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE4E4E7)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Acesso do proprietário',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: Color(0xFF71717A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    s.ownerCorporateEmail,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: Color(0xFF242424),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Use a senha definida neste cadastro para o primeiro acesso.',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Color(0xFF71717A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(
                ClipboardData(
                  text: 'E-mail: ${s.ownerCorporateEmail}',
                ),
              );
              GlowToast.success(context, 'E-mail de acesso copiado!');
            },
            child: const Text(
              'Copiar acesso',
              style: TextStyle(
                color: Color(0xFF242424),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB8EB0E),
              foregroundColor: const Color(0xFF242424),
              elevation: 0,
              shape: const StadiumBorder(),
            ),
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
          final previewEmail =
              CorporateIdentityGenerator.generateCorporateEmail(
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
                  Text(
                    'Adicionar Profissional / Staff',
                    style: Theme.of(ctx).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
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
                    inputFormatters: [_CpfInputFormatter()],
                  ),
                  const SizedBox(height: 8),
                  GlowTextField(
                    label: 'Data de Nascimento (DD/MM/AAAA)',
                    hintText: '27/04/2006',
                    controller: birthCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [_DateInputFormatter()],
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
                        const Text(
                          'Login Corporativo GLOW (Gerado):',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          previewEmail,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            color: Colors.blueAccent,
                          ),
                        ),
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
                        'commissionPercentage':
                            double.tryParse(commCtrl.text) ?? 50.0,
                        'payoutCycle': 'WEEKLY',
                        'workingDays': [
                          'SEG',
                          'TER',
                          'QUA',
                          'QUI',
                          'SEX',
                          'SAB',
                        ],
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
    String serviceImageBase64 = '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final colors = Theme.of(ctx).colorScheme;
          final s = ref.read(onboardingWizardProvider);
          final rawPrice =
              double.tryParse(priceCtrl.text.replaceAll(',', '.')) ?? 0.0;
          final priceCents = (rawPrice * 100).round();

          CheckoutQuote? quote;
          String? quoteError;
          if (priceCents >= 500) {
            try {
              quote = const CalculateCheckoutQuote()(
                totalServiceCents: priceCents,
                scope: PaymentScope.deposit20Percent,
                method: CheckoutPaymentMethod.pix,
                mode: FeePayerMode.absorbedBySalon,
              );
            } catch (e) {
              quoteError = e.toString().replaceFirst('ValidationFailure: ', '');
            }
          } else {
            quoteError =
                'Informe um valor a partir de R\$ 10,00 para simular o split.';
          }

          return SafeArea(
            top: true,
            child: Padding(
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
                    Text(
                      'Adicionar Serviço',
                      style: Theme.of(ctx).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final b64 = await _pickImageBase64(
                          maxWidth: 600,
                          quality: 72,
                        );
                        if (b64 != null) {
                          setModalState(() => serviceImageBase64 = b64);
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 112,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F4F5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: serviceImageBase64.isNotEmpty
                                ? const Color(0xFFB8EB0E)
                                : const Color(0xFFE4E4E7),
                            width: serviceImageBase64.isNotEmpty ? 2 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: serviceImageBase64.isNotEmpty
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.memory(
                                    base64Decode(serviceImageBase64),
                                    fit: BoxFit.cover,
                                  ),
                                  Positioned(
                                    right: 8,
                                    bottom: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF242424)
                                            .withValues(alpha: 0.85),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: const Text(
                                        'Trocar foto',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_outlined,
                                    size: 28,
                                    color: Color(0xFF52525B),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Adicionar foto do serviço',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF242424),
                                    ),
                                  ),
                                  Text(
                                    'Mostre ao cliente o resultado do procedimento',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF71717A),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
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
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: 0.3,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: colors.outline, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DEMONSTRATIVO ASAAS + GLOW SPLIT',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w800,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Preço do Cliente (+ R\$ 0,00 taxa):',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.onSurface,
                                ),
                              ),
                              Text(
                                Formatters.currencyFromCents(
                                  quote?.finalChargeCents ?? priceCents,
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'monospace',
                                  color: colors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          if (quote == null)
                            Text(
                              quoteError ??
                                  'Informe um preço válido para ver o split.',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          else ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Sinal 20% (Anti-No-Show App):',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  Formatters.currencyFromCents(
                                    quote.targetBaseCents,
                                  ),
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    color: colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Restante no Balcão (80%):',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  Formatters.currencyFromCents(
                                    quote.remainingAtSalonCents,
                                  ),
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    color: colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Taxa Plataforma GLOW:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  Formatters.currencyFromCents(
                                    quote.glowNetProfitCents,
                                  ),
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    color: colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Taxa Gateway Asaas (absorvida):',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  Formatters.currencyFromCents(
                                    quote.asaasEstimatedFeeCents,
                                  ),
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    color: colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 8),
                          Divider(color: colors.outline, thickness: 1.0),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Líquido do Estabelecimento (Sinal + Balcão):',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  color: colors.primary,
                                ),
                              ),
                              Text(
                                Formatters.currencyFromCents(
                                  quote?.salonNetPayoutCents ?? priceCents,
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'monospace',
                                  fontSize: 13,
                                  color: colors.primary,
                                ),
                              ),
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
                          'supplyFixedCost':
                              double.tryParse(supplyCtrl.text) ?? 0.0,
                          'fullPrice': rawPrice,
                          'eligibleEmployeeCpfs': s.employees
                              .map((e) => e['cpf']?.toString() ?? '')
                              .toList(),
                          'imageBase64': serviceImageBase64,
                        });
                        Navigator.of(ctx).pop();
                      },
                    ),
                  ],
                ),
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
    final text =
        'Olá ${emp['fullName']}! Seu acesso corporativo ao GLOW:\nLogin: $email\nSenha Inicial: $pass\nAcesse pelo app GLOW e redefina sua senha no primeiro acesso.';
    Clipboard.setData(ClipboardData(text: text));
    GlowToast.success(
      context,
      'Acesso copiado! Cole no WhatsApp do profissional.',
      title: 'Acesso Copiado',
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(onboardingWizardProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7F7),
        elevation: 0,
        title: const Text(
          'Novo Estabelecimento',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (s.currentStep > 1) {
              ref
                  .read(onboardingWizardProvider.notifier)
                  .setStep(s.currentStep - 1);
            } else {
              context.pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              color: const Color(0xFFF7F7F7),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStepTab(1, 'Empresa', s.currentStep, colors),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildStepTab(2, 'Titular', s.currentStep, colors),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildStepTab(3, 'Equipe', s.currentStep, colors),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildStepTab(4, 'Serviços', s.currentStep, colors),
                  ),
                ],
              ),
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
                border: Border(
                  top: BorderSide(color: colors.outline.withValues(alpha: 0.2)),
                ),
              ),
              child: Row(
                children: [
                  if (s.currentStep > 1)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => ref
                            .read(onboardingWizardProvider.notifier)
                            .setStep(s.currentStep - 1),
                        child: const Text('Voltar'),
                      ),
                    ),
                  if (s.currentStep > 1) const SizedBox(width: 12),
                  Expanded(
                    child: GlowButton(
                      label: s.currentStep == 4
                          ? 'Concluir Cadastro'
                          : 'Avançar',
                      isLoading: _isSubmitting,
                      icon: s.currentStep == 4
                          ? Icons.check_circle
                          : Icons.arrow_forward,
                      onPressed: () {
                        if (s.currentStep < 4) {
                          ref
                              .read(onboardingWizardProvider.notifier)
                              .setStep(s.currentStep + 1);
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

  Widget _buildStepTab(
    int stepNumber,
    String label,
    int activeStep,
    ColorScheme colors,
  ) {
    final isActive = stepNumber == activeStep;
    final isDone = stepNumber < activeStep;

    return InkWell(
      onTap: () {
        ref.read(onboardingWizardProvider.notifier).setStep(stepNumber);
      },
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFFB8EB0E)
              : isDone
              ? const Color(0xFF242424)
              : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isActive
                ? const Color(0xFFB8EB0E)
                : isDone
                ? const Color(0xFF242424)
                : const Color(0xFFE4E4E7),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '$stepNumber. $label',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isActive
                ? const Color(0xFF242424)
                : isDone
                ? Colors.white
                : const Color(0xFF71717A),
          ),
        ),
      ),
    );
  }

  Widget _buildStep1(OnboardingWizardState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE4E4E7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'IDENTIDADE VISUAL',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  fontSize: 11,
                  color: Color(0xFF71717A),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final b64 = await _pickImageBase64(
                    maxWidth: 1000,
                    quality: 75,
                  );
                  if (b64 != null) {
                    ref
                        .read(onboardingWizardProvider.notifier)
                        .updateState((st) => st.copyWith(bannerBase64: b64));
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 118,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: s.bannerBase64.isNotEmpty
                          ? const Color(0xFFB8EB0E)
                          : const Color(0xFFE4E4E7),
                      width: s.bannerBase64.isNotEmpty ? 2 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: s.bannerBase64.isNotEmpty
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(
                              base64Decode(s.bannerBase64),
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              right: 10,
                              bottom: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF242424)
                                      .withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Trocar banner',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.panorama_outlined,
                              size: 28,
                              color: Color(0xFF52525B),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Adicionar banner de fundo',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF242424),
                              ),
                            ),
                            Text(
                              'Aparece no topo da página do estabelecimento',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF71717A),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  InkWell(
                    onTap: () async {
                      final b64 = await _pickImageBase64(
                        maxWidth: 480,
                        quality: 78,
                      );
                      if (b64 != null) {
                        ref
                            .read(onboardingWizardProvider.notifier)
                            .updateState((st) => st.copyWith(logoBase64: b64));
                      }
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: Stack(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: const Color(0xFF242424),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFB8EB0E),
                              width: 2.5,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: s.logoBase64.isNotEmpty
                              ? Image.memory(
                                  base64Decode(s.logoBase64),
                                  fit: BoxFit.cover,
                                )
                              : const Icon(
                                  Icons.storefront_rounded,
                                  color: Color(0xFFB8EB0E),
                                  size: 30,
                                ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFFB8EB0E),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 13,
                              color: Color(0xFF242424),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Logo do Estabelecimento',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF242424),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.logoBase64.isNotEmpty
                              ? 'Logo carregada • aparece no Explorar e no perfil'
                              : 'Toque na foto para enviar a logo da sua marca',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF71717A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'DADOS DO ESTABELECIMENTO & LOCALIZAÇÃO',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 16),
        GlowTextField(
          label: 'Nome do Estabelecimento',
          hintText: 'Ex: Studio Noir Beleza',
          controller: _estNameController,
          onChanged: (v) => ref
              .read(onboardingWizardProvider.notifier)
              .updateState((s) => s.copyWith(establishmentName: v)),
        ),
        const SizedBox(height: 12),
        GlowTextField(
          label: 'CNPJ ou CPF do Estabelecimento',
          hintText: '00.000.000/0001-00',
          controller: _cpfCnpjController,
          keyboardType: TextInputType.number,
          inputFormatters: [_CpfCnpjInputFormatter()],
          onChanged: (v) => ref
              .read(onboardingWizardProvider.notifier)
              .updateState((s) => s.copyWith(cpfCnpj: v)),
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
                inputFormatters: [_CepInputFormatter()],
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
                onChanged: (v) => ref
                    .read(onboardingWizardProvider.notifier)
                    .updateState((s) => s.copyWith(street: v)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 1,
              child: GlowTextField(
                label: 'Nº',
                hintText: '140',
                controller: _numberController,
                onChanged: (v) => ref
                    .read(onboardingWizardProvider.notifier)
                    .updateState((s) => s.copyWith(number: v)),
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
                onChanged: (v) => ref
                    .read(onboardingWizardProvider.notifier)
                    .updateState((s) => s.copyWith(neighborhood: v)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GlowTextField(
                label: 'Cidade / UF',
                hintText: 'Palmares, PE',
                controller: _cityController,
                onChanged: (v) => ref
                    .read(onboardingWizardProvider.notifier)
                    .updateState((s) => s.copyWith(city: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'PIN DE LOCALIZAÇÃO NO MAPA (ARRASTE OU TOQUE)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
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
                ref
                    .read(onboardingWizardProvider.notifier)
                    .updateState(
                      (st) => st.copyWith(
                        latitude: point.latitude,
                        longitude: point.longitude,
                      ),
                    );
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
                    child: const Icon(
                      Icons.location_on,
                      size: 40,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Coordenadas: ${s.latitude.toStringAsFixed(4)}, ${s.longitude.toStringAsFixed(4)}',
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: s.noShowSplitRule,
          isExpanded: true,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF242424),
            fontWeight: FontWeight.w500,
          ),
          decoration: const InputDecoration(
            labelText: 'Regra de Retenção Anti-No-Show',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
          items: const [
            DropdownMenuItem(
              value: 'PROPORTIONAL_COMMISSION',
              child: Text(
                'Divisão proporcional à comissão',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            DropdownMenuItem(
              value: '100_SALON',
              child: Text(
                '100% retido pelo estabelecimento',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            DropdownMenuItem(
              value: '100_EMPLOYEE',
              child: Text(
                '100% para o profissional',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          onChanged: (v) {
            if (v != null) {
              ref
                  .read(onboardingWizardProvider.notifier)
                  .updateState((st) => st.copyWith(noShowSplitRule: v));
            }
          },
        ),
      ],
    );
  }

  Widget _buildStep2(OnboardingWizardState s) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'PERFIL DO GESTOR & CHAVE PIX MASTER',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 16),
        GlowTextField(
          label: 'Nome Completo do Gestor',
          hintText: 'Helena Valença',
          controller: _ownerNameController,
          onChanged: (v) => ref
              .read(onboardingWizardProvider.notifier)
              .updateState((st) => st.copyWith(ownerFullName: v)),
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
                inputFormatters: [_CpfInputFormatter()],
                onChanged: (v) => ref
                    .read(onboardingWizardProvider.notifier)
                    .updateState((st) => st.copyWith(ownerCpf: v)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GlowTextField(
                label: 'Nascimento (DD/MM/AAAA)',
                hintText: '10/01/1990',
                controller: _ownerBirthController,
                keyboardType: TextInputType.number,
                inputFormatters: [_DateInputFormatter()],
                onChanged: (v) => ref
                    .read(onboardingWizardProvider.notifier)
                    .updateState((st) => st.copyWith(ownerBirthDate: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GlowTextField(
          label: 'E-mail Pessoal do Gestor',
          hintText: 'contato@estabelecimento.com.br',
          controller: _ownerEmailController,
          keyboardType: TextInputType.emailAddress,
          onChanged: (v) => ref
              .read(onboardingWizardProvider.notifier)
              .updateState((st) => st.copyWith(ownerPersonalEmail: v)),
        ),
        const SizedBox(height: 12),
        GlowTextField(
          label: 'Chave Pix Master do Estabelecimento',
          hintText: 'CPF, CNPJ, Telefone ou Aleatória',
          controller: _ownerPixKeyController,
          onChanged: (v) => ref
              .read(onboardingWizardProvider.notifier)
              .updateState((st) => st.copyWith(ownerPixKey: v)),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.outline, width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'IDENTIDADE CORPORATIVA GLOW (GESTOR)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              fontSize: 10.5,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: colors.primary,
                    ),
                    tooltip: 'Copiar Credencial',
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              'Login: ${s.ownerCorporateEmail}\nSenha Inicial: Glow@2026',
                        ),
                      );
                      GlowToast.success(
                        context,
                        'Credencial copiada com sucesso!',
                        title: 'Credencial Copiada',
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 4),
              SelectableText(
                s.ownerCorporateEmail,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Senha Inicial: Glow@2026',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'No primeiro acesso com esta credencial, a troca de senha será exigida automaticamente.',
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3(OnboardingWizardState s) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'EQUIPE & HORÁRIOS INDIVIDUAIS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 12,
                ),
              ),
            ),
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
              child: Text(
                'Nenhum profissional cadastrado além do gestor.\nToque no botão + para adicionar membros da equipe.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ...s.employees.asMap().entries.map((entry) {
            final idx = entry.key;
            final emp = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            emp['fullName'] ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline, color: colors.error),
                          onPressed: () => ref
                              .read(onboardingWizardProvider.notifier)
                              .removeEmployee(idx),
                        ),
                      ],
                    ),
                    Text(
                      'CPF: ${emp['cpf']} · Nasc: ${emp['birthDate']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Chave Pix: ${emp['pixKey']} · Comissão: ${emp['commissionPercentage']}%',
                      style: TextStyle(fontSize: 12, color: colors.onSurface),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: 0.4,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: colors.outline.withValues(alpha: 0.3),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              emp['corporateEmail'] ?? '',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.primary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: colors.primary,
                            ),
                            tooltip: 'Compartilhar Acesso',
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
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'CATÁLOGO DE SERVIÇOS & SPLIT LIVE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 12,
                ),
              ),
            ),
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
              child: Text(
                'Nenhum serviço cadastrado ainda.\nToque em + para adicionar os serviços e definir o split.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ...s.services.asMap().entries.map((entry) {
            final idx = entry.key;
            final srv = entry.value;
            final price = srv['fullPrice'] as num? ?? 75.0;
            final imgB64 = srv['imageBase64']?.toString() ?? '';
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0xFFE4E4E7)),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                leading: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: imgB64.isNotEmpty
                      ? Image.memory(base64Decode(imgB64), fit: BoxFit.cover)
                      : const Icon(
                          Icons.spa_outlined,
                          color: Color(0xFF71717A),
                        ),
                ),
                title: Text(
                  srv['name'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${srv['durationMinutes']} min · R\$ ${price.toStringAsFixed(2)}',
                ),
                trailing: IconButton(
                  icon: Icon(Icons.delete_outline, color: colors.error),
                  onPressed: () => ref
                      .read(onboardingWizardProvider.notifier)
                      .removeService(idx),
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

class _CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 11) d = d.substring(0, 11);
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 3 || i == 6) b.write('.');
      if (i == 9) b.write('-');
      b.write(d[i]);
    }
    final s = b.toString();
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

class _CpfCnpjInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 14) d = d.substring(0, 14);
    final b = StringBuffer();
    if (d.length <= 11) {
      for (var i = 0; i < d.length; i++) {
        if (i == 3 || i == 6) b.write('.');
        if (i == 9) b.write('-');
        b.write(d[i]);
      }
    } else {
      for (var i = 0; i < d.length; i++) {
        if (i == 2 || i == 5) b.write('.');
        if (i == 8) b.write('/');
        if (i == 12) b.write('-');
        b.write(d[i]);
      }
    }
    final s = b.toString();
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

class _CepInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 8) d = d.substring(0, 8);
    final s = d.length > 5 ? '${d.substring(0, 5)}-${d.substring(5)}' : d;
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 8) d = d.substring(0, 8);
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 2 || i == 4) b.write('/');
      b.write(d[i]);
    }
    final s = b.toString();
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}
