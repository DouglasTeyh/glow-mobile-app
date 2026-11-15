package com.glow.api.dto.onboarding;

import java.math.BigDecimal;
import java.util.List;

public record EmployeeOnboardingDTO(
        String fullName,
        String cpf,
        String birthDate,
        String address,
        List<String> specialties,
        String pixKeyType,
        String pixKey,
        String personalEmail,
        String initialPassword,
        BigDecimal commissionPercentage,
        String payoutCycle,
        List<String> workingDays,
        String entryTime,
        String breakTime,
        String exitTime,
        String corporateEmail,
        boolean mustChangePassword
) {
    public EmployeeOnboardingDTO withCorporateCredentials(String corporateEmail, boolean mustChangePassword) {
        return new EmployeeOnboardingDTO(
                this.fullName,
                this.cpf,
                this.birthDate,
                this.address,
                this.specialties,
                this.pixKeyType,
                this.pixKey,
                this.personalEmail,
                this.initialPassword,
                this.commissionPercentage != null ? this.commissionPercentage : new BigDecimal("50.00"),
                this.payoutCycle != null ? this.payoutCycle : "MONTHLY",
                this.workingDays != null ? this.workingDays : List.of("SEG", "TER", "QUA", "QUI", "SEX", "SAB"),
                this.entryTime != null ? this.entryTime : "09:00",
                this.breakTime != null ? this.breakTime : "12:00-13:00",
                this.exitTime != null ? this.exitTime : "18:00",
                corporateEmail,
                mustChangePassword
        );
    }
}

