package com.glow.api.service;

import com.glow.api.config.AsaasProperties;
import com.glow.api.domain.enums.BookingPaymentScope;
import com.glow.api.domain.enums.FeePayerMode;
import com.glow.api.domain.enums.PaymentMethod;
import com.glow.api.domain.exception.BusinessValidationException;
import com.glow.api.dto.PricingBreakdownResponse;
import com.glow.api.dto.PricingQuoteRequest;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;

public class PricingEngineServiceTest {

    private PricingEngineService pricingEngineService;

    @BeforeEach
    void setUp() {
        AsaasProperties props = new AsaasProperties(
                "https://sandbox.asaas.com/api/v3",
                "test-api-key",
                "test-webhook-token",
                new BigDecimal("1.99"),
                new BigDecimal("2.00")
        );
        pricingEngineService = new PricingEngineService(props);
    }

    @Test
    void testAbsorbedBySalonPixDeposit20Percent() {
        PricingQuoteRequest request = new PricingQuoteRequest(
                new BigDecimal("75.00"),
                BookingPaymentScope.DEPOSIT_20_PERCENT,
                PaymentMethod.PIX,
                1,
                FeePayerMode.ABSORBED_BY_SALON
        );

        PricingBreakdownResponse res = pricingEngineService.calculate(request);

        assertEquals(new BigDecimal("75.00"), res.baseServiceAmount());
        assertEquals(new BigDecimal("15.00"), res.targetBaseAmount());
        assertEquals(new BigDecimal("60.00"), res.remainingAtSalonAmount());
        assertEquals(new BigDecimal("15.00"), res.finalChargeAmount());
        assertEquals(new BigDecimal("0.00"), res.customerExtraFee());
        assertEquals(new BigDecimal("1.99"), res.asaasEstimatedFee());
        assertEquals(new BigDecimal("2.00"), res.glowNetProfit());
        assertEquals(new BigDecimal("11.01"), res.salonNetPayout());
    }

    @Test
    void testAbsorbedBySalonPixFull100Percent() {
        PricingQuoteRequest request = new PricingQuoteRequest(
                new BigDecimal("75.00"),
                BookingPaymentScope.FULL_100_PERCENT,
                PaymentMethod.PIX,
                1,
                FeePayerMode.ABSORBED_BY_SALON
        );

        PricingBreakdownResponse res = pricingEngineService.calculate(request);

        assertEquals(new BigDecimal("75.00"), res.baseServiceAmount());
        assertEquals(new BigDecimal("75.00"), res.targetBaseAmount());
        assertEquals(new BigDecimal("0.00"), res.remainingAtSalonAmount());
        assertEquals(new BigDecimal("75.00"), res.finalChargeAmount());
        assertEquals(new BigDecimal("0.00"), res.customerExtraFee());
        assertEquals(new BigDecimal("1.99"), res.asaasEstimatedFee());
        assertEquals(new BigDecimal("2.00"), res.glowNetProfit());
        assertEquals(new BigDecimal("71.01"), res.salonNetPayout());
    }

    @Test
    void testAbsorbedBySalonCreditCardSingleInstallment() {
        PricingQuoteRequest request = new PricingQuoteRequest(
                new BigDecimal("100.00"),
                BookingPaymentScope.FULL_100_PERCENT,
                PaymentMethod.CREDIT_CARD,
                1,
                FeePayerMode.ABSORBED_BY_SALON
        );

        PricingBreakdownResponse res = pricingEngineService.calculate(request);

        assertEquals(new BigDecimal("100.00"), res.finalChargeAmount());
        assertEquals(new BigDecimal("0.00"), res.customerExtraFee());
        assertEquals(new BigDecimal("3.48"), res.asaasEstimatedFee());
        assertEquals(new BigDecimal("2.00"), res.glowNetProfit());
        assertEquals(new BigDecimal("94.52"), res.salonNetPayout());
    }

    @Test
    void testAbsorbedBySalonCreditCardMultipleInstallments() {
        PricingQuoteRequest request = new PricingQuoteRequest(
                new BigDecimal("100.00"),
                BookingPaymentScope.FULL_100_PERCENT,
                PaymentMethod.CREDIT_CARD,
                3,
                FeePayerMode.ABSORBED_BY_SALON
        );

        PricingBreakdownResponse res = pricingEngineService.calculate(request);

        assertEquals(new BigDecimal("100.00"), res.finalChargeAmount());
        assertEquals(new BigDecimal("3.98"), res.asaasEstimatedFee());
        assertEquals(new BigDecimal("2.00"), res.glowNetProfit());
        assertEquals(new BigDecimal("94.02"), res.salonNetPayout());
    }

    @Test
    void testAbsorbedBySalonDebitCard() {
        PricingQuoteRequest request = new PricingQuoteRequest(
                new BigDecimal("50.00"),
                BookingPaymentScope.DEPOSIT_20_PERCENT,
                PaymentMethod.DEBIT_CARD,
                1,
                FeePayerMode.ABSORBED_BY_SALON
        );

        PricingBreakdownResponse res = pricingEngineService.calculate(request);

        assertEquals(new BigDecimal("10.00"), res.finalChargeAmount());
        assertEquals(new BigDecimal("0.54"), res.asaasEstimatedFee());
        assertEquals(new BigDecimal("2.00"), res.glowNetProfit());
        assertEquals(new BigDecimal("7.46"), res.salonNetPayout());
    }

    @Test
    void testAbsorbedBySalonBelowMinimumThrows() {
        PricingQuoteRequest request = new PricingQuoteRequest(
                new BigDecimal("10.00"),
                BookingPaymentScope.DEPOSIT_20_PERCENT,
                PaymentMethod.PIX,
                1,
                FeePayerMode.ABSORBED_BY_SALON
        );

        assertThrows(BusinessValidationException.class, () -> pricingEngineService.calculate(request));
    }

    @Test
    void testHybridSplitPix() {
        PricingQuoteRequest request = new PricingQuoteRequest(
                new BigDecimal("75.00"),
                BookingPaymentScope.DEPOSIT_20_PERCENT,
                PaymentMethod.PIX,
                1,
                FeePayerMode.HYBRID_SPLIT
        );

        PricingBreakdownResponse res = pricingEngineService.calculate(request);

        assertEquals(new BigDecimal("16.99"), res.finalChargeAmount());
        assertEquals(new BigDecimal("1.99"), res.customerExtraFee());
        assertEquals(new BigDecimal("1.99"), res.asaasEstimatedFee());
        assertEquals(new BigDecimal("2.00"), res.glowNetProfit());
        assertEquals(new BigDecimal("13.00"), res.salonNetPayout());
    }

    @Test
    void testPassToClientCreditCard() {
        PricingQuoteRequest request = new PricingQuoteRequest(
                new BigDecimal("100.00"),
                BookingPaymentScope.FULL_100_PERCENT,
                PaymentMethod.CREDIT_CARD,
                1,
                FeePayerMode.PASS_TO_CLIENT
        );

        PricingBreakdownResponse res = pricingEngineService.calculate(request);

        assertEquals(new BigDecimal("105.65"), res.finalChargeAmount());
        assertEquals(new BigDecimal("5.65"), res.customerExtraFee());
        assertEquals(new BigDecimal("3.65"), res.asaasEstimatedFee());
        assertEquals(new BigDecimal("2.00"), res.glowNetProfit());
        assertEquals(new BigDecimal("100.00"), res.salonNetPayout());
    }
}

