package com.glow.api.dto;

import java.util.Map;

public record AsaasWebhookPayload(
        String id,
        String event,
        String dateCreated,
        Map<String, Object> payment
) {}

