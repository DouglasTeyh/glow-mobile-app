import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_providers.dart';
import '../../../../core/utils/corporate_identity_generator.dart';
import '../../data/repositories/onboarding_draft_repository.dart';

final onboardingDraftRepositoryProvider = Provider<OnboardingDraftRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return OnboardingDraftRepository(db);
});

class OnboardingWizardState {
  final int currentStep;
  final String establishmentName;
  final String cpfCnpj;
  final List<String> categories;
  final String street;
  final String number;
  final String complement;
  final String neighborhood;
  final String city;
  final String cep;
  final String state;
  final List<String> operatingDays;
  final String openingHour;
  final String closingHour;
  final String noShowSplitRule;
  final double latitude;
  final double longitude;

  final String ownerFullName;
  final String ownerCpf;
  final String ownerBirthDate;
  final String ownerAddress;
  final List<String> ownerSpecialties;
  final String ownerPersonalEmail;
  final String ownerInitialPassword;
  final String ownerPixKeyType;
  final String ownerPixKey;

  final List<Map<String, dynamic>> employees;
  final List<Map<String, dynamic>> services;
  final String logoBase64;
  final String bannerBase64;

  const OnboardingWizardState({
    this.currentStep = 1,
    this.establishmentName = '',
    this.cpfCnpj = '',
    this.categories = const ['Cabelo'],
    this.street = '',
    this.number = '',
    this.complement = '',
    this.neighborhood = '',
    this.city = '',
    this.cep = '',
    this.state = '',
    this.operatingDays = const ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SAB'],
    this.openingHour = '09:00',
    this.closingHour = '19:00',
    this.noShowSplitRule = 'PROPORTIONAL_COMMISSION',
    this.latitude = -8.6833,
    this.longitude = -35.5922,
    this.ownerFullName = '',
    this.ownerCpf = '',
    this.ownerBirthDate = '',
    this.ownerAddress = '',
    this.ownerSpecialties = const [],
    this.ownerPersonalEmail = '',
    this.ownerInitialPassword = '',
    this.ownerPixKeyType = 'CPF',
    this.ownerPixKey = '',
    this.employees = const [],
    this.services = const [],
    this.logoBase64 = '',
    this.bannerBase64 = '',
  });

  String get ownerCorporateEmail => CorporateIdentityGenerator.generateCorporateEmail(
        fullName: ownerFullName,
        birthDate: ownerBirthDate,
        establishmentName: establishmentName,
      );

  OnboardingWizardState copyWith({
    int? currentStep,
    String? establishmentName,
    String? cpfCnpj,
    List<String>? categories,
    String? street,
    String? number,
    String? complement,
    String? neighborhood,
    String? city,
    String? cep,
    String? state,
    List<String>? operatingDays,
    String? openingHour,
    String? closingHour,
    String? noShowSplitRule,
    double? latitude,
    double? longitude,
    String? ownerFullName,
    String? ownerCpf,
    String? ownerBirthDate,
    String? ownerAddress,
    List<String>? ownerSpecialties,
    String? ownerPersonalEmail,
    String? ownerInitialPassword,
    String? ownerPixKeyType,
    String? ownerPixKey,
    List<Map<String, dynamic>>? employees,
    List<Map<String, dynamic>>? services,
    String? logoBase64,
    String? bannerBase64,
  }) {
    return OnboardingWizardState(
      currentStep: currentStep ?? this.currentStep,
      establishmentName: establishmentName ?? this.establishmentName,
      cpfCnpj: cpfCnpj ?? this.cpfCnpj,
      categories: categories ?? this.categories,
      street: street ?? this.street,
      number: number ?? this.number,
      complement: complement ?? this.complement,
      neighborhood: neighborhood ?? this.neighborhood,
      city: city ?? this.city,
      cep: cep ?? this.cep,
      state: state ?? this.state,
      operatingDays: operatingDays ?? this.operatingDays,
      openingHour: openingHour ?? this.openingHour,
      closingHour: closingHour ?? this.closingHour,
      noShowSplitRule: noShowSplitRule ?? this.noShowSplitRule,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      ownerFullName: ownerFullName ?? this.ownerFullName,
      ownerCpf: ownerCpf ?? this.ownerCpf,
      ownerBirthDate: ownerBirthDate ?? this.ownerBirthDate,
      ownerAddress: ownerAddress ?? this.ownerAddress,
      ownerSpecialties: ownerSpecialties ?? this.ownerSpecialties,
      ownerPersonalEmail: ownerPersonalEmail ?? this.ownerPersonalEmail,
      ownerInitialPassword: ownerInitialPassword ?? this.ownerInitialPassword,
      ownerPixKeyType: ownerPixKeyType ?? this.ownerPixKeyType,
      ownerPixKey: ownerPixKey ?? this.ownerPixKey,
      employees: employees ?? this.employees,
      services: services ?? this.services,
      logoBase64: logoBase64 ?? this.logoBase64,
      bannerBase64: bannerBase64 ?? this.bannerBase64,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currentStep': currentStep,
      'establishmentName': establishmentName,
      'cpfCnpj': cpfCnpj,
      'categories': categories,
      'street': street,
      'number': number,
      'complement': complement,
      'neighborhood': neighborhood,
      'city': city,
      'cep': cep,
      'state': state,
      'operatingDays': operatingDays,
      'openingHour': openingHour,
      'closingHour': closingHour,
      'noShowSplitRule': noShowSplitRule,
      'latitude': latitude,
      'longitude': longitude,
      'ownerFullName': ownerFullName,
      'ownerCpf': ownerCpf,
      'ownerBirthDate': ownerBirthDate,
      'ownerAddress': ownerAddress,
      'ownerSpecialties': ownerSpecialties,
      'ownerPersonalEmail': ownerPersonalEmail,
      'ownerInitialPassword': ownerInitialPassword,
      'ownerPixKeyType': ownerPixKeyType,
      'ownerPixKey': ownerPixKey,
      'employees': employees,
      'services': services,
      'logoBase64': logoBase64,
      'bannerBase64': bannerBase64,
    };
  }

  factory OnboardingWizardState.fromMap(Map<String, dynamic> map) {
    return OnboardingWizardState(
      currentStep: map['currentStep'] as int? ?? 1,
      establishmentName: map['establishmentName'] as String? ?? 'Studio Noir',
      cpfCnpj: map['cpfCnpj'] as String? ?? '',
      categories: (map['categories'] as List?)?.cast<String>() ?? const ['Cabelo'],
      street: map['street'] as String? ?? '',
      number: map['number'] as String? ?? '',
      complement: map['complement'] as String? ?? '',
      neighborhood: map['neighborhood'] as String? ?? '',
      city: map['city'] as String? ?? 'Palmares',
      cep: map['cep'] as String? ?? '55540000',
      state: map['state'] as String? ?? 'PE',
      operatingDays: (map['operatingDays'] as List?)?.cast<String>() ?? const ['SEG', 'TER'],
      openingHour: map['openingHour'] as String? ?? '09:00',
      closingHour: map['closingHour'] as String? ?? '19:00',
      noShowSplitRule: map['noShowSplitRule'] as String? ?? 'PROPORTIONAL_COMMISSION',
      latitude: (map['latitude'] as num?)?.toDouble() ?? -8.6833,
      longitude: (map['longitude'] as num?)?.toDouble() ?? -35.5922,
      ownerFullName: map['ownerFullName'] as String? ?? '',
      ownerCpf: map['ownerCpf'] as String? ?? '',
      ownerBirthDate: map['ownerBirthDate'] as String? ?? '01/01/1990',
      ownerAddress: map['ownerAddress'] as String? ?? '',
      ownerSpecialties: (map['ownerSpecialties'] as List?)?.cast<String>() ?? const [],
      ownerPersonalEmail: map['ownerPersonalEmail'] as String? ?? '',
      ownerInitialPassword: map['ownerInitialPassword'] as String? ?? 'Glow@123',
      ownerPixKeyType: map['ownerPixKeyType'] as String? ?? 'CPF',
      ownerPixKey: map['ownerPixKey'] as String? ?? '',
      employees: (map['employees'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? const [],
      services: (map['services'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? const [],
      logoBase64: map['logoBase64'] as String? ?? '',
      bannerBase64: map['bannerBase64'] as String? ?? '',
    );
  }
}

class OnboardingWizardNotifier extends Notifier<OnboardingWizardState> {
  @override
  OnboardingWizardState build() {
    _loadDraft();
    return const OnboardingWizardState();
  }

  Future<void> _loadDraft() async {
    final repo = ref.read(onboardingDraftRepositoryProvider);
    final draft = await repo.loadDraft();
    if (draft != null) {
      state = OnboardingWizardState.fromMap(draft);
    }
  }

  void updateState(OnboardingWizardState Function(OnboardingWizardState) updater) {
    state = updater(state);
    ref.read(onboardingDraftRepositoryProvider).saveDraft(state.toMap());
  }

  void setStep(int step) {
    updateState((s) => s.copyWith(currentStep: step));
  }

  void addEmployee(Map<String, dynamic> emp) {
    final corporateEmail = CorporateIdentityGenerator.generateCorporateEmail(
      fullName: emp['fullName'] as String? ?? '',
      birthDate: emp['birthDate'] as String? ?? '',
      establishmentName: state.establishmentName,
      existingEmails: {
        state.ownerCorporateEmail,
        ...state.employees.map((e) => e['corporateEmail']?.toString() ?? ''),
      },
    );

    final enriched = {
      ...emp,
      'corporateEmail': corporateEmail,
      'mustChangePassword': true,
    };

    updateState((s) => s.copyWith(employees: [...s.employees, enriched]));
  }

  void removeEmployee(int index) {
    final list = [...state.employees];
    if (index >= 0 && index < list.length) {
      list.removeAt(index);
      updateState((s) => s.copyWith(employees: list));
    }
  }

  void addService(Map<String, dynamic> srv) {
    updateState((s) => s.copyWith(services: [...s.services, srv]));
  }

  void removeService(int index) {
    final list = [...state.services];
    if (index >= 0 && index < list.length) {
      list.removeAt(index);
      updateState((s) => s.copyWith(services: list));
    }
  }

  void clearDraft() {
    ref.read(onboardingDraftRepositoryProvider).clearDraft();
    state = const OnboardingWizardState();
  }
}

final onboardingWizardProvider = NotifierProvider<OnboardingWizardNotifier, OnboardingWizardState>(
  OnboardingWizardNotifier.new,
);

