package com.glow.api.service;

import com.glow.api.config.AsaasProperties;
import com.glow.api.domain.enums.BookingPaymentScope;
import com.glow.api.domain.enums.FeePayerMode;
import com.glow.api.domain.enums.PaymentMethod;
import com.glow.api.domain.exception.BusinessValidationException;
import com.glow.api.dto.PricingBreakdownResponse;
import com.glow.api.dto.PricingQuoteRequest;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;

@Service
public class PricingEngineService {

    private final AsaasProperties asaasProperties;

    public PricingEngineService(AsaasProperties asaasProperties) {
        this.asaasProperties = asaasProperties;
    }

    public PricingBreakdownResponse calculate(PricingQuoteRequest request) {
        BigDecimal base = request.baseServiceAmount();
        if (base == null || base.compareTo(BigDecimal.ZERO) <= 0) {
            throw new BusinessValidationException("Base service amount must be strictly positive");
        }

        int installments = request.installments() != null ? request.installments() : 1;
        if (installments < 1 || installments > 6) {
            throw new BusinessValidationException("Installments must be between 1 and 6");
        }

        BookingPaymentScope scope = request.paymentScope() != null ? request.paymentScope() : BookingPaymentScope.DEPOSIT_20_PERCENT;
        PaymentMethod method = request.paymentMethod() != null ? request.paymentMethod() : PaymentMethod.PIX;
        FeePayerMode mode = request.feePayerMode() != null ? request.feePayerMode() : FeePayerMode.ABSORBED_BY_SALON;

        BigDecimal targetBase;
        BigDecimal remainingAtSalon;

        if (scope == BookingPaymentScope.DEPOSIT_20_PERCENT) {
            targetBase = base.multiply(new BigDecimal("0.20")).setScale(2, RoundingMode.HALF_UP);
            remainingAtSalon = base.subtract(targetBase).setScale(2, RoundingMode.HALF_UP);
        } else {
            targetBase = base.setScale(2, RoundingMode.HALF_UP);
            remainingAtSalon = new BigDecimal("0.00");
        }

        BigDecimal glowFixedFee = asaasProperties.glowFixedFee();

        BigDecimal fixedGatewayFee;
        BigDecimal pctGatewayFee;

        switch (method) {
            case PIX -> {
                fixedGatewayFee = asaasProperties.pixFee();
                pctGatewayFee = new BigDecimal("0.0000");
            }
            case CREDIT_CARD -> {
                fixedGatewayFee = new BigDecimal("0.49");
                pctGatewayFee = installments <= 1 ? new BigDecimal("0.0299") : new BigDecimal("0.0349");
            }
            case DEBIT_CARD -> {
                fixedGatewayFee = new BigDecimal("0.35");
                pctGatewayFee = new BigDecimal("0.0189");
            }
            default -> throw new BusinessValidationException("Unsupported payment method: " + method);
        }

        BigDecimal finalChargeAmount;
        BigDecimal customerExtraFee;
        BigDecimal asaasFee;
        BigDecimal salonNetPayout;

        switch (mode) {
            case ABSORBED_BY_SALON -> {
                finalChargeAmount = targetBase;
                customerExtraFee = new BigDecimal("0.00");
                asaasFee = finalChargeAmount.multiply(pctGatewayFee).add(fixedGatewayFee).setScale(2, RoundingMode.HALF_UP);
                BigDecimal requiredMinimum = asaasFee.add(glowFixedFee);
                if (finalChargeAmount.compareTo(requiredMinimum) <= 0) {
                    throw new BusinessValidationException("Transaction amount (" + finalChargeAmount + ") is below minimum fee threshold (" + requiredMinimum + ")");
                }
                salonNetPayout = finalChargeAmount.subtract(asaasFee).subtract(glowFixedFee).setScale(2, RoundingMode.HALF_UP);
            }
            case HYBRID_SPLIT -> {
                finalChargeAmount = targetBase.add(fixedGatewayFee).setScale(2, RoundingMode.HALF_UP);
                customerExtraFee = finalChargeAmount.subtract(targetBase).setScale(2, RoundingMode.HALF_UP);
                asaasFee = finalChargeAmount.multiply(pctGatewayFee).add(fixedGatewayFee).setScale(2, RoundingMode.HALF_UP);
                salonNetPayout = finalChargeAmount.subtract(asaasFee).subtract(glowFixedFee).setScale(2, RoundingMode.HALF_UP);
            }
            case PASS_TO_CLIENT -> {
                BigDecimal numerator = targetBase.add(glowFixedFee).add(fixedGatewayFee);
                BigDecimal denominator = BigDecimal.ONE.subtract(pctGatewayFee);
                finalChargeAmount = numerator.divide(denominator, 2, RoundingMode.HALF_UP);
                customerExtraFee = finalChargeAmount.subtract(targetBase).setScale(2, RoundingMode.HALF_UP);
                asaasFee = finalChargeAmount.multiply(pctGatewayFee).add(fixedGatewayFee).setScale(2, RoundingMode.HALF_UP);
                salonNetPayout = finalChargeAmount.subtract(asaasFee).subtract(glowFixedFee).setScale(2, RoundingMode.HALF_UP);
            }
            default -> throw new BusinessValidationException("Unsupported fee payer mode: " + mode);
        }

        return new PricingBreakdownResponse(
                base.setScale(2, RoundingMode.HALF_UP),
                targetBase,
                remainingAtSalon,
                finalChargeAmount,
                customerExtraFee,
                asaasFee,
                glowFixedFee,
                salonNetPayout,
                method,
                scope,
                mode,
                installments
        );
    }
}

