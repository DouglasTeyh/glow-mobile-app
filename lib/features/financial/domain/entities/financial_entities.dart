import '../../../../core/utils/formatters.dart';

enum CounterSettlementMethod {
  salonPix,
  salonPosCard,
  cashToEmployee;

  String get label => switch (this) {
    CounterSettlementMethod.salonPix => 'Pix do Salão',
    CounterSettlementMethod.salonPosCard => 'Cartão Maquininha Salão',
    CounterSettlementMethod.cashToEmployee => 'Dinheiro na Mão do Profissional',
  };

  String get apiValue => switch (this) {
    CounterSettlementMethod.salonPix => 'SALON_PIX',
    CounterSettlementMethod.salonPosCard => 'SALON_POS_CARD',
    CounterSettlementMethod.cashToEmployee => 'CASH_TO_EMPLOYEE',
  };
}

enum PayoutRequestStatus {
  pendingOwnerApproval,
  approvedPaid,
  rejected;

  String get label => switch (this) {
    PayoutRequestStatus.pendingOwnerApproval => 'Pendente de Aprovação',
    PayoutRequestStatus.approvedPaid => 'Aprovado & Pago',
    PayoutRequestStatus.rejected => 'Recusado',
  };

  static PayoutRequestStatus fromString(String val) => switch (val) {
    'APPROVED_PAID' => PayoutRequestStatus.approvedPaid,
    'REJECTED' => PayoutRequestStatus.rejected,
    _ => PayoutRequestStatus.pendingOwnerApproval,
  };
}

enum PayoutCycle {
  diario,
  semanal,
  quinzenal,
  mensal;

  String get label => switch (this) {
    PayoutCycle.diario => 'Diário',
    PayoutCycle.semanal => 'Semanal',
    PayoutCycle.quinzenal => 'Quinzenal',
    PayoutCycle.mensal => 'Mensal',
  };

  static PayoutCycle fromString(String val) => switch (val) {
    'DIARIO' => PayoutCycle.diario,
    'QUINZENAL' => PayoutCycle.quinzenal,
    'MENSAL' => PayoutCycle.mensal,
    _ => PayoutCycle.semanal,
  };
}

enum TeamNotificationType {
  newBooking,
  procedureCompleted,
  advanceRequested,
  advanceApproved,
  advanceRejected,
  payoutDue;

  String get titlePrefix => switch (this) {
    TeamNotificationType.newBooking => 'Novo Agendamento Confirmado',
    TeamNotificationType.procedureCompleted => 'Procedimento Concluído & Comissão',
    TeamNotificationType.advanceRequested => 'Solicitação de Adiantamento (Vale)',
    TeamNotificationType.advanceApproved => 'Adiantamento / Pagamento Aprovado',
    TeamNotificationType.advanceRejected => 'Solicitação de Adiantamento Recusada',
    TeamNotificationType.payoutDue => 'Fechamento de Ciclo de Repasse',
  };
}

class TeamNotification {
  const TeamNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final TeamNotificationType type;
  final DateTime timestamp;
  final bool isRead;

  TeamNotification copyWith({bool? isRead}) => TeamNotification(
    id: id,
    title: title,
    body: body,
    type: type,
    timestamp: timestamp,
    isRead: isRead ?? this.isRead,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'type': type.name,
    'timestamp': timestamp.toIso8601String(),
    'isRead': isRead,
  };

  factory TeamNotification.fromJson(Map<String, dynamic> json) => TeamNotification(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    type: TeamNotificationType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => TeamNotificationType.newBooking,
    ),
    timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
    isRead: json['isRead'] as bool? ?? false,
  );
}

class EmployeeFinancialProfile {
  const EmployeeFinancialProfile({
    required this.employeeCpf,
    required this.employeeName,
    required this.corporateEmail,
    required this.pixKey,
    required this.payoutCycle,
    required this.commissionPercent,
    required this.availableBalanceCents,
    required this.pendingFutureBalanceCents,
    required this.completedProceduresToday,
    required this.completedProceduresWeek,
    required this.completedProceduresMonth,
    required this.totalRevenueGeneratedCents,
    required this.ratingAverage,
    required this.reviewCount,
    required this.creditLimitCents,
    required this.nextScheduledPayoutDate,
  });

  final String employeeCpf;
  final String employeeName;
  final String corporateEmail;
  final String pixKey;
  final PayoutCycle payoutCycle;
  final double commissionPercent;
  final int availableBalanceCents;
  final int pendingFutureBalanceCents;
  final int completedProceduresToday;
  final int completedProceduresWeek;
  final int completedProceduresMonth;
  final int totalRevenueGeneratedCents;
  final double ratingAverage;
  final int reviewCount;
  final int creditLimitCents;
  final String nextScheduledPayoutDate;

  String get formattedAvailableBalance => Formatters.currencyFromCents(availableBalanceCents);
  String get formattedPendingFutureBalance => Formatters.currencyFromCents(pendingFutureBalanceCents);
  String get formattedCreditLimit => Formatters.currencyFromCents(creditLimitCents);
  String get formattedTotalRevenue => Formatters.currencyFromCents(totalRevenueGeneratedCents);

  int get averageTicketCents => completedProceduresMonth > 0
      ? totalRevenueGeneratedCents ~/ completedProceduresMonth
      : 7500;
  String get formattedAverageTicket => Formatters.currencyFromCents(averageTicketCents);

  factory EmployeeFinancialProfile.fromJson(Map<String, dynamic> json) => EmployeeFinancialProfile(
    employeeCpf: json['employeeCpf'] as String? ?? '',
    employeeName: json['employeeName'] as String? ?? 'Profissional',
    corporateEmail: json['corporateEmail'] as String? ?? '',
    pixKey: json['pixKey'] as String? ?? '',
    payoutCycle: PayoutCycle.fromString(json['payoutCycle'] as String? ?? 'SEMANAL'),
    commissionPercent: (json['commissionPercent'] as num?)?.toDouble() ?? 40.0,
    availableBalanceCents: (json['availableBalanceCents'] as num?)?.toInt() ?? 0,
    pendingFutureBalanceCents: (json['pendingFutureBalanceCents'] as num?)?.toInt() ?? 0,
    completedProceduresToday: (json['completedProceduresToday'] as num?)?.toInt() ?? 0,
    completedProceduresWeek: (json['completedProceduresWeek'] as num?)?.toInt() ?? 0,
    completedProceduresMonth: (json['completedProceduresMonth'] as num?)?.toInt() ?? 0,
    totalRevenueGeneratedCents: (json['totalRevenueGeneratedCents'] as num?)?.toInt() ?? 0,
    ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 5.0,
    reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
    creditLimitCents: (json['creditLimitCents'] as num?)?.toInt() ?? 20000,
    nextScheduledPayoutDate: json['nextScheduledPayoutDate'] as String? ?? '',
  );
}

class PayoutRequest {
  const PayoutRequest({
    required this.id,
    required this.establishmentId,
    required this.employeeCpf,
    required this.employeeName,
    required this.corporateEmail,
    required this.pixKey,
    required this.amountCents,
    required this.note,
    required this.status,
    required this.requestedAt,
    this.reviewedAt,
  });

  final String id;
  final String establishmentId;
  final String employeeCpf;
  final String employeeName;
  final String corporateEmail;
  final String pixKey;
  final int amountCents;
  final String note;
  final PayoutRequestStatus status;
  final String requestedAt;
  final String? reviewedAt;

  String get formattedAmount => Formatters.currencyFromCents(amountCents);

  factory PayoutRequest.fromJson(Map<String, dynamic> json) => PayoutRequest(
    id: json['id'] as String? ?? '',
    establishmentId: json['establishmentId'] as String? ?? '',
    employeeCpf: json['employeeCpf'] as String? ?? '',
    employeeName: json['employeeName'] as String? ?? 'Profissional',
    corporateEmail: json['corporateEmail'] as String? ?? '',
    pixKey: json['pixKey'] as String? ?? '',
    amountCents: (json['amountCents'] as num?)?.toInt() ?? 0,
    note: json['note'] as String? ?? '',
    status: PayoutRequestStatus.fromString(json['status'] as String? ?? 'PENDING_OWNER_APPROVAL'),
    requestedAt: json['requestedAt'] as String? ?? '',
    reviewedAt: json['reviewedAt'] as String?,
  );
}

class OwnerDashboardSummary {
  const OwnerDashboardSummary({
    required this.establishmentId,
    required this.establishmentName,
    required this.grossRevenueCents,
    required this.netSalonRevenueCents,
    required this.totalStaffCommissionsCents,
    required this.netOwnerProfitCents,
    required this.employees,
    required this.pendingAdvanceRequests,
  });

  final String establishmentId;
  final String establishmentName;
  final int grossRevenueCents;
  final int netSalonRevenueCents;
  final int totalStaffCommissionsCents;
  final int netOwnerProfitCents;
  final List<EmployeeFinancialProfile> employees;
  final List<PayoutRequest> pendingAdvanceRequests;

  String get formattedGrossRevenue => Formatters.currencyFromCents(grossRevenueCents);
  String get formattedNetSalonRevenue => Formatters.currencyFromCents(netSalonRevenueCents);
  String get formattedTotalStaffCommissions => Formatters.currencyFromCents(totalStaffCommissionsCents);
  String get formattedNetOwnerProfit => Formatters.currencyFromCents(netOwnerProfitCents);

  factory OwnerDashboardSummary.fromJson(Map<String, dynamic> json) => OwnerDashboardSummary(
    establishmentId: json['establishmentId'] as String? ?? '',
    establishmentName: json['establishmentName'] as String? ?? 'Studio Noir',
    grossRevenueCents: (json['grossRevenueCents'] as num?)?.toInt() ?? 0,
    netSalonRevenueCents: (json['netSalonRevenueCents'] as num?)?.toInt() ?? 0,
    totalStaffCommissionsCents: (json['totalStaffCommissionsCents'] as num?)?.toInt() ?? 0,
    netOwnerProfitCents: (json['netOwnerProfitCents'] as num?)?.toInt() ?? 0,
    employees: ((json['employees'] as List?) ?? [])
        .map((e) => EmployeeFinancialProfile.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    pendingAdvanceRequests: ((json['pendingAdvanceRequests'] as List?) ?? [])
        .map((e) => PayoutRequest.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}

class EmployeeDashboardSummary {
  const EmployeeDashboardSummary({
    required this.establishmentId,
    required this.employeeCpf,
    required this.employeeName,
    required this.corporateEmail,
    required this.pixKey,
    required this.todayEarningsCents,
    required this.availableBalanceCents,
    required this.pendingFutureBalanceCents,
    required this.creditLimitCents,
    required this.completedProceduresCount,
    required this.averageTicketCents,
    required this.ratingAverage,
    required this.reviewCount,
    required this.payoutCycle,
    required this.nextScheduledPayoutDate,
    required this.recentPayoutRequests,
  });

  final String establishmentId;
  final String employeeCpf;
  final String employeeName;
  final String corporateEmail;
  final String pixKey;
  final int todayEarningsCents;
  final int availableBalanceCents;
  final int pendingFutureBalanceCents;
  final int creditLimitCents;
  final int completedProceduresCount;
  final int averageTicketCents;
  final double ratingAverage;
  final int reviewCount;
  final PayoutCycle payoutCycle;
  final String nextScheduledPayoutDate;
  final List<PayoutRequest> recentPayoutRequests;

  String get formattedTodayEarnings => Formatters.currencyFromCents(todayEarningsCents);
  String get formattedAvailableBalance => Formatters.currencyFromCents(availableBalanceCents);
  String get formattedPendingFutureBalance => Formatters.currencyFromCents(pendingFutureBalanceCents);
  String get formattedCreditLimit => Formatters.currencyFromCents(creditLimitCents);
  String get formattedAverageTicket => Formatters.currencyFromCents(averageTicketCents);

  factory EmployeeDashboardSummary.fromJson(Map<String, dynamic> json) => EmployeeDashboardSummary(
    establishmentId: json['establishmentId'] as String? ?? '',
    employeeCpf: json['employeeCpf'] as String? ?? '',
    employeeName: json['employeeName'] as String? ?? 'Profissional',
    corporateEmail: json['corporateEmail'] as String? ?? '',
    pixKey: json['pixKey'] as String? ?? '',
    todayEarningsCents: (json['todayEarningsCents'] as num?)?.toInt() ?? 0,
    availableBalanceCents: (json['availableBalanceCents'] as num?)?.toInt() ?? 0,
    pendingFutureBalanceCents: (json['pendingFutureBalanceCents'] as num?)?.toInt() ?? 0,
    creditLimitCents: (json['creditLimitCents'] as num?)?.toInt() ?? 20000,
    completedProceduresCount: (json['completedProceduresCount'] as num?)?.toInt() ?? 0,
    averageTicketCents: (json['averageTicketCents'] as num?)?.toInt() ?? 7500,
    ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 5.0,
    reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
    payoutCycle: PayoutCycle.fromString(json['payoutCycle'] as String? ?? 'SEMANAL'),
    nextScheduledPayoutDate: json['nextScheduledPayoutDate'] as String? ?? '',
    recentPayoutRequests: ((json['recentPayoutRequests'] as List?) ?? [])
        .map((e) => PayoutRequest.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}

class CounterSettlementResult {
  const CounterSettlementResult({
    required this.bookingId,
    required this.totalGrossCents,
    required this.serviceNetAfterFeesCents,
    required this.employeeCommissionCents,
    required this.salonNetProfitCents,
    required this.cashDeductionCents,
    required this.newAvailableBalanceCents,
    required this.newPendingFutureBalanceCents,
    required this.settlementSummary,
  });

  final String bookingId;
  final int totalGrossCents;
  final int serviceNetAfterFeesCents;
  final int employeeCommissionCents;
  final int salonNetProfitCents;
  final int cashDeductionCents;
  final int newAvailableBalanceCents;
  final int newPendingFutureBalanceCents;
  final String settlementSummary;

  factory CounterSettlementResult.fromJson(Map<String, dynamic> json) => CounterSettlementResult(
    bookingId: json['bookingId'] as String? ?? '',
    totalGrossCents: (json['totalGrossCents'] as num?)?.toInt() ?? 0,
    serviceNetAfterFeesCents: (json['serviceNetAfterFeesCents'] as num?)?.toInt() ?? 0,
    employeeCommissionCents: (json['employeeCommissionCents'] as num?)?.toInt() ?? 0,
    salonNetProfitCents: (json['salonNetProfitCents'] as num?)?.toInt() ?? 0,
    cashDeductionCents: (json['cashDeductionCents'] as num?)?.toInt() ?? 0,
    newAvailableBalanceCents: (json['newAvailableBalanceCents'] as num?)?.toInt() ?? 0,
    newPendingFutureBalanceCents: (json['newPendingFutureBalanceCents'] as num?)?.toInt() ?? 0,
    settlementSummary: json['settlementSummary'] as String? ?? '',
  );
}

