package com.glow.api.dto.financial;

import java.util.List;

public record OwnerDashboardSummaryDTO(
        String establishmentId,
        String establishmentName,
        long grossRevenueCents,
        long netSalonRevenueCents,
        long totalStaffCommissionsCents,
        long netOwnerProfitCents,
        List<EmployeeFinancialProfileDTO> employees,
        List<PayoutRequestDTO> pendingAdvanceRequests
) {}

