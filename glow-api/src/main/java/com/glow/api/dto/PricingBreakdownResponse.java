package com.glow.api.dto;

import com.glow.api.domain.enums.BookingPaymentScope;
import com.glow.api.domain.enums.FeePayerMode;
import com.glow.api.domain.enums.PaymentMethod;

import java.math.BigDecimal;

public record PricingBreakdownResponse(
        BigDecimal baseServiceAmount,
        BigDecimal targetBaseAmount,
        BigDecimal remainingAtSalonAmount,
        BigDecimal finalChargeAmount,
        BigDecimal customerExtraFee,
        BigDecimal asaasEstimatedFee,
        BigDecimal glowNetProfit,
        BigDecimal salonNetPayout,
        PaymentMethod paymentMethod,
        BookingPaymentScope paymentScope,
        FeePayerMode feePayerMode,
        int installments
) {}

