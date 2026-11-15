import 'dart:convert';
import 'dart:io';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/financial_entities.dart';

class FinancialRemoteDataSource {
  final AppDatabase db;
  final String baseUrl;

  const FinancialRemoteDataSource({
    required this.db,
    this.baseUrl = 'http://127.0.0.1:8000',
  });

  Future<OwnerDashboardSummary> fetchOwnerDashboard(String establishmentId) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.getUrl(Uri.parse('$baseUrl/api/v1/establishments/$establishmentId/financial-dashboard'));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final map = jsonDecode(body) as Map<String, dynamic>;
        return OwnerDashboardSummary.fromJson(map);
      }
    } catch (_) {}

    return OwnerDashboardSummary(
      establishmentId: establishmentId,
      establishmentName: 'Studio Noir Beleza & Estética',
      grossRevenueCents: 385000,
      netSalonRevenueCents: 345000,
      totalStaffCommissionsCents: 138000,
      netOwnerProfitCents: 207000,
      employees: const [
        EmployeeFinancialProfile(
          employeeCpf: '12345678901',
          employeeName: 'Lucas P.',
          corporateEmail: 'lucas272006.studionoirbeleza@glow.com',
          pixKey: '12345678901',
          payoutCycle: PayoutCycle.semanal,
          commissionPercent: 40.0,
          availableBalanceCents: 24500,
          pendingFutureBalanceCents: 1500,
          completedProceduresToday: 3,
          completedProceduresWeek: 14,
          completedProceduresMonth: 52,
          totalRevenueGeneratedCents: 390000,
          ratingAverage: 4.9,
          reviewCount: 98,
          creditLimitCents: 20000,
          nextScheduledPayoutDate: '2026-11-17',
        ),
        EmployeeFinancialProfile(
          employeeCpf: '98765432100',
          employeeName: 'Carla M.',
          corporateEmail: 'carla101995.studionoirbeleza@glow.com',
          pixKey: '98765432100',
          payoutCycle: PayoutCycle.quinzenal,
          commissionPercent: 45.0,
          availableBalanceCents: 41200,
          pendingFutureBalanceCents: 3200,
          completedProceduresToday: 2,
          completedProceduresWeek: 11,
          completedProceduresMonth: 45,
          totalRevenueGeneratedCents: 360000,
          ratingAverage: 5.0,
          reviewCount: 112,
          creditLimitCents: 30000,
          nextScheduledPayoutDate: '2026-11-20',
        ),
      ],
      pendingAdvanceRequests: const [
        PayoutRequest(
          id: 'req_vale_01',
          establishmentId: 'est_studio_noir',
          employeeCpf: '12345678901',
          employeeName: 'Lucas P.',
          corporateEmail: 'lucas272006.studionoirbeleza@glow.com',
          pixKey: '12345678901',
          amountCents: 10000,
          note: 'Adiantamento transporte semana',
          status: PayoutRequestStatus.pendingOwnerApproval,
          requestedAt: '2026-11-15',
        ),
      ],
    );
  }

  Future<CounterSettlementResult> settleCounter(String establishmentId, Map<String, dynamic> payload) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.postUrl(Uri.parse('$baseUrl/api/v1/establishments/$establishmentId/counter-settlement'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(payload));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final map = jsonDecode(body) as Map<String, dynamic>;
        return CounterSettlementResult.fromJson(map);
      }
    } catch (_) {}

    await db.enqueueSyncOperation(
      entity: 'counter_settlement',
      operation: 'SETTLE_COUNTER',
      payloadMap: {
        'id': payload['bookingId'] ?? 'settle_${DateTime.now().millisecondsSinceEpoch}',
        ...payload,
      },
    );

    final base = (payload['baseServicePriceCents'] as num?)?.toInt() ?? 7500;
    final upsell = (payload['upsellPriceCents'] as num?)?.toInt() ?? 0;
    final total = base + upsell;
    final net = total - 399;
    final pct = (payload['employeeCommissionPercent'] as num?)?.toDouble() ?? 40.0;
    final comm = (net * (pct / 100.0)).round();

    final isCash = payload['counterPaymentMethod'] == 'CASH_TO_EMPLOYEE';
    final deposit = (payload['depositPaidCents'] as num?)?.toInt() ?? 1500;
    final cashAtCounter = (base - deposit) + upsell;
    final deduction = isCash ? (cashAtCounter - comm).clamp(0, 99999999) : 0;

    return CounterSettlementResult(
      bookingId: payload['bookingId']?.toString() ?? 'bk_offline',
      totalGrossCents: total,
      serviceNetAfterFeesCents: net,
      employeeCommissionCents: comm,
      salonNetProfitCents: net - comm,
      cashDeductionCents: deduction,
      newAvailableBalanceCents: 24500 + comm - deduction,
      newPendingFutureBalanceCents: 0,
      settlementSummary: 'Liquidação processada offline (Sincronização Drift Pendente)',
    );
  }

  Future<Map<String, dynamic>> executePayout(String establishmentId, Map<String, dynamic> payload) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.postUrl(Uri.parse('$baseUrl/api/v1/establishments/$establishmentId/payouts'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(payload));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        return jsonDecode(body) as Map<String, dynamic>;
      }
    } catch (_) {}

    await db.enqueueSyncOperation(
      entity: 'payout_execution',
      operation: 'EXECUTE_PAYOUT',
      payloadMap: {
        'id': 'payout_${DateTime.now().millisecondsSinceEpoch}',
        ...payload,
      },
    );

    return {
      'payoutId': 'pay_offline_${DateTime.now().millisecondsSinceEpoch}',
      'transferStatus': 'QUEUED_DRIFT',
      'amountCents': payload['amountCents'],
      'transactionDate': DateTime.now().toIso8601String(),
    };
  }

  Future<EmployeeDashboardSummary> fetchEmployeeDashboard(String establishmentId, String employeeCpf) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.getUrl(Uri.parse('$baseUrl/api/v1/establishments/$establishmentId/employees/$employeeCpf/dashboard'));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final map = jsonDecode(body) as Map<String, dynamic>;
        return EmployeeDashboardSummary.fromJson(map);
      }
    } catch (_) {}

    final isLucas = employeeCpf.contains('1234') || employeeCpf.contains('lucas');
    return EmployeeDashboardSummary(
      establishmentId: establishmentId,
      employeeCpf: employeeCpf,
      employeeName: isLucas ? 'Lucas P.' : 'Carla M.',
      corporateEmail: isLucas ? 'lucas272006.studionoirbeleza@glow.com' : 'carla101995.studionoirbeleza@glow.com',
      pixKey: employeeCpf,
      todayEarningsCents: isLucas ? 12250 : 20600,
      availableBalanceCents: isLucas ? 24500 : 41200,
      pendingFutureBalanceCents: isLucas ? 1500 : 3200,
      creditLimitCents: isLucas ? 20000 : 30000,
      completedProceduresCount: isLucas ? 52 : 45,
      averageTicketCents: isLucas ? 7500 : 8000,
      ratingAverage: isLucas ? 4.9 : 5.0,
      reviewCount: isLucas ? 98 : 112,
      payoutCycle: isLucas ? PayoutCycle.semanal : PayoutCycle.quinzenal,
      nextScheduledPayoutDate: '2026-11-17',
      recentPayoutRequests: [
        PayoutRequest(
          id: 'req_vale_01',
          establishmentId: establishmentId,
          employeeCpf: employeeCpf,
          employeeName: isLucas ? 'Lucas P.' : 'Carla M.',
          corporateEmail: isLucas ? 'lucas272006.studionoirbeleza@glow.com' : 'carla101995.studionoirbeleza@glow.com',
          pixKey: employeeCpf,
          amountCents: 10000,
          note: 'Adiantamento transporte semana',
          status: PayoutRequestStatus.pendingOwnerApproval,
          requestedAt: '2026-11-15',
        ),
      ],
    );
  }

  Future<PayoutRequest> requestPayout(Map<String, dynamic> payload) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.postUrl(Uri.parse('$baseUrl/api/v1/payout-requests'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(payload));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        return PayoutRequest.fromJson(jsonDecode(body) as Map<String, dynamic>);
      }
    } catch (_) {}

    final id = 'req_offline_${DateTime.now().millisecondsSinceEpoch}';
    await db.enqueueSyncOperation(
      entity: 'payout_request',
      operation: 'REQUEST_PAYOUT',
      payloadMap: {
        'id': id,
        ...payload,
      },
    );

    return PayoutRequest(
      id: id,
      establishmentId: payload['establishmentId']?.toString() ?? 'est_studio_noir',
      employeeCpf: payload['employeeCpf']?.toString() ?? '',
      employeeName: payload['employeeName']?.toString() ?? 'Profissional',
      corporateEmail: payload['corporateEmail']?.toString() ?? '',
      pixKey: payload['pixKey']?.toString() ?? '',
      amountCents: (payload['amountCents'] as num?)?.toInt() ?? 0,
      note: payload['note']?.toString() ?? '',
      status: PayoutRequestStatus.pendingOwnerApproval,
      requestedAt: DateTime.now().toIso8601String(),
    );
  }

  Future<bool> approvePayout(String requestId) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.patchUrl(Uri.parse('$baseUrl/api/v1/payout-requests/$requestId/approve'));
      final res = await req.close();
      if (res.statusCode == 200) return true;
    } catch (_) {}

    await db.enqueueSyncOperation(
      entity: 'payout_approval',
      operation: 'APPROVE_PAYOUT',
      payloadMap: {'id': requestId},
    );
    return true;
  }

  Future<bool> rejectPayout(String requestId) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.patchUrl(Uri.parse('$baseUrl/api/v1/payout-requests/$requestId/reject'));
      final res = await req.close();
      if (res.statusCode == 200) return true;
    } catch (_) {}

    await db.enqueueSyncOperation(
      entity: 'payout_rejection',
      operation: 'REJECT_PAYOUT',
      payloadMap: {'id': requestId},
    );
    return true;
  }

  Future<void> blockSchedule(String employeeCpf, Map<String, dynamic> payload) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.postUrl(Uri.parse('$baseUrl/api/v1/establishments/est_studio_noir/employees/$employeeCpf/schedule-blocks'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(payload));
      await req.close();
    } catch (_) {}

    await db.enqueueSyncOperation(
      entity: 'schedule_block',
      operation: 'BLOCK_SCHEDULE',
      payloadMap: {
        'id': 'block_${DateTime.now().millisecondsSinceEpoch}',
        'employeeCpf': employeeCpf,
        ...payload,
      },
    );
  }
}
