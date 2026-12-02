package com.glow.api.dto.onboarding;

import java.math.BigDecimal;
import java.util.List;

public record ServiceOnboardingDTO(
        String name,
        String description,
        int durationMinutes,
        int bufferMinutes,
        BigDecimal supplyFixedCost,
        BigDecimal fullPrice,
        List<String> eligibleEmployeeCpfs,
        String imageBase64
) {
    public ServiceOnboardingDTO(
            String name,
            String description,
            int durationMinutes,
            int bufferMinutes,
            BigDecimal supplyFixedCost,
            BigDecimal fullPrice,
            List<String> eligibleEmployeeCpfs
    ) {
        this(name, description, durationMinutes, bufferMinutes, supplyFixedCost, fullPrice, eligibleEmployeeCpfs, null);
    }
}

