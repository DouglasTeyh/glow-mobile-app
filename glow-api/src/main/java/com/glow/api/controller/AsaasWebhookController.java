package com.glow.api.controller;

import com.glow.api.config.AsaasProperties;
import com.glow.api.dto.AsaasWebhookPayload;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.client.RestClient;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/webhooks")
public class AsaasWebhookController {

    private final AsaasProperties asaasProperties;

    @Value("${supabase.url:}")
    private String supabaseUrl;

    @Value("${supabase.service-role-key:}")
    private String supabaseKey;

    public AsaasWebhookController(AsaasProperties asaasProperties) {
        this.asaasProperties = asaasProperties;
    }

    @PostMapping("/asaas")
    public ResponseEntity<Map<String, Object>> handleWebhook(
            @RequestHeader(value = "asaas-access-token", required = false) String token,
            @RequestBody AsaasWebhookPayload payload
    ) {
        String expectedToken = asaasProperties.webhookAccessToken();
        if (expectedToken != null && !expectedToken.isBlank()) {
            if (token == null || !token.equals(expectedToken)) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of(
                        "error", "UNAUTHORIZED",
                        "message", "Invalid asaas-access-token"
                ));
            }
        }

        String event = payload.event();
        if ("PAYMENT_RECEIVED".equalsIgnoreCase(event) || "PAYMENT_CONFIRMED".equalsIgnoreCase(event)) {
            if (payload.payment() != null && payload.payment().containsKey("externalReference")) {
                String bookingId = payload.payment().get("externalReference").toString();
                updateSupabaseBookingStatus(bookingId, "confirmed");
            }
        }

        return ResponseEntity.ok(Map.of(
                "received", true,
                "event", event != null ? event : "UNKNOWN"
        ));
    }

    private void updateSupabaseBookingStatus(String bookingId, String status) {
        if (supabaseUrl == null || supabaseUrl.isBlank() || supabaseKey == null || supabaseKey.isBlank()) {
            return;
        }

        try {
            RestClient supabaseClient = RestClient.builder()
                    .baseUrl(supabaseUrl.replaceAll("/+$", ""))
                    .defaultHeader("apikey", supabaseKey)
                    .defaultHeader("Authorization", "Bearer " + supabaseKey)
                    .defaultHeader("Content-Type", "application/json")
                    .build();

            supabaseClient.patch()
                    .uri(uriBuilder -> uriBuilder.path("/rest/v1/bookings").queryParam("id", "eq." + bookingId).build())
                    .body(Map.of("status", status))
                    .retrieve()
                    .toBodilessEntity();
        } catch (Exception ignored) {
        }
    }
}

