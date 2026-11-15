package com.glow.api.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record EstablishmentRequest(
        @NotBlank @Size(min = 2, max = 100) String name,
        @NotBlank @Email String email,
        @NotBlank @Size(min = 11, max = 18) String cpfCnpj,
        String phone,
        String mobilePhone,
        @NotBlank String address,
        String addressNumber,
        String complement,
        String province,
        String postalCode,
        String city,
        String state,
        Double latitude,
        Double longitude,
        String category,
        String feePayerMode,
        String existingWalletId
) {
    public EstablishmentRequest {
        if (addressNumber == null || addressNumber.isBlank()) addressNumber = "S/N";
        if (province == null || province.isBlank()) province = "Centro";
        if (postalCode == null || postalCode.isBlank()) postalCode = "55540000";
        if (city == null || city.isBlank()) city = "Palmares";
        if (state == null || state.isBlank()) state = "PE";
        if (latitude == null) latitude = -8.6833;
        if (longitude == null) longitude = -35.5922;
        if (category == null || category.isBlank()) category = "Cabelo & Estética";
        if (feePayerMode == null || feePayerMode.isBlank()) feePayerMode = "ABSORBED_BY_SALON";
    }
}

