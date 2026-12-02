package com.glow.api.dto.auth;

public record ChangePasswordResponse(
        boolean success,
        String message,
        boolean mustChangePassword
) {}

