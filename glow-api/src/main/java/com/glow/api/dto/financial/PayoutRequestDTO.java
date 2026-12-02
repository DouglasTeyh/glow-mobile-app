package com.glow.api.dto.financial;

public record PayoutRequestDTO(
        String id,
        String establishmentId,
        String employeeCpf,
        String employeeName,
        String corporateEmail,
        String pixKey,
        long amountCents,
        String note,
        PayoutRequestStatus status,
        String requestedAt,
        String reviewedAt
) {}

