package com.glow.api.dto;

public record EstablishmentResponse(
        String id,
        String name,
        String email,
        String cpfCnpj,
        String asaasAccountId,
        String asaasWalletId,
        String feePayerMode,
        String city,
        String state,
        String category,
        String createdAt
) {}

