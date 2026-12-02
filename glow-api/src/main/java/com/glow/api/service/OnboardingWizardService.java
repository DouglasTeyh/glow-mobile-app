package com.glow.api.service;

import com.glow.api.dto.EstablishmentRequest;
import com.glow.api.dto.financial.PayoutCycle;
import com.glow.api.dto.onboarding.EmployeeOnboardingDTO;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardRequest;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class OnboardingWizardService {

    private final CorporateIdentityService corporateIdentityService;
    private final AsaasIntegrationService asaasIntegrationService;
    private final DataPersistenceService persistenceService;
    private final FinancialLedgerService financialLedgerService;

    private final Map<String, EstablishmentOnboardingWizardResponse> store = new ConcurrentHashMap<>();
    private final Set<String> registeredCorporateEmails = Collections.synchronizedSet(new HashSet<>());

    @Autowired
    public OnboardingWizardService(
            CorporateIdentityService corporateIdentityService,
            AsaasIntegrationService asaasIntegrationService,
            DataPersistenceService persistenceService,
            FinancialLedgerService financialLedgerService
    ) {
        this.corporateIdentityService = corporateIdentityService;
        this.asaasIntegrationService = asaasIntegrationService;
        this.persistenceService = persistenceService;
        this.financialLedgerService = financialLedgerService;

        if (persistenceService != null) {
            for (EstablishmentOnboardingWizardResponse est : persistenceService.getAllEstablishments()) {
                store.put(est.establishmentId(), est);
                if (est.ownerCorporateEmail() != null) {
                    registeredCorporateEmails.add(est.ownerCorporateEmail());
                }
                if (est.employees() != null) {
                    for (EmployeeOnboardingDTO emp : est.employees()) {
                        if (emp.corporateEmail() != null) {
                            registeredCorporateEmails.add(emp.corporateEmail());
                        }
                    }
                }
            }
        }
    }

    public OnboardingWizardService(
            CorporateIdentityService corporateIdentityService,
            AsaasIntegrationService asaasIntegrationService
    ) {
        this(corporateIdentityService, asaasIntegrationService, null, null);
    }

    public EstablishmentOnboardingWizardResponse register(EstablishmentOnboardingWizardRequest req) {
        String estId = "est_" + UUID.nameUUIDFromBytes((req.establishmentName() + req.cpfCnpj()).getBytes()).toString().substring(0, 12);

        String ownerEmail = corporateIdentityService.generateCorporateEmail(
                req.ownerFullName(),
                req.ownerBirthDate(),
                req.establishmentName(),
                registeredCorporateEmails
        );
        registeredCorporateEmails.add(ownerEmail);

        List<EmployeeOnboardingDTO> enrichedEmployees = new ArrayList<>();
        if (req.employees() != null) {
            for (EmployeeOnboardingDTO emp : req.employees()) {
                String empEmail = corporateIdentityService.generateCorporateEmail(
                        emp.fullName(),
                        emp.birthDate(),
                        req.establishmentName(),
                        registeredCorporateEmails
                );
                registeredCorporateEmails.add(empEmail);
                enrichedEmployees.add(emp.withCorporateCredentials(empEmail, true));

                if (persistenceService != null) {
                    DataPersistenceService.UserRecord empUser = new DataPersistenceService.UserRecord(
                            "usr_" + UUID.randomUUID().toString().substring(0, 8),
                            emp.fullName(),
                            empEmail,
                            emp.cpf(),
                            "",
                            emp.initialPassword() != null && !emp.initialPassword().isBlank() ? emp.initialPassword() : "Glow@123",
                            "EMPLOYEE",
                            estId,
                            emp.cpf(),
                            true,
                            "tok_" + UUID.randomUUID().toString().replace("-", "")
                    );
                    persistenceService.saveUser(empUser);
                }

                if (financialLedgerService != null) {
                    PayoutCycle cycle = PayoutCycle.SEMANAL;
                    if (emp.payoutCycle() != null) {
                        try {
                            cycle = PayoutCycle.valueOf(emp.payoutCycle().toUpperCase());
                        } catch (Exception ignored) {}
                    }
                    financialLedgerService.registerEmployee(
                            estId,
                            emp.cpf(),
                            emp.fullName(),
                            empEmail,
                            emp.pixKey() != null ? emp.pixKey() : emp.cpf(),
                            emp.commissionPercentage(),
                            cycle
                    );
                }
            }
        }

        if (persistenceService != null) {
            DataPersistenceService.UserRecord ownerUser = new DataPersistenceService.UserRecord(
                    "usr_" + UUID.randomUUID().toString().substring(0, 8),
                    req.ownerFullName(),
                    ownerEmail,
                    req.ownerCpf(),
                    "",
                    req.ownerInitialPassword() != null && !req.ownerInitialPassword().isBlank() ? req.ownerInitialPassword() : "Glow@123",
                    "ESTABLISHMENT_OWNER",
                    estId,
                    null,
                    true,
                    "tok_" + UUID.randomUUID().toString().replace("-", "")
            );
            persistenceService.saveUser(ownerUser);
        }

        String addressSummary = req.street() + ", " + req.number()
                + (req.complement() != null && !req.complement().isBlank() ? " (" + req.complement() + ")" : "")
                + " - " + req.neighborhood() + ", " + req.city() + "/" + req.state() + " - CEP: " + req.cep();

        EstablishmentOnboardingWizardResponse response = new EstablishmentOnboardingWizardResponse(
                estId,
                req.establishmentName(),
                "AWAITING_ADMIN_APPROVAL",
                req.ownerFullName(),
                req.ownerCpf(),
                req.ownerPersonalEmail(),
                ownerEmail,
                req.ownerInitialPassword() != null && !req.ownerInitialPassword().isBlank() ? req.ownerInitialPassword() : "Glow@123",
                true,
                req.ownerPixKeyType() != null ? req.ownerPixKeyType() : "CPF",
                req.ownerPixKey() != null ? req.ownerPixKey() : req.ownerCpf(),
                "",
                enrichedEmployees,
                req.services() != null ? req.services() : List.of(),
                addressSummary,
                req.latitude(),
                req.longitude(),
                req.city(),
                req.state(),
                req.noShowSplitRule(),
                Instant.now().toString(),
                req.logoBase64(),
                req.bannerBase64()
        );

        store.put(estId, response);
        if (persistenceService != null) {
            persistenceService.saveEstablishment(response);
        }
        return response;
    }

    public List<EstablishmentOnboardingWizardResponse> getPendingEstablishments() {
        return store.values().stream()
                .filter(e -> "AWAITING_ADMIN_APPROVAL".equalsIgnoreCase(e.status()))
                .toList();
    }

    public List<EstablishmentOnboardingWizardResponse> getActiveEstablishments() {
        return store.values().stream()
                .filter(e -> "APPROVED_ACTIVE".equalsIgnoreCase(e.status()))
                .toList();
    }

    public EstablishmentOnboardingWizardResponse getEstablishment(String id) {
        return store.get(id);
    }

    public EstablishmentOnboardingWizardResponse approveEstablishment(String id) {
        EstablishmentOnboardingWizardResponse existing = store.get(id);
        if (existing == null) {
            throw new IllegalArgumentException("Establishment not found: " + id);
        }

        EstablishmentRequest asaasReq = new EstablishmentRequest(
                existing.establishmentName(),
                existing.ownerPersonalEmail(),
                existing.ownerCpf(),
                "",
                "",
                existing.addressSummary(),
                "100",
                "",
                "Centro",
                "55540000",
                existing.city(),
                existing.state(),
                existing.latitude(),
                existing.longitude(),
                "Cabelo",
                "ABSORBED_BY_SALON",
                ""
        );

        Map<String, Object> asaasSubaccount = asaasIntegrationService.createSubaccount(asaasReq);
        String walletId = asaasSubaccount.getOrDefault("walletId", "wal_" + UUID.randomUUID()).toString();

        EstablishmentOnboardingWizardResponse approved = new EstablishmentOnboardingWizardResponse(
                existing.establishmentId(),
                existing.establishmentName(),
                "APPROVED_ACTIVE",
                existing.ownerFullName(),
                existing.ownerCpf(),
                existing.ownerPersonalEmail(),
                existing.ownerCorporateEmail(),
                existing.ownerInitialPassword(),
                existing.ownerMustChangePassword(),
                existing.ownerPixKeyType(),
                existing.ownerPixKey(),
                walletId,
                existing.employees(),
                existing.services(),
                existing.addressSummary(),
                existing.latitude(),
                existing.longitude(),
                existing.city(),
                existing.state(),
                existing.noShowSplitRule(),
                existing.createdAt(),
                existing.logoBase64(),
                existing.bannerBase64()
        );

        store.put(id, approved);
        if (persistenceService != null) {
            persistenceService.saveEstablishment(approved);
        }
        return approved;
    }

    public EstablishmentOnboardingWizardResponse rejectEstablishment(String id, String reason) {
        EstablishmentOnboardingWizardResponse existing = store.get(id);
        if (existing == null) {
            throw new IllegalArgumentException("Establishment not found: " + id);
        }

        EstablishmentOnboardingWizardResponse rejected = new EstablishmentOnboardingWizardResponse(
                existing.establishmentId(),
                existing.establishmentName(),
                "REJECTED",
                existing.ownerFullName(),
                existing.ownerCpf(),
                existing.ownerPersonalEmail(),
                existing.ownerCorporateEmail(),
                existing.ownerInitialPassword(),
                existing.ownerMustChangePassword(),
                existing.ownerPixKeyType(),
                existing.ownerPixKey(),
                existing.asaasWalletId(),
                existing.employees(),
                existing.services(),
                existing.addressSummary(),
                existing.latitude(),
                existing.longitude(),
                existing.city(),
                existing.state(),
                existing.noShowSplitRule(),
                existing.createdAt(),
                existing.logoBase64(),
                existing.bannerBase64()
        );

        store.put(id, rejected);
        if (persistenceService != null) {
            persistenceService.saveEstablishment(rejected);
        }
        return rejected;
    }
}
