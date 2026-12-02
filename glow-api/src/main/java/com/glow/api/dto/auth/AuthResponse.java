package com.glow.api.dto.auth;

public record AuthResponse(
        String userId,
        String fullName,
        String email,
        String cpfCnpj,
        String phone,
        String role,
        String establishmentId,
        String employeeId,
        boolean mustChangePassword,
        String token
) {}

