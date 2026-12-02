package com.glow.api.service;

import com.glow.api.config.AsaasProperties;
import com.glow.api.domain.exception.BusinessValidationException;
import com.glow.api.dto.financial.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.client.RestClient;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;

class FinancialLedgerServiceTest {

    private FinancialLedgerService financialLedgerService;

    @BeforeEach
    void setUp() {
        AsaasProperties props = new AsaasProperties(
                "https://sandbox.asaas.com/api/v3",
                "test-api-key",
                "test-token",
                new BigDecimal("1.99"),
                new BigDecimal("2.00")
        );
        RestClient restClient = RestClient.builder()
                .baseUrl(props.baseUrl())
                .build();
        AsaasIntegrationService asaasIntegrationService = new AsaasIntegrationService(restClient, props);
        financialLedgerService = new FinancialLedgerService(asaasIntegrationService);
    }

    @Test
    void testDepositEscrowAndNormalCompletion() {
        String estId = "est_studio_noir";
        String cpf = "12345678901";

        financialLedgerService.recordBookingDepositEscrow(estId, cpf, 10000L, new BigDecimal("40.0"));

        CounterSettlementRequest req = new CounterSettlementRequest(
                "bk-test-01",
                estId,
                cpf,
                10000L,
                2000L,
                0L,
                0L,
                new BigDecimal("40.0"),
                CounterSettlementMethod.SALON_PIX,
                false,
                "PROPORTIONAL_COMMISSION"
        );

        CounterSettlementResponse resp = financialLedgerService.settleCounterAndComplete(req);
        assertNotNull(resp);
        assertEquals(10000L, resp.totalGrossCents());
        assertEquals(9601L, resp.serviceNetAfterFeesCents());
        assertEquals(3840L, resp.employeeCommissionCents());
        assertEquals(0L, resp.cashDeductionCents());
    }

    @Test
    void testCashToEmployeeDeductionFromAvailableBalance() {
        String estId = "est_studio_noir";
        String cpf = "12345678901";

        long initialBalance = financialLedgerService.getEmployeeDashboardSummary(estId, cpf).availableBalanceCents();

        CounterSettlementRequest req = new CounterSettlementRequest(
                "bk-test-cash-01",
                estId,
                cpf,
                10000L,
                2000L,
                0L,
                0L,
                new BigDecimal("40.0"),
                CounterSettlementMethod.CASH_TO_EMPLOYEE,
                false,
                "PROPORTIONAL_COMMISSION"
        );

        CounterSettlementResponse resp = financialLedgerService.settleCounterAndComplete(req);
        assertEquals(3840L, resp.employeeCommissionCents());
        assertEquals(4160L, resp.cashDeductionCents());
        assertEquals(initialBalance - 4160L, resp.newAvailableBalanceCents());
    }

    @Test
    void testNoShowRules() {
        String estId = "est_studio_noir";
        String cpf = "98765432100";

        CounterSettlementRequest reqSalon = new CounterSettlementRequest(
                "bk-noshow-01",
                estId,
                cpf,
                10000L,
                2000L,
                0L,
                0L,
                new BigDecimal("45.0"),
                CounterSettlementMethod.SALON_PIX,
                true,
                "100_SALON"
        );
        CounterSettlementResponse respSalon = financialLedgerService.settleCounterAndComplete(reqSalon);
        assertEquals(0L, respSalon.employeeCommissionCents());

        CounterSettlementRequest reqEmployee = new CounterSettlementRequest(
                "bk-noshow-02",
                estId,
                cpf,
                10000L,
                2000L,
                0L,
                0L,
                new BigDecimal("45.0"),
                CounterSettlementMethod.SALON_PIX,
                true,
                "100_EMPLOYEE"
        );
        CounterSettlementResponse respEmployee = financialLedgerService.settleCounterAndComplete(reqEmployee);
        assertEquals(1601L, respEmployee.employeeCommissionCents());
    }

    @Test
    void testPayoutExecutionAndAdvanceRequestWorkflow() {
        String estId = "est_studio_noir";
        String cpf = "12345678901";

        PayoutRequestDTO req = new PayoutRequestDTO(
                "req-test-01",
                estId,
                cpf,
                "Lucas P.",
                "lucas272006.studionoirbeleza@glow.com",
                cpf,
                5000L,
                "Vale para transporte",
                PayoutRequestStatus.PENDING_OWNER_APPROVAL,
                null,
                null
        );

        PayoutRequestDTO created = financialLedgerService.createPayoutRequest(req);
        assertEquals(PayoutRequestStatus.PENDING_OWNER_APPROVAL, created.status());

        PayoutExecutionResponse approvalResp = financialLedgerService.approvePayoutRequest(created.id());
        assertNotNull(approvalResp);
        assertEquals("DONE", approvalResp.transferStatus());

        financialLedgerService.settleCounterAndComplete(new CounterSettlementRequest(
                "bk-payout-01", estId, cpf, 10000L, 2000L, 0L, 0L, new BigDecimal("40.0"),
                CounterSettlementMethod.SALON_PIX, false, "PROPORTIONAL_COMMISSION"
        ));

        OwnerDashboardSummaryDTO summary = financialLedgerService.getOwnerDashboardSummary(estId);
        assertTrue(summary.grossRevenueCents() > 0);
    }

    @Test
    void testAdvanceExceedingCreditLimitThrowsException() {
        String estId = "est_studio_noir";
        String cpf = "12345678901";

        PayoutRequestDTO excessive = new PayoutRequestDTO(
                "req-excessive",
                estId,
                cpf,
                "Lucas P.",
                "lucas272006.studionoirbeleza@glow.com",
                cpf,
                99999999L,
                "Adiantamento gigante",
                PayoutRequestStatus.PENDING_OWNER_APPROVAL,
                null,
                null
        );

        assertThrows(BusinessValidationException.class, () -> financialLedgerService.createPayoutRequest(excessive));
    }
}
