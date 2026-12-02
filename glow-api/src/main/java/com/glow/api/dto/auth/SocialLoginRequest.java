package com.glow.api.dto.auth;

import jakarta.validation.constraints.NotBlank;

public record SocialLoginRequest(
        @NotBlank String provider,
        @NotBlank String email,
        String fullName,
        String providerId
) {}
