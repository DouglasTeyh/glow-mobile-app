package com.glow.api.dto.booking;

import java.math.BigDecimal;

public record BookingDTO(
        String id,
        String establishmentId,
        String establishmentName,
        String serviceId,
        String serviceName,
        String employeeCpf,
        String employeeName,
        String customerName,
        String customerEmail,
        String customerCpf,
        String date,
        String time,
        BigDecimal totalAmount,
        BigDecimal depositPaid,
        String paymentScope,
        String paymentMethod,
        String status,
        String asaasPaymentId,
        String pixQrCodePayload,
        String pixEncodedImage,
        String createdAt
) {}

