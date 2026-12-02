package com.glow.api.dto.financial;

public record PayoutExecutionRequest(
        String employeeCpf,
        long amountCents,
        String pixKey,
        boolean isAdvance,
        String note
) {}

