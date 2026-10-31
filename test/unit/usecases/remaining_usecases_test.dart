import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/errors/failures.dart';
import 'package:glow/features/auth/domain/repositories/auth_repository.dart';
import 'package:glow/features/auth/domain/usecases/request_password_reset.dart';
import 'package:glow/features/auth/domain/usecases/sign_out.dart';
import 'package:glow/features/booking/domain/entities/booking.dart';
import 'package:glow/features/booking/domain/repositories/booking_repository.dart';
import 'package:glow/features/booking/domain/usecases/create_booking.dart';
import 'package:glow/features/catalog/domain/entities/beauty_service.dart';
import 'package:glow/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:glow/features/catalog/domain/usecases/list_salon_services.dart';
import 'package:glow/features/checkin/domain/repositories/checkin_repository.dart';
import 'package:glow/features/checkin/domain/usecases/validate_checkin.dart';
import 'package:glow/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:glow/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:glow/features/dashboard/domain/usecases/get_dashboard_summary.dart';
import 'package:glow/features/history/domain/entities/receipt.dart';
import 'package:glow/features/history/domain/repositories/history_repository.dart';
import 'package:glow/features/history/domain/usecases/list_receipts.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockCatalogRepository extends Mock implements CatalogRepository {}

class _MockBookingRepository extends Mock implements BookingRepository {}

class _MockCheckinRepository extends Mock implements CheckinRepository {}

class _MockHistoryRepository extends Mock implements HistoryRepository {}

class _MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  group('RequestPasswordReset', () {
    late _MockAuthRepository repository;

    setUp(() {
      repository = _MockAuthRepository();
    });

    test('normaliza o e-mail e delega', () async {
      when(() => repository.requestPasswordReset('cliente@glow.app'))
          .thenAnswer((_) async {});

      await RequestPasswordReset(repository)(' Cliente@Glow.App ');

      verify(() => repository.requestPasswordReset('cliente@glow.app'))
          .called(1);
    });

    test('rejeita e-mail inválido', () {
      expect(
        () => RequestPasswordReset(repository)('invalido'),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('SignOut', () {
    test('delega o encerramento da sessão', () async {
      final repository = _MockAuthRepository();
      when(() => repository.signOut()).thenAnswer((_) async {});

      await SignOut(repository)();

      verify(() => repository.signOut()).called(1);
    });
  });

  group('ListSalonServices', () {
    late _MockCatalogRepository repository;

    setUp(() {
      repository = _MockCatalogRepository();
    });

    test('delega a listagem do salão', () async {
      const service = BeautyService(
        id: 'service-1',
        salonId: 'salon-1',
        name: 'Corte',
        description: '',
        durationMinutes: 45,
        priceCents: 8000,
        isActive: true,
      );

      when(() => repository.listServices('salon-1'))
          .thenAnswer((_) async => [service]);

      final result = await ListSalonServices(repository)('salon-1');

      expect(result, [service]);
    });

    test('rejeita salão vazio', () {
      expect(
        () => ListSalonServices(repository)(' '),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('CreateBooking', () {
    late _MockBookingRepository repository;

    setUp(() {
      repository = _MockBookingRepository();
    });

    test('delega a criação da reserva', () async {
      final startsAt = DateTime.now().add(const Duration(days: 2));
      final booking = Booking(
        id: 'booking-1',
        clientId: 'client-1',
        establishmentId: 'salon-1',
        serviceId: 'service-1',
        startsAt: startsAt,
        endsAt: startsAt.add(const Duration(minutes: 45)),
        status: BookingStatus.pending,
        totalCents: 8000,
        depositCents: 1600,
      );

      when(
        () => repository.createBooking(
          salonId: 'salon-1',
          serviceId: 'service-1',
          startsAt: startsAt,
          professionalId: null,
        ),
      ).thenAnswer((_) async => booking);

      final result = await CreateBooking(repository)(
        salonId: 'salon-1',
        serviceId: 'service-1',
        startsAt: startsAt,
      );

      expect(result, same(booking));
    });

    test('rejeita salão vazio', () {
      expect(
        () => CreateBooking(repository)(
          salonId: '',
          serviceId: 'service-1',
          startsAt: DateTime.now().add(const Duration(days: 1)),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rejeita horário no passado', () {
      expect(
        () => CreateBooking(repository)(
          salonId: 'salon-1',
          serviceId: 'service-1',
          startsAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('ValidateCheckin', () {
    late _MockCheckinRepository repository;

    setUp(() {
      repository = _MockCheckinRepository();
    });

    test('delega a validação do QR Code', () async {
      when(() => repository.validateCheckin('glow://checkin/salon-1'))
          .thenAnswer((_) async {});

      await ValidateCheckin(repository)(' glow://checkin/salon-1 ');

      verify(() => repository.validateCheckin('glow://checkin/salon-1'))
          .called(1);
    });

    test('rejeita payload vazio', () {
      expect(
        () => ValidateCheckin(repository)(''),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('ListReceipts', () {
    test('delega a listagem do histórico', () async {
      final repository = _MockHistoryRepository();
      final receipt = Receipt(
        bookingId: 'booking-1',
        establishmentName: 'Studio Noir',
        serviceName: 'Corte',
        performedAt: DateTime(2026, 10, 30),
        totalCents: 8000,
        depositCents: 1600,
      );

      when(() => repository.listReceipts()).thenAnswer((_) async => [receipt]);

      final result = await ListReceipts(repository)();

      expect(result, [receipt]);
    });
  });

  group('GetDashboardSummary', () {
    test('delega a consulta do painel', () async {
      final repository = _MockDashboardRepository();
      const summary = DashboardSummary(
        todayBookings: 4,
        confirmedBookings: 2,
        completedBookings: 1,
        netRevenueCents: 8000,
        occupancyRate: 0.25,
        pendingSyncItems: 0,
      );

      when(() => repository.getSummary()).thenAnswer((_) async => summary);

      final result = await GetDashboardSummary(repository)();

      expect(result, same(summary));
    });
  });
}
