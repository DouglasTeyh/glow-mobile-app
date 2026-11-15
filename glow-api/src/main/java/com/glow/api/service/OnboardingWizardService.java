package com.glow.api.service;

import com.glow.api.dto.EstablishmentRequest;
import com.glow.api.dto.onboarding.EmployeeOnboardingDTO;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardRequest;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardResponse;
import com.glow.api.dto.onboarding.ServiceOnboardingDTO;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class OnboardingWizardService {

    private final CorporateIdentityService corporateIdentityService;
    private final AsaasIntegrationService asaasIntegrationService;

    private final Map<String, EstablishmentOnboardingWizardResponse> store = new ConcurrentHashMap<>();
    private final Set<String> registeredCorporateEmails = Collections.synchronizedSet(new HashSet<>());

    public OnboardingWizardService(CorporateIdentityService corporateIdentityService, AsaasIntegrationService asaasIntegrationService) {
        this.corporateIdentityService = corporateIdentityService;
        this.asaasIntegrationService = asaasIntegrationService;
        seedDefaultActiveEstablishments();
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
            }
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
                Instant.now().toString()
        );

        store.put(estId, response);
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
                existing.createdAt()
        );

        store.put(id, approved);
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
                existing.createdAt()
        );

        store.put(id, rejected);
        return rejected;
    }

    private void seedDefaultActiveEstablishments() {
        String ownerEmail = corporateIdentityService.generateCorporateEmail(
                "Helena Valença",
                "15/08/1990",
                "Studio Noir Beleza",
                registeredCorporateEmails
        );
        registeredCorporateEmails.add(ownerEmail);

        String empEmail1 = corporateIdentityService.generateCorporateEmail(
                "Carla M.",
                "12/03/1996",
                "Studio Noir Beleza",
                registeredCorporateEmails
        );
        registeredCorporateEmails.add(empEmail1);

        String empEmail2 = corporateIdentityService.generateCorporateEmail(
                "Lucas P.",
                "27/04/2006",
                "Studio Noir Beleza",
                registeredCorporateEmails
        );
        registeredCorporateEmails.add(empEmail2);

        List<EmployeeOnboardingDTO> employees = List.of(
                new EmployeeOnboardingDTO(
                        "Carla M.",
                        "11122233344",
                        "12/03/1996",
                        "Rua das Flores, 40",
                        List.of("Corte", "Escova"),
                        "CPF",
                        "11122233344",
                        "carla@gmail.com",
                        "Carla@123",
                        new BigDecimal("50.00"),
                        "WEEKLY",
                        List.of("SEG", "TER", "QUA", "QUI", "SEX", "SAB"),
                        "09:00",
                        "12:00-13:00",
                        "18:00",
                        empEmail1,
                        false
                ),
                new EmployeeOnboardingDTO(
                        "Lucas P.",
                        "55566677788",
                        "27/04/2006",
                        "Av. Central, 120",
                        List.of("Barba", "Coloração"),
                        "PIX_KEY",
                        "lucas.pix@banco.com",
                        "lucas@gmail.com",
                        "Lucas@123",
                        new BigDecimal("50.00"),
                        "WEEKLY",
                        List.of("SEG", "TER", "QUA", "QUI", "SEX", "SAB"),
                        "10:00",
                        "13:00-14:00",
                        "19:00",
                        empEmail2,
                        false
                )
        );

        List<ServiceOnboardingDTO> services = List.of(
                new ServiceOnboardingDTO(
                        "Corte Feminino + Escova Modeladora",
                        "Lavagem especial com corte visagista e escova",
                        45,
                        5,
                        new BigDecimal("10.00"),
                        new BigDecimal("75.00"),
                        List.of("11122233344")
                ),
                new ServiceOnboardingDTO(
                        "Corte Degradê / Fade",
                        "Corte degradê navalhado com acabamento de precisão",
                        35,
                        5,
                        new BigDecimal("5.00"),
                        new BigDecimal("40.00"),
                        List.of("55566677788")
                )
        );

        EstablishmentOnboardingWizardResponse noir = new EstablishmentOnboardingWizardResponse(
                "est_studio_noir",
                "Studio Noir Beleza & Estética",
                "APPROVED_ACTIVE",
                "Helena Valença",
                "05689123400",
                "helena@studionoir.com",
                ownerEmail,
                "Helena@123",
                false,
                "CPF",
                "05689123400",
                "wal_studio_noir_001",
                employees,
                services,
                "Rua da Aurora, 140 - Centro, Palmares/PE - CEP: 55540000",
                -8.6833,
                -35.5922,
                "Palmares",
                "PE",
                "100_SALON",
                Instant.now().toString()
        );

        store.put("est_studio_noir", noir);
    }
}

