package com.glow.api.dto.financial;

import java.util.List;

public record EmployeeDashboardSummaryDTO(
        String establishmentId,
        String employeeCpf,
        String employeeName,
        String corporateEmail,
        String pixKey,
        long todayEarningsCents,
        long availableBalanceCents,
        long pendingFutureBalanceCents,
        long creditLimitCents,
        int completedProceduresCount,
        long averageTicketCents,
        double ratingAverage,
        int reviewCount,
        PayoutCycle payoutCycle,
        String nextScheduledPayoutDate,
        List<PayoutRequestDTO> recentPayoutRequests
) {}

