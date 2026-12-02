import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_providers.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/financial_remote_datasource.dart';
import '../../domain/entities/financial_entities.dart';

final financialDataSourceProvider = Provider<FinancialRemoteDataSource>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return FinancialRemoteDataSource(db: db);
});

/// Establishment tied to the signed-in profile.
///
/// Falls back to the demo establishment only when the account has no
/// establishment linked (e.g. a customer account), so production data is
/// always scoped to the real owner.
final activeEstablishmentIdProvider = Provider<String>((ref) {
  final profile = ref.watch(authActiveUserProfileProvider);
  final id = profile?.establishmentId;
  if (id != null && id.trim().isNotEmpty) return id.trim();
  return const String.fromEnvironment(
    'DEMO_ESTABLISHMENT_ID',
    defaultValue: 'est_studio_noir',
  );
});

class OwnerDashboardNotifier extends AsyncNotifier<OwnerDashboardSummary> {
  @override
  Future<OwnerDashboardSummary> build() async {
    final ds = ref.watch(financialDataSourceProvider);
    return ds.fetchOwnerDashboard(ref.watch(activeEstablishmentIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final ds = ref.read(financialDataSourceProvider);
      return ds.fetchOwnerDashboard(ref.read(activeEstablishmentIdProvider));
    });
  }

  Future<CounterSettlementResult> settleCounter(Map<String, dynamic> payload) async {
    final ds = ref.read(financialDataSourceProvider);
    final result =
        await ds.settleCounter(ref.read(activeEstablishmentIdProvider), payload);

    final notifNotifier = ref.read(teamNotificationsProvider.notifier);
    await notifNotifier.notify(
      TeamNotificationType.procedureCompleted,
      'Procedimento Concluído & Comissão',
      'Comissão de R\$ ${(result.employeeCommissionCents / 100.0).toStringAsFixed(2)} liberada. Líquido salão: R\$ ${(result.salonNetProfitCents / 100.0).toStringAsFixed(2)}.',
    );

    await refresh();
    return result;
  }

  Future<void> executeDirectPayout({
    required String employeeCpf,
    required int amountCents,
    required String pixKey,
    required bool isAdvance,
    required String note,
  }) async {
    final ds = ref.read(financialDataSourceProvider);
    await ds.executePayout(ref.read(activeEstablishmentIdProvider), {
      'employeeCpf': employeeCpf,
      'amountCents': amountCents,
      'pixKey': pixKey,
      'isAdvance': isAdvance,
      'note': note,
    });

    final notifNotifier = ref.read(teamNotificationsProvider.notifier);
    await notifNotifier.notify(
      TeamNotificationType.advanceApproved,
      'Pagamento / Adiantamento Realizado',
      'Pix de R\$ ${(amountCents / 100.0).toStringAsFixed(2)} enviado para $pixKey.',
    );

    await refresh();
  }

  Future<void> approveAdvanceRequest(String requestId, String employeeName, int amountCents, String pixKey) async {
    final ds = ref.read(financialDataSourceProvider);
    await ds.approvePayout(requestId);

    final notifNotifier = ref.read(teamNotificationsProvider.notifier);
    await notifNotifier.notify(
      TeamNotificationType.advanceApproved,
      'Adiantamento Aprovado',
      'Adiantamento de R\$ ${(amountCents / 100.0).toStringAsFixed(2)} para $employeeName ($pixKey) aprovado e transferido via Pix!',
    );

    await refresh();
  }

  Future<void> rejectAdvanceRequest(String requestId, String employeeName, int amountCents) async {
    final ds = ref.read(financialDataSourceProvider);
    await ds.rejectPayout(requestId);

    final notifNotifier = ref.read(teamNotificationsProvider.notifier);
    await notifNotifier.notify(
      TeamNotificationType.advanceRejected,
      'Solicitação Recusada',
      'Solicitação de adiantamento de R\$ ${(amountCents / 100.0).toStringAsFixed(2)} de $employeeName foi recusada.',
    );

    await refresh();
  }
}

final ownerDashboardProvider =
    AsyncNotifierProvider<OwnerDashboardNotifier, OwnerDashboardSummary>(
  OwnerDashboardNotifier.new,
);

class ActiveEmployeeCpfNotifier extends Notifier<String> {
  @override
  String build() {
    final profile = ref.read(authActiveUserProfileProvider);
    final digits = profile?.cpfCnpj.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    if (digits.length == 11) return digits;
    return const String.fromEnvironment(
      'DEMO_EMPLOYEE_CPF',
      defaultValue: '12345678901',
    );
  }

  void setCpf(String cpf) => state = cpf;
}

final activeEmployeeCpfProvider =
    NotifierProvider<ActiveEmployeeCpfNotifier, String>(
  ActiveEmployeeCpfNotifier.new,
);

class EmployeeDashboardNotifier extends AsyncNotifier<EmployeeDashboardSummary> {
  @override
  Future<EmployeeDashboardSummary> build() async {
    final cpf = ref.watch(activeEmployeeCpfProvider);
    final ds = ref.watch(financialDataSourceProvider);
    return ds.fetchEmployeeDashboard(
      ref.watch(activeEstablishmentIdProvider),
      cpf,
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final cpf = ref.read(activeEmployeeCpfProvider);
      final ds = ref.read(financialDataSourceProvider);
      return ds.fetchEmployeeDashboard(
        ref.read(activeEstablishmentIdProvider),
        cpf,
      );
    });
  }

  Future<void> requestAdvance({
    required int amountCents,
    required String note,
    required String employeeName,
    required String corporateEmail,
    required String pixKey,
  }) async {
    final cpf = ref.read(activeEmployeeCpfProvider);
    final ds = ref.read(financialDataSourceProvider);
    await ds.requestPayout({
      'establishmentId': ref.read(activeEstablishmentIdProvider),
      'employeeCpf': cpf,
      'employeeName': employeeName,
      'corporateEmail': corporateEmail,
      'pixKey': pixKey,
      'amountCents': amountCents,
      'note': note,
    });

    final notifNotifier = ref.read(teamNotificationsProvider.notifier);
    await notifNotifier.notify(
      TeamNotificationType.advanceRequested,
      'Solicitação de Adiantamento Enviada',
      '$employeeName solicitou R\$ ${(amountCents / 100.0).toStringAsFixed(2)} de adiantamento (Vale). Aguardando gestor.',
    );

    await refresh();
  }

  Future<void> blockSchedule({
    required String date,
    required String startTime,
    required String endTime,
    required String reason,
  }) async {
    final cpf = ref.read(activeEmployeeCpfProvider);
    final ds = ref.read(financialDataSourceProvider);
    await ds.blockSchedule(cpf, {
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'reason': reason,
    });

    final notifNotifier = ref.read(teamNotificationsProvider.notifier);
    await notifNotifier.notify(
      TeamNotificationType.procedureCompleted,
      'Bloqueio de Horário Ativo',
      'Horário $startTime às $endTime bloqueado em $date ($reason).',
    );

    await refresh();
  }
}

final employeeDashboardProvider =
    AsyncNotifierProvider<EmployeeDashboardNotifier, EmployeeDashboardSummary>(
  EmployeeDashboardNotifier.new,
);

class TeamNotificationsNotifier extends Notifier<List<TeamNotification>> {
  @override
  List<TeamNotification> build() {
    return [
      TeamNotification(
        id: 'notif_init_01',
        title: 'Novo Agendamento Confirmado',
        body: 'Corte Feminino às 10:30 com Lucas P. Sinal R\$ 15,00 processado via Pix.',
        type: TeamNotificationType.newBooking,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        isRead: false,
      ),
      TeamNotification(
        id: 'notif_init_02',
        title: 'Fechamento de Ciclo de Repasse',
        body: 'Hoje é dia de fechamento semanal de Lucas P. (Saldo a pagar: R\$ 245,00).',
        type: TeamNotificationType.payoutDue,
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        isRead: false,
      ),
    ];
  }

  Future<void> notify(TeamNotificationType type, String title, String body) async {
    final item = TeamNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      type: type,
      timestamp: DateTime.now(),
      isRead: false,
    );

    state = [item, ...state];

    final notifService = ref.read(notificationServiceProvider);
    await notifService.showNotification(
      title: 'GLOW • $title',
      body: body,
    );

    final db = ref.read(appDatabaseProvider);
    try {
      await db.enqueueSyncOperation(
        entity: 'team_notification',
        operation: 'DISPATCH_NOTIFICATION',
        payloadMap: item.toJson(),
      );
    } catch (_) {}
  }

  void markAllAsRead() {
    state = state.map((n) => n.copyWith(isRead: true)).toList();
  }
}

final teamNotificationsProvider =
    NotifierProvider<TeamNotificationsNotifier, List<TeamNotification>>(
  TeamNotificationsNotifier.new,
);
