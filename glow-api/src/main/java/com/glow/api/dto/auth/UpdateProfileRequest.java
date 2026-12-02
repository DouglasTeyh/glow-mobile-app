package com.glow.api.dto.auth;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public record UpdateProfileRequest(
        @NotBlank @Email String email,
        String fullName,
        String cpfCnpj,
        String phone
) {}
