package com.glow.api.service;

import com.glow.api.domain.exception.BusinessValidationException;
import com.glow.api.dto.auth.AuthResponse;
import com.glow.api.dto.auth.ChangePasswordRequest;
import com.glow.api.dto.auth.LoginRequest;
import com.glow.api.dto.auth.RegisterRequest;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.File;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.*;

class AuthServiceTest {

    private AuthService authService;

    @BeforeEach
    void setUp(@TempDir Path tempDir) {
        File tempFile = tempDir.resolve("test_db.json").toFile();
        DataPersistenceService persistenceService = new DataPersistenceService(tempFile);
        authService = new AuthService(persistenceService);
    }

    @Test
    void testRegisterCustomerAndLoginSuccess() {
        RegisterRequest req = new RegisterRequest(
                "Carlos Silva",
                "carlos.silva@teste.com",
                "12345678909",
                "81988887777",
                "Senha@123",
                "CUSTOMER"
        );

        AuthResponse registered = authService.register(req);
        assertNotNull(registered);
        assertEquals("Carlos Silva", registered.fullName());
        assertEquals("CUSTOMER", registered.role());
        assertFalse(registered.mustChangePassword());

        LoginRequest loginReq = new LoginRequest("carlos.silva@teste.com", "Senha@123");
        AuthResponse logged = authService.login(loginReq);
        assertEquals(registered.userId(), logged.userId());
        assertEquals("CUSTOMER", logged.role());
    }

    @Test
    void testSuperAdminLogin() {
        LoginRequest adminLogin = new LoginRequest("admin@glow.com", "admin123");
        AuthResponse admin = authService.login(adminLogin);
        assertNotNull(admin);
        assertEquals("SUPER_ADMIN", admin.role());
        assertEquals("admin@glow.com", admin.email());
        assertFalse(admin.mustChangePassword());
    }

    @Test
    void testDuplicateEmailThrowsException() {
        RegisterRequest req1 = new RegisterRequest(
                "User Um",
                "duplicado@teste.com",
                "11111111111",
                "81999991111",
                "Senha@123",
                "CUSTOMER"
        );
        authService.register(req1);

        RegisterRequest req2 = new RegisterRequest(
                "User Dois",
                "duplicado@teste.com",
                "22222222222",
                "81999992222",
                "Senha@123",
                "CUSTOMER"
        );
        assertThrows(BusinessValidationException.class, () -> authService.register(req2));
    }

    @Test
    void testChangePasswordWorkflow() {
        RegisterRequest reg = new RegisterRequest(
                "Maria Troca",
                "maria.troca@teste.com",
                "33333333333",
                "81999993333",
                "SenhaAntiga@1",
                "CUSTOMER"
        );
        authService.register(reg);

        authService.changePassword(new ChangePasswordRequest("maria.troca@teste.com", "SenhaAntiga@1", "NovaSenha@99"));

        LoginRequest failOld = new LoginRequest("maria.troca@teste.com", "SenhaAntiga@1");
        assertThrows(BusinessValidationException.class, () -> authService.login(failOld));

        LoginRequest okNew = new LoginRequest("maria.troca@teste.com", "NovaSenha@99");
        AuthResponse logged = authService.login(okNew);
        assertNotNull(logged);
    }
}
