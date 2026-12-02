package com.glow.api.dto.onboarding;

import java.util.List;

public record EstablishmentOnboardingWizardRequest(
        String establishmentName,
        String cpfCnpj,
        List<String> categories,
        String street,
        String number,
        String complement,
        String neighborhood,
        String city,
        String cep,
        String state,
        List<String> operatingDays,
        String openingHour,
        String closingHour,
        String noShowSplitRule,
        Double latitude,
        Double longitude,
        String ownerFullName,
        String ownerCpf,
        String ownerBirthDate,
        String ownerAddress,
        List<String> ownerSpecialties,
        String ownerPersonalEmail,
        String ownerInitialPassword,
        String ownerPixKeyType,
        String ownerPixKey,
        List<EmployeeOnboardingDTO> employees,
        List<ServiceOnboardingDTO> services,
        String logoBase64,
        String bannerBase64
) {
    public EstablishmentOnboardingWizardRequest {
        if (number == null || number.isBlank()) number = "S/N";
        if (city == null || city.isBlank()) city = "Palmares";
        if (state == null || state.isBlank()) state = "PE";
        if (cep == null || cep.isBlank()) cep = "55540000";
        if (latitude == null) latitude = -8.6833;
        if (longitude == null) longitude = -35.5922;
        if (noShowSplitRule == null || noShowSplitRule.isBlank()) noShowSplitRule = "100_SALON";
        if (openingHour == null || openingHour.isBlank()) openingHour = "09:00";
        if (closingHour == null || closingHour.isBlank()) closingHour = "19:00";
        if (employees == null) employees = List.of();
        if (services == null) services = List.of();
    }

    public EstablishmentOnboardingWizardRequest(
            String establishmentName,
            String cpfCnpj,
            List<String> categories,
            String street,
            String number,
            String complement,
            String neighborhood,
            String city,
            String cep,
            String state,
            List<String> operatingDays,
            String openingHour,
            String closingHour,
            String noShowSplitRule,
            Double latitude,
            Double longitude,
            String ownerFullName,
            String ownerCpf,
            String ownerBirthDate,
            String ownerAddress,
            List<String> ownerSpecialties,
            String ownerPersonalEmail,
            String ownerInitialPassword,
            String ownerPixKeyType,
            String ownerPixKey,
            List<EmployeeOnboardingDTO> employees,
            List<ServiceOnboardingDTO> services
    ) {
        this(establishmentName, cpfCnpj, categories, street, number, complement, neighborhood, city, cep, state,
                operatingDays, openingHour, closingHour, noShowSplitRule, latitude, longitude,
                ownerFullName, ownerCpf, ownerBirthDate, ownerAddress, ownerSpecialties,
                ownerPersonalEmail, ownerInitialPassword, ownerPixKeyType, ownerPixKey,
                employees, services, null, null);
    }
}

