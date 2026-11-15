package com.glow.api.service;

import com.glow.api.config.AsaasProperties;
import com.glow.api.domain.enums.BookingPaymentScope;
import com.glow.api.domain.enums.FeePayerMode;
import com.glow.api.domain.enums.PaymentMethod;
import com.glow.api.dto.CheckoutRequest;
import com.glow.api.dto.CheckoutResponse;
import com.glow.api.dto.EstablishmentRequest;
import com.glow.api.dto.PricingBreakdownResponse;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.client.RestClient;

import java.math.BigDecimal;
import java.util.Map;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;

public class AsaasIntegrationServiceTest {

    private AsaasIntegrationService asaasService;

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
        asaasService = new AsaasIntegrationService(restClient, props);
    }

    @Test
    void testIsEligibleForSplitRejectsInvalidWalletIds() {
        assertFalse(asaasService.isEligibleForSplit(null));
        assertFalse(asaasService.isEligibleForSplit(""));
        assertFalse(asaasService.isEligibleForSplit("wal_studio_noir_001"));
        assertFalse(asaasService.isEligibleForSplit("mock_wallet_999"));
        assertFalse(asaasService.isEligibleForSplit("short-id"));
        assertFalse(asaasService.isEligibleForSplit("invalid-uuid-string-that-is-36-chars-long!"));
    }

    @Test
    void testIsEligibleForSplitAcceptsValidUuid() {
        String validUuid = UUID.randomUUID().toString();
        assertEquals(36, validUuid.length());
        assertTrue(asaasService.isEligibleForSplit(validUuid));
    }

    @Test
    void testCreateSubaccountExistingWalletBypassesApi() {
        EstablishmentRequest req = new EstablishmentRequest(
                "Studio Noir",
                "contato@noir.com",
                "05689123400",
                "81999998888",
                "81999998888",
                "Rua Nova",
                "10",
                "",
                "Centro",
                "55540000",
                "Palmares",
                "PE",
                -8.68,
                -35.59,
                "Cabelo",
                "ABSORBED_BY_SALON",
                "existing-wallet-uuid-12345"
        );

        Map<String, Object> res = asaasService.createSubaccount(req);
        assertNotNull(res);
        assertEquals("existing-wallet-uuid-12345", res.get("walletId"));
        assertEquals("Studio Noir", res.get("name"));
    }

    @Test
    void testProcessPaymentGeneratesFallbackWhenOffline() {
        CheckoutRequest req = new CheckoutRequest(
                "bk-offline-01",
                "est-01",
                "wal_studio_noir_001",
                "Studio Noir",
                "Douglas Tranquilino",
                "douglas@glow.app",
                "05689123400",
                "81999998888",
                new BigDecimal("75.00"),
                BookingPaymentScope.DEPOSIT_20_PERCENT,
                PaymentMethod.PIX,
                1,
                FeePayerMode.ABSORBED_BY_SALON,
                null,
                null
        );

        PricingBreakdownResponse pricing = new PricingBreakdownResponse(
                new BigDecimal("75.00"),
                new BigDecimal("15.00"),
                new BigDecimal("60.00"),
                new BigDecimal("0.00"),
                new BigDecimal("15.00"),
                new BigDecimal("1.99"),
                new BigDecimal("2.00"),
                new BigDecimal("11.01"),
                PaymentMethod.PIX,
                BookingPaymentScope.DEPOSIT_20_PERCENT,
                FeePayerMode.ABSORBED_BY_SALON,
                1
        );

        CheckoutResponse res = asaasService.createPaymentWithSplit(req, pricing);
        assertNotNull(res);
        assertEquals("bk-offline-01", res.bookingId());
        assertTrue(res.paymentId().startsWith("pay_"));
        assertNotNull(res.pix());
        assertFalse(res.pix().payload().isBlank());
        assertTrue(res.pix().payload().startsWith("000201"));
    }
}
