package com.glow.api.dto;

import com.glow.api.domain.enums.BookingPaymentScope;
import com.glow.api.domain.enums.FeePayerMode;
import com.glow.api.domain.enums.PaymentMethod;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;

public record CheckoutRequest(
        @NotBlank String bookingId,
        @NotBlank String establishmentId,
        @NotBlank String salonWalletId,
        @NotBlank String salonName,
        @NotBlank String customerName,
        @NotBlank String customerEmail,
        @NotBlank String customerCpfCnpj,
        String customerPhone,
        @NotNull @DecimalMin("0.01") BigDecimal baseServiceAmount,
        BookingPaymentScope paymentScope,
        PaymentMethod paymentMethod,
        @Min(1) @Max(6) Integer installments,
        FeePayerMode feePayerMode,
        CreditCardData creditCard,
        CreditCardHolderData creditCardHolder
) {
    public CheckoutRequest {
        if (paymentScope == null) paymentScope = BookingPaymentScope.DEPOSIT_20_PERCENT;
        if (paymentMethod == null) paymentMethod = PaymentMethod.PIX;
        if (installments == null) installments = 1;
        if (feePayerMode == null) feePayerMode = FeePayerMode.ABSORBED_BY_SALON;
    }

    public record CreditCardData(
            String holderName,
            String number,
            String expiryMonth,
            String expiryYear,
            String ccv
    ) {}

    public record CreditCardHolderData(
            String name,
            String email,
            String cpfCnpj,
            String postalCode,
            String addressNumber,
            String phone
    ) {}
}

