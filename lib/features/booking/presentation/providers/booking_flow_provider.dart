import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../data/booking_store.dart';
import '../../domain/usecases/create_booking.dart';
import '../../domain/usecases/get_available_slots.dart';

/// Bookings restored from the local store during app bootstrap.
final initialBookingsProvider =
    Provider<List<Map<String, dynamic>>>((ref) => const []);

class SelectedSalonData {
  const SelectedSalonData({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.city,
    required this.rating,
    required this.reviews,
    this.logoBase64 = '',
    this.bannerBase64 = '',
    this.services = const [],
    this.professionals = const [],
  });

  final String id;
  final String name;
  final String category;
  final String address;
  final String city;
  final double rating;
  final int reviews;
  final String logoBase64;
  final String bannerBase64;
  final List<SelectedServiceData> services;
  final List<String> professionals;
}

class SelectedServiceData {
  const SelectedServiceData({
    required this.id,
    required this.name,
    required this.description,
    required this.durationMinutes,
    required this.priceCents,
    required this.category,
    this.imageBase64 = '',
  });

  final String id;
  final String name;
  final String description;
  final int durationMinutes;
  final int priceCents;
  final String category;
  final String imageBase64;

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

  static const _weekdayLabels = [
    'SEG',
    'TER',
    'QUA',
    'QUI',
    'SEX',
    'SÁB',
    'DOM',
  ];

  static const _monthLabels = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  /// First day of the booking window (today, at midnight).
  static DateTime get firstScheduleDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Real calendar date for a given index of the booking window.
  static DateTime dateForIndex(int index) =>
      firstScheduleDate.add(Duration(days: index.clamp(0, 5)));

  /// The next six days, always computed from the current date.
  static List<Map<String, String>> get scheduleDays {
    final first = firstScheduleDate;
    return List<Map<String, String>>.generate(6, (index) {
      final date = first.add(Duration(days: index));
      final day = date.day.toString().padLeft(2, '0');
      final monthNum = date.month.toString().padLeft(2, '0');
      return {
        'day': _weekdayLabels[date.weekday - 1],
        'num': day,
        'full': '$day de ${_monthLabels[date.month - 1]}',
        'dateShort': '$day/$monthNum',
        'monthNum': monthNum,
        'monthYear': '${_monthLabels[date.month - 1]} / ${date.year}',
        'iso': '${date.year}-$monthNum-$day',
      };
    }, growable: false);
  }

  String get currentOccupancyKey =>
      '${salon.id}_${selectedProfessional}_$selectedDayIndex';

  List<({String time, String endTime, bool available})> computeCurrentSlots() {
    final baseDate = dateForIndex(selectedDayIndex);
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
      bookingsHistory: ref.read(initialBookingsProvider),
    );
  }

  void selectSalon(Map<String, dynamic> salonMap) {
    final raw = salonMap['raw'] as Map<String, dynamic>?;
    final logoBase64 = raw?['logoBase64']?.toString() ??
        salonMap['logoBase64']?.toString() ??
        '';
    final bannerBase64 = raw?['bannerBase64']?.toString() ??
        salonMap['bannerBase64']?.toString() ??
        '';

    final rawServices = raw?['services'] as List<dynamic>? ?? const [];
    final mappedServices = <SelectedServiceData>[];
    for (var i = 0; i < rawServices.length; i++) {
      final item = rawServices[i];
      if (item is Map) {
        final fullPrice = (item['fullPrice'] as num?)?.toDouble() ?? 75.0;
        mappedServices.add(
          SelectedServiceData(
            id: item['id']?.toString() ?? 'srv-${i + 1}',
            name: item['name']?.toString() ?? 'Serviço',
            description: item['description']?.toString() ?? '',
            durationMinutes: (item['durationMinutes'] as num?)?.toInt() ?? 45,
            priceCents: (fullPrice * 100).round(),
            category: salonMap['category']?.toString() ?? 'Beleza',
            imageBase64: item['imageBase64']?.toString() ?? '',
          ),
        );
      }
    }

    final rawEmployees = raw?['employees'] as List<dynamic>? ?? const [];
    final professionals = <String>[];
    for (final emp in rawEmployees) {
      if (emp is Map) {
        final fullName = emp['fullName']?.toString().trim() ?? '';
        if (fullName.isNotEmpty) professionals.add(fullName);
      }
    }

    state = state.copyWith(
      salon: SelectedSalonData(
        id: salonMap['id']?.toString() ?? 'salon-1',
        name: salonMap['name']?.toString() ?? 'Studio Noir Beleza',
        category: salonMap['category']?.toString() ?? 'Cabelo & Estética',
        address: salonMap['address']?.toString() ?? 'Rua da Aurora, 140',
        city: salonMap['city']?.toString() ?? 'Palmares, PE',
        rating: (salonMap['rating'] as num?)?.toDouble() ?? 4.9,
        reviews: (salonMap['reviews'] as num?)?.toInt() ?? 100,
        logoBase64: logoBase64,
        bannerBase64: bannerBase64,
        services: mappedServices,
        professionals: professionals,
      ),
      service: mappedServices.isNotEmpty ? mappedServices.first : state.service,
      selectedProfessional: professionals.isNotEmpty
          ? professionals.first
          : state.selectedProfessional,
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

  Map<String, dynamic> confirmCurrentBooking({
    required bool isOffline,
    String? bookingId,
    String status = 'Confirmado',
    String? paymentId,
    String? establishmentId,
  }) {
    final key = state.currentOccupancyKey;
    final currentSet = {...(state.occupiedMap[key] ?? const <String>{})};
    currentSet.add(state.selectedSlotTime);

    final updatedOccupied = {
      ...state.occupiedMap,
      key: currentSet,
    };

    final dayInfo = BookingFlowState.scheduleDays[state.selectedDayIndex];
    final newBooking = <String, dynamic>{
      'id':
          bookingId ??
          'bk-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      'salon': state.salon.name,
      'salonId': establishmentId ?? state.salon.id,
      'service': state.service.name,
      'professional': state.selectedProfessional,
      'date': '${dayInfo['day']}, ${dayInfo['full']}',
      'dateIso': dayInfo['iso'],
      'time': state.selectedSlotTime,
      'total': state.service.formattedPrice,
      'deposit': isOffline
          ? '${state.service.formattedDeposit} (Pendente)'
          : '${state.service.formattedDeposit} (${status == 'Confirmado' ? 'Pago via Pix' : 'Aguardando pagamento'})',
      'status': isOffline ? 'Fila Offline' : status,
      'isScheduled': true,
      'syncedOffline': isOffline,
      if (paymentId != null) 'paymentId': paymentId,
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
    _persistHistory();

    return newBooking;
  }

  /// Marks the most recent scheduled booking as checked in.
  /// Returns `false` when there is nothing to check in.
  bool checkInLastBooking() {
    final index = state.bookingsHistory.indexWhere(
      (b) => b['isScheduled'] == true,
    );
    if (index < 0) return false;

    final updated = [...state.bookingsHistory];
    updated[index] = {
      ...updated[index],
      'status': 'Em Atendimento',
      'checkedInAt': DateTime.now().toIso8601String(),
    };
    state = state.copyWith(bookingsHistory: updated);
    _persistHistory();
    return true;
  }

  /// Marks the booking currently being executed as completed.
  /// Returns the completed booking, or `null` when none exists.
  Map<String, dynamic>? completeCurrentBooking({String? notes, String? signature}) {
    final index = state.bookingsHistory.indexWhere(
      (b) => b['isScheduled'] == true,
    );
    if (index < 0) return null;

    final completed = {
      ...state.bookingsHistory[index],
      'status': 'Concluído',
      'isScheduled': false,
      'completedAt': DateTime.now().toIso8601String(),
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      if (signature != null) 'signature': signature,
    };

    final updated = [...state.bookingsHistory];
    updated[index] = completed;
    state = state.copyWith(bookingsHistory: updated);
    _persistHistory();
    return completed;
  }

  /// Kept for compatibility with screens that only need the status flip.
  void completeLastBooking() {
    checkInLastBooking();
  }

  /// Updates a booking that was queued offline after it reached the API.
  void markBookingSynced(String bookingId) {
    final index =
        state.bookingsHistory.indexWhere((b) => b['id'] == bookingId);
    if (index < 0) return;

    final updated = [...state.bookingsHistory];
    updated[index] = {
      ...updated[index],
      'status': 'Confirmado',
      'syncedOffline': false,
    };
    state = state.copyWith(bookingsHistory: updated);
    _persistHistory();
  }

  void _persistHistory() {
    // Fire-and-forget: the UI must stay responsive even if the disk is slow.
    BookingStore.save(state.bookingsHistory);
  }
}

final bookingFlowProvider =
    NotifierProvider<BookingFlowNotifier, BookingFlowState>(
      BookingFlowNotifier.new,
    );

