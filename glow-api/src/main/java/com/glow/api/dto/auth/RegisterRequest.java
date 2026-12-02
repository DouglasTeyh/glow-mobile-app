package com.glow.api.dto.auth;

import jakarta.validation.constraints.NotBlank;

public record RegisterRequest(
        @NotBlank String fullName,
        @NotBlank String email,
        @NotBlank String cpfCnpj,
        String phone,
        @NotBlank String password,
        String role
) {}

