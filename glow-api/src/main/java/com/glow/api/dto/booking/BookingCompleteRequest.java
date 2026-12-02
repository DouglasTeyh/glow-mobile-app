package com.glow.api.dto.booking;

import java.math.BigDecimal;

public record BookingCompleteRequest(
        String counterPaymentMethod,
        BigDecimal upsellPrice,
        boolean isNoShow
) {}

