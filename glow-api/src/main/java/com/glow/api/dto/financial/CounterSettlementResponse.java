package com.glow.api.dto.financial;

public record CounterSettlementResponse(
        String bookingId,
        long totalGrossCents,
        long serviceNetAfterFeesCents,
        long employeeCommissionCents,
        long salonNetProfitCents,
        long cashDeductionCents,
        long newAvailableBalanceCents,
        long newPendingFutureBalanceCents,
        String settlementSummary
) {}

