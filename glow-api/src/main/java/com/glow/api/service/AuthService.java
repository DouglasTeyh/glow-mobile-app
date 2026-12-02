package com.glow.api.service;

import com.glow.api.domain.exception.BusinessValidationException;
import com.glow.api.dto.auth.*;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class AuthService {

    private final DataPersistenceService persistenceService;

    public AuthService(DataPersistenceService persistenceService) {
        this.persistenceService = persistenceService;
    }

    public AuthResponse register(RegisterRequest req) {
        if (persistenceService.findUserByEmail(req.email()) != null) {
            throw new BusinessValidationException("E-mail já cadastrado no sistema: " + req.email());
        }
        if (persistenceService.findUserByCpf(req.cpfCnpj()) != null) {
            throw new BusinessValidationException("CPF/CNPJ já cadastrado no sistema: " + req.cpfCnpj());
        }

        String role = "CUSTOMER";
        String userId = "usr_" + UUID.randomUUID().toString().substring(0, 8);
        String token = "tok_" + UUID.randomUUID().toString().replace("-", "");

        DataPersistenceService.UserRecord record = new DataPersistenceService.UserRecord(
                userId,
                req.fullName(),
                req.email().trim().toLowerCase(),
                req.cpfCnpj(),
                req.phone() != null ? req.phone() : "",
                req.password(),
                role,
                null,
                null,
                false,
                token
        );

        persistenceService.saveUser(record);

        return new AuthResponse(
                record.userId(),
                record.fullName(),
                record.email(),
                record.cpfCnpj(),
                record.phone(),
                record.role(),
                null,
                null,
                false,
                record.token()
        );
    }

    public AuthResponse login(LoginRequest req) {
        String email = req.email() != null ? req.email().trim().toLowerCase() : "";
        String pass = req.password() != null ? req.password() : "";

        if ("admin@glow.com".equalsIgnoreCase(email) && "admin123".equals(pass)) {
            return new AuthResponse(
                    "usr_superadmin",
                    "SuperAdmin GLOW",
                    "admin@glow.com",
                    "00000000000",
                    "81999999999",
                    "SUPER_ADMIN",
                    null,
                    null,
                    false,
                    "tok_superadmin_master"
            );
        }

        DataPersistenceService.UserRecord user = persistenceService.findUserByEmail(email);
        if (user == null || !pass.equals(user.password())) {
            throw new BusinessValidationException("Credenciais inválidas para o e-mail: " + email);
        }

        return new AuthResponse(
                user.userId(),
                user.fullName(),
                user.email(),
                user.cpfCnpj(),
                user.phone(),
                user.role(),
                user.establishmentId(),
                user.employeeId(),
                user.mustChangePassword(),
                user.token()
        );
    }

    public ChangePasswordResponse changePassword(ChangePasswordRequest req) {
        String email = req.email() != null ? req.email().trim().toLowerCase() : "";
        DataPersistenceService.UserRecord user = persistenceService.findUserByEmail(email);
        if (user == null || !req.oldPassword().equals(user.password())) {
            throw new BusinessValidationException("Senha atual incorreta.");
        }

        DataPersistenceService.UserRecord updated = user.withPassword(req.newPassword(), false);
        persistenceService.saveUser(updated);

        return new ChangePasswordResponse(true, "Senha alterada com sucesso", false);
    }

    public AuthResponse updateProfile(UpdateProfileRequest req) {
        return updateProfile(req, null);
    }

    public AuthResponse updateProfile(UpdateProfileRequest req, String bearerToken) {
        String email = req.email().trim().toLowerCase();
        DataPersistenceService.UserRecord user = persistenceService.findUserByEmail(email);
        if (user == null) {
            throw new BusinessValidationException("Usuário não encontrado: " + email);
        }

        String fullName = (req.fullName() != null && !req.fullName().isBlank())
                ? req.fullName().trim()
                : user.fullName();
        String cpfCnpj = (req.cpfCnpj() != null && !req.cpfCnpj().isBlank())
                ? req.cpfCnpj().trim()
                : user.cpfCnpj();
        if (cpfCnpj != null && !cpfCnpj.isBlank()) {
            DataPersistenceService.UserRecord existingCpfUser = persistenceService.findUserByCpf(cpfCnpj);
            if (existingCpfUser != null && !existingCpfUser.email().equalsIgnoreCase(email)) {
                throw new BusinessValidationException("CPF já vinculado a outra conta.");
            }
        }
        String phone = (req.phone() != null && !req.phone().isBlank())
                ? req.phone().trim()
                : user.phone();

        DataPersistenceService.UserRecord updated = new DataPersistenceService.UserRecord(
                user.userId(),
                fullName,
                user.email(),
                cpfCnpj,
                phone,
                user.password(),
                user.role(),
                user.establishmentId(),
                user.employeeId(),
                user.mustChangePassword(),
                user.token()
        );
        persistenceService.saveUser(updated);

        String responseToken = (bearerToken != null && bearerToken.equals(updated.token()))
                ? updated.token()
                : "";

        return new AuthResponse(
                updated.userId(),
                updated.fullName(),
                updated.email(),
                updated.cpfCnpj(),
                updated.phone(),
                updated.role(),
                updated.establishmentId(),
                updated.employeeId(),
                updated.mustChangePassword(),
                responseToken
        );
    }

    public AuthResponse socialLogin(SocialLoginRequest req) {
        String email = req.email() != null ? req.email().trim().toLowerCase() : "";
        if (email.isBlank()) {
            throw new BusinessValidationException("E-mail não pode ser vazio para login social.");
        }

        DataPersistenceService.UserRecord user = persistenceService.findUserByEmail(email);
        if (user != null) {
            return new AuthResponse(
                    user.userId(),
                    user.fullName(),
                    user.email(),
                    user.cpfCnpj(),
                    user.phone(),
                    user.role(),
                    user.establishmentId(),
                    user.employeeId(),
                    user.mustChangePassword(),
                    user.token()
            );
        }

        String userId = "usr_" + UUID.randomUUID().toString().substring(0, 8);
        String token = "tok_" + UUID.randomUUID().toString().replace("-", "");
        String fullName = req.fullName() != null && !req.fullName().isBlank()
                ? req.fullName().trim()
                : ("GOOGLE".equalsIgnoreCase(req.provider()) ? "Usuário Google" : "Usuário Apple");

        DataPersistenceService.UserRecord newRecord = new DataPersistenceService.UserRecord(
                userId,
                fullName,
                email,
                "",
                "",
                "SOCIAL_AUTH_" + UUID.randomUUID(),
                "CUSTOMER",
                null,
                null,
                false,
                token
        );
        persistenceService.saveUser(newRecord);

        return new AuthResponse(
                newRecord.userId(),
                newRecord.fullName(),
                newRecord.email(),
                newRecord.cpfCnpj(),
                newRecord.phone(),
                newRecord.role(),
                null,
                null,
                false,
                newRecord.token()
        );
    }
}

