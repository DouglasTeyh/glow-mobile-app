package com.glow.api.dto;

import com.glow.api.domain.enums.PaymentMethod;

import java.util.Map;

public record CheckoutResponse(
        String paymentId,
        String bookingId,
        String status,
        PaymentMethod paymentMethod,
        PricingBreakdownResponse pricing,
        PixData pix,
        Map<String, Object> rawAsaasResponse
) {
    public record PixData(
            String encodedImage,
            String payload,
            String expirationDate
    ) {}
}

