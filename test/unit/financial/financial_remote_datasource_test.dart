import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/database/app_database.dart';
import 'package:glow/features/financial/data/datasources/financial_remote_datasource.dart';
import 'package:glow/features/financial/domain/entities/financial_entities.dart';

void main() {
  late AppDatabase db;
  late FinancialRemoteDataSource dataSource;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = FinancialRemoteDataSource(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  test('fetchOwnerDashboard retorna sumario completo com equipe', () async {
    final summary = await dataSource.fetchOwnerDashboard('est_studio_noir');

    expect(summary.establishmentName, contains('Studio Noir'));
    expect(summary.grossRevenueCents, greaterThan(0));
    expect(summary.netSalonRevenueCents, greaterThan(0));
    expect(summary.totalStaffCommissionsCents, greaterThan(0));
    expect(summary.employees.length, greaterThanOrEqualTo(2));
    expect(summary.pendingAdvanceRequests, isNotEmpty);
  });

  test('settleCounter com CASH_TO_EMPLOYEE calcula deducao de caixa', () async {
    final result = await dataSource.settleCounter('est_studio_noir', {
      'bookingId': 'bk-01',
      'baseServicePriceCents': 10000,
      'depositPaidCents': 2000,
      'upsellPriceCents': 0,
      'supplyFixedCostCents': 0,
      'employeeCommissionPercent': 40.0,
      'counterPaymentMethod': 'CASH_TO_EMPLOYEE',
    });

    expect(result.totalGrossCents, 10000);
    expect(result.employeeCommissionCents, 3840);
    expect(result.cashDeductionCents, 4160);
  });

  test('settleCounter com SALON_PIX credita comissao sem deducao de caixa', () async {
    final result = await dataSource.settleCounter('est_studio_noir', {
      'bookingId': 'bk-02',
      'baseServicePriceCents': 10000,
      'depositPaidCents': 2000,
      'upsellPriceCents': 0,
      'supplyFixedCostCents': 0,
      'employeeCommissionPercent': 40.0,
      'counterPaymentMethod': 'SALON_PIX',
    });

    expect(result.totalGrossCents, 10000);
    expect(result.employeeCommissionCents, 3840);
    expect(result.cashDeductionCents, 0);
  });

  test('requestPayout e executePayout persistem e retornam status', () async {
    final payoutResp = await dataSource.executePayout('est_studio_noir', {
      'employeeCpf': '12345678901',
      'amountCents': 5000,
      'pixKey': '12345678901',
      'isAdvance': false,
    });
    expect(payoutResp['amountCents'], 5000);

    final req = await dataSource.requestPayout({
      'establishmentId': 'est_studio_noir',
      'employeeCpf': '12345678901',
      'amountCents': 3000,
      'note': 'Vale transporte',
    });
    expect(req.amountCents, 3000);
    expect(req.status, PayoutRequestStatus.pendingOwnerApproval);

    final approved = await dataSource.approvePayout(req.id);
    expect(approved, isTrue);

    final rejected = await dataSource.rejectPayout(req.id);
    expect(rejected, isTrue);
  });

  test('fetchEmployeeDashboard retorna perfil e metricas individuais', () async {
    final lucas = await dataSource.fetchEmployeeDashboard('est_studio_noir', '12345678901');
    expect(lucas.employeeName, 'Lucas P.');
    expect(lucas.availableBalanceCents, greaterThan(0));
    expect(lucas.creditLimitCents, greaterThan(0));
    expect(lucas.payoutCycle, PayoutCycle.semanal);
  });
}

