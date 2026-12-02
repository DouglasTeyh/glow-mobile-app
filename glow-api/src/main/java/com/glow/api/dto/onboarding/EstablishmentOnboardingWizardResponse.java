package com.glow.api.dto.onboarding;

import java.util.List;

public record EstablishmentOnboardingWizardResponse(
        String establishmentId,
        String establishmentName,
        String status,
        String ownerFullName,
        String ownerCpf,
        String ownerPersonalEmail,
        String ownerCorporateEmail,
        String ownerInitialPassword,
        boolean ownerMustChangePassword,
        String ownerPixKeyType,
        String ownerPixKey,
        String asaasWalletId,
        List<EmployeeOnboardingDTO> employees,
        List<ServiceOnboardingDTO> services,
        String addressSummary,
        Double latitude,
        Double longitude,
        String city,
        String state,
        String noShowSplitRule,
        String createdAt,
        String logoBase64,
        String bannerBase64
) {}

