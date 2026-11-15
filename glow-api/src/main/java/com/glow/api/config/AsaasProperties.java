package com.glow.api.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import java.math.BigDecimal;

@ConfigurationProperties(prefix = "asaas")
public record AsaasProperties(
    String baseUrl,
    String apiKey,
    String webhookAccessToken,
    BigDecimal pixFee,
    BigDecimal glowFixedFee
) {
    public AsaasProperties {
        if (baseUrl == null || baseUrl.isBlank()) {
            baseUrl = "https://sandbox.asaas.com/api/v3";
        }
        if (pixFee == null) {
            pixFee = new BigDecimal("1.99");
        }
        if (glowFixedFee == null) {
            glowFixedFee = new BigDecimal("2.00");
        }
    }
}

