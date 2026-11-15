import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/usecases/create_booking.dart';
import '../../domain/usecases/get_available_slots.dart';

class SelectedSalonData {
  const SelectedSalonData({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.city,
    required this.rating,
    required this.reviews,
  });

  final String id;
  final String name;
  final String category;
  final String address;
  final String city;
  final double rating;
  final int reviews;
}

class SelectedServiceData {
  const SelectedServiceData({
    required this.id,
    required this.name,
    required this.description,
    required this.durationMinutes,
    required this.priceCents,
    required this.category,
  });

  final String id;
  final String name;
  final String description;
  final int durationMinutes;
  final int priceCents;
  final String category;

  int get depositCents => CreateBooking.calculateDepositCents(priceCents);
  int get remainingCents => priceCents - depositCents;

  String get formattedPrice => Formatters.currencyFromCents(priceCents);
  String get formattedDeposit => Formatters.currencyFromCents(depositCents);
  String get formattedRemaining => Formatters.currencyFromCents(remainingCents);
}

class BookingFlowState {
  const BookingFlowState({
    required this.salon,
    required this.service,
    required this.selectedProfessional,
    required this.selectedDayIndex,
    required this.selectedSlotTime,
    required this.occupiedMap,
    required this.bookingsHistory,
  });

  final SelectedSalonData salon;
  final SelectedServiceData service;
  final String selectedProfessional;
  final int selectedDayIndex;
  final String selectedSlotTime;
  final Map<String, Set<String>> occupiedMap;
  final List<Map<String, dynamic>> bookingsHistory;

  BookingFlowState copyWith({
    SelectedSalonData? salon,
    SelectedServiceData? service,
    String? selectedProfessional,
    int? selectedDayIndex,
    String? selectedSlotTime,
    Map<String, Set<String>>? occupiedMap,
    List<Map<String, dynamic>>? bookingsHistory,
  }) {
    return BookingFlowState(
      salon: salon ?? this.salon,
      service: service ?? this.service,
      selectedProfessional: selectedProfessional ?? this.selectedProfessional,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      selectedSlotTime: selectedSlotTime ?? this.selectedSlotTime,
      occupiedMap: occupiedMap ?? this.occupiedMap,
      bookingsHistory: bookingsHistory ?? this.bookingsHistory,
    );
  }

  static const List<Map<String, String>> scheduleDays = [
    {'day': 'SEG', 'num': '03', 'full': '03 de Novembro'},
    {'day': 'TER', 'num': '04', 'full': '04 de Novembro'},
    {'day': 'QUA', 'num': '05', 'full': '05 de Novembro'},
    {'day': 'QUI', 'num': '06', 'full': '06 de Novembro'},
    {'day': 'SEX', 'num': '07', 'full': '07 de Novembro'},
    {'day': 'SÁB', 'num': '08', 'full': '08 de Novembro'},
  ];

  String get currentOccupancyKey =>
      '${salon.id}_${selectedProfessional}_$selectedDayIndex';

  List<({String time, String endTime, bool available})> computeCurrentSlots() {
    final baseDate = DateTime(2026, 11, 3 + selectedDayIndex);
    final occupiedSet = occupiedMap[currentOccupancyKey] ?? const <String>{};

    final rawSlots = GetAvailableSlots.computeSlotGrid(
      date: baseDate,
      durationMinutes: service.durationMinutes,
      openingHour: 9,
      closingHour: 19,
      lunchStartHour: 12,
      lunchEndHour: 13,
    );

    final result = <({String time, String endTime, bool available})>[];
    for (var i = 0; i < rawSlots.length; i++) {
      final s = rawSlots[i].slot;
      final startStr =
          '${s.startsAt.hour.toString().padLeft(2, '0')}:${s.startsAt.minute.toString().padLeft(2, '0')}';
      final endStr =
          '${s.endsAt.hour.toString().padLeft(2, '0')}:${s.endsAt.minute.toString().padLeft(2, '0')}';

      final lucasBusy = (i == 1 || i == 5);
      final carlaBusy = (i == 2 || i == 6);

      final bool isAvailable;
      if (selectedProfessional == 'Lucas P.') {
        isAvailable = !lucasBusy && !occupiedSet.contains(startStr);
      } else if (selectedProfessional == 'Carla M.') {
        isAvailable = !carlaBusy && !occupiedSet.contains(startStr);
      } else {
        final lucasKey = '${salon.id}_Lucas P._$selectedDayIndex';
        final carlaKey = '${salon.id}_Carla M._$selectedDayIndex';
        final lucasFree = !lucasBusy && !(occupiedMap[lucasKey]?.contains(startStr) ?? false);
        final carlaFree = !carlaBusy && !(occupiedMap[carlaKey]?.contains(startStr) ?? false);
        isAvailable = (lucasFree || carlaFree) && !occupiedSet.contains(startStr);
      }

      result.add((
        time: startStr,
        endTime: endStr,
        available: isAvailable,
      ));
    }
    return result;
  }
}

class BookingFlowNotifier extends Notifier<BookingFlowState> {
  @override
  BookingFlowState build() {
    const defaultSalon = SelectedSalonData(
      id: 'salon-1',
      name: 'Studio Noir Beleza & Estética',
      category: 'Cabelo & Estética',
      address: 'Rua da Aurora, 140',
      city: 'Palmares, PE',
      rating: 4.9,
      reviews: 128,
    );

    const defaultService = SelectedServiceData(
      id: 'srv-1',
      name: 'Corte Feminino + Escova Modeladora',
      description:
          'Lavagem especial com shampoo hidratante, corte personalizado de acordo com o visagismo do cliente e finalização com escova modeladora e protetor térmico premium.',
      durationMinutes: 45,
      priceCents: 7500,
      category: 'Cabelo',
    );

    return BookingFlowState(
      salon: defaultSalon,
      service: defaultService,
      selectedProfessional: 'Lucas P.',
      selectedDayIndex: 1,
      selectedSlotTime: '10:30',
      occupiedMap: const {},
      bookingsHistory: [
        {
          'id': 'bk-01',
          'salon': 'Studio Noir Beleza & Estética',
          'service': 'Corte Feminino + Escova Modeladora',
          'professional': 'Lucas P.',
          'date': 'Hoje, 03 de Novembro',
          'time': '10:30',
          'total': 'R\$ 75,00',
          'deposit': 'R\$ 15,00 (Pago via Pix)',
          'status': 'Confirmado',
          'isScheduled': true,
          'syncedOffline': false,
        },
        {
          'id': 'bk-02',
          'salon': 'Studio Noir Beleza & Estética',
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
          'syncedOffline': false,
        },
        {
          'id': 'bk-03',
          'salon': 'Barbearia Dom Pedro Imperial',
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
          'syncedOffline': false,
        },
      ],
    );
  }

  void selectSalon(Map<String, dynamic> salonMap) {
    state = state.copyWith(
      salon: SelectedSalonData(
        id: salonMap['id']?.toString() ?? 'salon-1',
        name: salonMap['name']?.toString() ?? 'Studio Noir Beleza',
        category: salonMap['category']?.toString() ?? 'Cabelo & Estética',
        address: salonMap['address']?.toString() ?? 'Rua da Aurora, 140',
        city: salonMap['city']?.toString() ?? 'Palmares, PE',
        rating: (salonMap['rating'] as num?)?.toDouble() ?? 4.9,
        reviews: (salonMap['reviews'] as num?)?.toInt() ?? 100,
      ),
    );
  }

  void selectService(SelectedServiceData service) {
    final nextState = state.copyWith(service: service);
    final slots = nextState.computeCurrentSlots();
    final firstAvailable = slots
        .where((s) => s.available)
        .map((s) => s.time)
        .firstOrNull;
    state = nextState.copyWith(
      selectedSlotTime: firstAvailable ?? nextState.selectedSlotTime,
    );
  }

  void selectProfessional(String professional) {
    final nextState = state.copyWith(selectedProfessional: professional);
    final slots = nextState.computeCurrentSlots();
    final currentStillFree = slots.any(
      (s) => s.time == nextState.selectedSlotTime && s.available,
    );
    if (!currentStillFree) {
      final firstFree = slots
          .where((s) => s.available)
          .map((s) => s.time)
          .firstOrNull;
      state = nextState.copyWith(
        selectedSlotTime: firstFree ?? nextState.selectedSlotTime,
      );
    } else {
      state = nextState;
    }
  }

  void selectDayIndex(int index) {
    final nextState = state.copyWith(selectedDayIndex: index);
    final slots = nextState.computeCurrentSlots();
    final currentStillFree = slots.any(
      (s) => s.time == nextState.selectedSlotTime && s.available,
    );
    if (!currentStillFree) {
      final firstFree = slots
          .where((s) => s.available)
          .map((s) => s.time)
          .firstOrNull;
      state = nextState.copyWith(
        selectedSlotTime: firstFree ?? nextState.selectedSlotTime,
      );
    } else {
      state = nextState;
    }
  }

  void selectSlotTime(String time) {
    state = state.copyWith(selectedSlotTime: time);
  }

  Map<String, dynamic> confirmCurrentBooking({required bool isOffline}) {
    final key = state.currentOccupancyKey;
    final currentSet = {...(state.occupiedMap[key] ?? const <String>{})};
    currentSet.add(state.selectedSlotTime);

    final updatedOccupied = {
      ...state.occupiedMap,
      key: currentSet,
    };

    final dayInfo = BookingFlowState.scheduleDays[state.selectedDayIndex];
    final newBooking = <String, dynamic>{
      'id': 'bk-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      'salon': state.salon.name,
      'service': state.service.name,
      'professional': state.selectedProfessional,
      'date': '${dayInfo['day']}, ${dayInfo['full']}',
      'time': state.selectedSlotTime,
      'total': state.service.formattedPrice,
      'deposit': '${state.service.formattedDeposit} (Pago via Pix)',
      'status': isOffline ? 'Fila Offline (Drift)' : 'Confirmado',
      'isScheduled': true,
      'syncedOffline': isOffline,
    };

    final nextHistory = [newBooking, ...state.bookingsHistory];
    final nextState = state.copyWith(
      occupiedMap: updatedOccupied,
      bookingsHistory: nextHistory,
    );

    final remainingFree = nextState
        .computeCurrentSlots()
        .where((s) => s.available)
        .map((s) => s.time)
        .firstOrNull;

    state = nextState.copyWith(
      selectedSlotTime: remainingFree ?? state.selectedSlotTime,
    );

    return newBooking;
  }
}

final bookingFlowProvider =
    NotifierProvider<BookingFlowNotifier, BookingFlowState>(
      BookingFlowNotifier.new,
    );

