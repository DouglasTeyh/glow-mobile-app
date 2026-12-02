package com.glow.api.dto.financial;

import java.math.BigDecimal;

public record EmployeeFinancialProfileDTO(
        String employeeCpf,
        String employeeName,
        String corporateEmail,
        String pixKey,
        PayoutCycle payoutCycle,
        BigDecimal commissionPercent,
        long availableBalanceCents,
        long pendingFutureBalanceCents,
        int completedProceduresToday,
        int completedProceduresWeek,
        int completedProceduresMonth,
        long totalRevenueGeneratedCents,
        double ratingAverage,
        int reviewCount,
        long creditLimitCents,
        String nextScheduledPayoutDate
) {}

