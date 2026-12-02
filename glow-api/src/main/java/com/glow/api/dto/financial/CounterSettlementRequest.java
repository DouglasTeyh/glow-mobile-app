package com.glow.api.dto.financial;

import java.math.BigDecimal;

public record CounterSettlementRequest(
        String bookingId,
        String establishmentId,
        String employeeCpf,
        long baseServicePriceCents,
        long depositPaidCents,
        long upsellPriceCents,
        long supplyFixedCostCents,
        BigDecimal employeeCommissionPercent,
        CounterSettlementMethod counterPaymentMethod,
        boolean isNoShow,
        String noShowSplitRule
) {}

