package com.glow.api.service;

import com.glow.api.config.AsaasProperties;
import com.glow.api.dto.onboarding.EmployeeOnboardingDTO;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardRequest;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardResponse;
import com.glow.api.dto.onboarding.ServiceOnboardingDTO;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.client.RestClient;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

public class OnboardingWizardServiceTest {

    private OnboardingWizardService service;

    @BeforeEach
    void setUp() {
        AsaasProperties props = new AsaasProperties(
                "https://sandbox.asaas.com/api/v3",
                "test-api-key",
                "test-token",
                new BigDecimal("1.99"),
                new BigDecimal("2.00")
        );
        RestClient restClient = RestClient.builder().baseUrl(props.baseUrl()).build();
        AsaasIntegrationService asaasService = new AsaasIntegrationService(restClient, props);
        CorporateIdentityService identityService = new CorporateIdentityService();
        service = new OnboardingWizardService(identityService, asaasService);
    }

    @Test
    void testWizardRegistrationGeneratesCorporateCredentialsAndAwaitingApproval() {
        EmployeeOnboardingDTO emp = new EmployeeOnboardingDTO(
                "Lucas Pereira",
                "05689123400",
                "27/04/2006",
                "Rua Nova, 50",
                List.of("Corte", "Barba"),
                "CPF",
                "05689123400",
                "lucas@gmail.com",
                "Lucas@123",
                new BigDecimal("50.00"),
                "WEEKLY",
                List.of("SEG", "TER"),
                "09:00",
                "12:00-13:00",
                "18:00",
                null,
                true
        );

        ServiceOnboardingDTO srv = new ServiceOnboardingDTO(
                "Corte Masculino",
                "Corte com acabamento navalhado",
                30,
                5,
                new BigDecimal("5.00"),
                new BigDecimal("50.00"),
                List.of("05689123400")
        );

        EstablishmentOnboardingWizardRequest req = new EstablishmentOnboardingWizardRequest(
                "Studio Belle Estética",
                "05689123400",
                List.of("Cabelo", "Barba"),
                "Rua da Aurora",
                "140",
                "Sala 1",
                "Centro",
                "Palmares",
                "55540000",
                "PE",
                List.of("SEG", "TER", "QUA", "QUI", "SEX", "SAB"),
                "09:00",
                "19:00",
                "100_SALON",
                -8.6833,
                -35.5922,
                "Mariana Souza",
                "05689123400",
                "15/08/1990",
                "Rua da Aurora, 140",
                List.of("Gestão", "Corte"),
                "mariana@gmail.com",
                "Mariana@123",
                "CPF",
                "05689123400",
                List.of(emp),
                List.of(srv)
        );

        EstablishmentOnboardingWizardResponse res = service.register(req);
        assertNotNull(res);
        assertEquals("AWAITING_ADMIN_APPROVAL", res.status());
        assertEquals("mariana151990.studiobelleestetica@glow.com", res.ownerCorporateEmail());
        assertTrue(res.ownerMustChangePassword());

        assertEquals(1, res.employees().size());
        EmployeeOnboardingDTO createdEmp = res.employees().get(0);
        assertEquals("lucas272006.studiobelleestetica@glow.com", createdEmp.corporateEmail());
        assertTrue(createdEmp.mustChangePassword());

        List<EstablishmentOnboardingWizardResponse> pending = service.getPendingEstablishments();
        assertTrue(pending.stream().anyMatch(e -> e.establishmentId().equals(res.establishmentId())));
    }

    @Test
    void testSuperAdminApprovalFlowActivatesSubaccount() {
        EstablishmentOnboardingWizardRequest req = new EstablishmentOnboardingWizardRequest(
                "Barbearia Imperial",
                "11222333000199",
                List.of("Barba"),
                "Av. Brasil",
                "200",
                "",
                "Centro",
                "Recife",
                "50000000",
                "PE",
                List.of("SEG", "TER"),
                "09:00",
                "18:00",
                "PROPORTIONAL_COMMISSION",
                -8.05,
                -34.9,
                "Pedro Imperial",
                "11122233344",
                "10/10/1985",
                "Av. Brasil, 200",
                List.of("Barbearia"),
                "pedro@gmail.com",
                "Pedro@123",
                "CNPJ",
                "11222333000199",
                List.of(),
                List.of()
        );

        EstablishmentOnboardingWizardResponse registered = service.register(req);
        assertEquals("AWAITING_ADMIN_APPROVAL", registered.status());

        EstablishmentOnboardingWizardResponse approved = service.approveEstablishment(registered.establishmentId());
        assertEquals("APPROVED_ACTIVE", approved.status());
        assertNotNull(approved.asaasWalletId());
        assertFalse(approved.asaasWalletId().isBlank());

        List<EstablishmentOnboardingWizardResponse> active = service.getActiveEstablishments();
        assertTrue(active.stream().anyMatch(e -> e.establishmentId().equals(registered.establishmentId())));
    }

    @Test
    void testSuperAdminRejectionFlow() {
        EstablishmentOnboardingWizardRequest req = new EstablishmentOnboardingWizardRequest(
                "Salão Teste Rejeição",
                "99988877766",
                List.of("Unhas"),
                "Rua X",
                "1",
                "",
                "Bairro",
                "Palmares",
                "55540000",
                "PE",
                List.of("SEG"),
                "09:00",
                "18:00",
                "100_EMPLOYEE",
                -8.68,
                -35.59,
                "Nome Teste",
                "99988877766",
                "01/01/1990",
                "Rua X, 1",
                List.of("Unhas"),
                "teste@gmail.com",
                "Senha@123",
                "CPF",
                "99988877766",
                List.of(),
                List.of()
        );

        EstablishmentOnboardingWizardResponse registered = service.register(req);
        EstablishmentOnboardingWizardResponse rejected = service.rejectEstablishment(registered.establishmentId(), "Incompleto");
        assertEquals("REJECTED", rejected.status());
    }
}
