package com.glow.api.dto.financial;

public record PayoutExecutionResponse(
        String payoutId,
        String employeeCpf,
        long amountCents,
        String transferStatus,
        String asaasTransferId,
        String transactionDate,
        long remainingAvailableBalanceCents
) {}

