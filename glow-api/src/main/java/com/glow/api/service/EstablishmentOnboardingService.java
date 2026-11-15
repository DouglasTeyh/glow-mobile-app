package com.glow.api.service;

import com.glow.api.dto.EstablishmentRequest;
import com.glow.api.dto.EstablishmentResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class EstablishmentOnboardingService {

    private final AsaasIntegrationService asaasIntegrationService;
    private final Map<String, EstablishmentResponse> memoryStore = new ConcurrentHashMap<>();

    @Value("${supabase.url:}")
    private String supabaseUrl;

    @Value("${supabase.service-role-key:}")
    private String supabaseKey;

    public EstablishmentOnboardingService(AsaasIntegrationService asaasIntegrationService) {
        this.asaasIntegrationService = asaasIntegrationService;
    }

    public EstablishmentResponse registerEstablishment(EstablishmentRequest request) {
        Map<String, Object> subaccount = asaasIntegrationService.createSubaccount(request);

        String accountId = subaccount.getOrDefault("id", "acc_" + UUID.randomUUID()).toString();
        String walletId = subaccount.getOrDefault("walletId", "wal_" + UUID.randomUUID()).toString();
        String establishmentId = "est_" + UUID.nameUUIDFromBytes(request.cpfCnpj().getBytes()).toString().substring(0, 12);
        String now = Instant.now().toString();

        EstablishmentResponse response = new EstablishmentResponse(
                establishmentId,
                request.name(),
                request.email(),
                request.cpfCnpj(),
                accountId,
                walletId,
                request.feePayerMode(),
                request.city(),
                request.state(),
                request.category(),
                now
        );

        memoryStore.put(establishmentId, response);
        syncToSupabaseIfConfigured(request, response);

        return response;
    }

    public EstablishmentResponse getEstablishment(String id) {
        return memoryStore.get(id);
    }

    private void syncToSupabaseIfConfigured(EstablishmentRequest req, EstablishmentResponse res) {
        if (supabaseUrl == null || supabaseUrl.isBlank() || supabaseKey == null || supabaseKey.isBlank()) {
            return;
        }

        try {
            RestClient supabaseClient = RestClient.builder()
                    .baseUrl(supabaseUrl.replaceAll("/+$", ""))
                    .defaultHeader("apikey", supabaseKey)
                    .defaultHeader("Authorization", "Bearer " + supabaseKey)
                    .defaultHeader("Content-Type", "application/json")
                    .defaultHeader("Prefer", "resolution=merge-duplicates")
                    .build();

            Map<String, Object> body = new HashMap<>();
            body.put("name", req.name());
            body.put("category", req.category());
            body.put("address", req.address() + ", " + req.addressNumber() + " - " + req.city() + "/" + req.state());
            body.put("phone", req.phone() != null ? req.phone() : req.mobilePhone());
            body.put("rating", 5.0);
            body.put("is_open", true);
            body.put("asaas_wallet_id", res.asaasWalletId());
            body.put("fee_payer_mode", res.feePayerMode());

            supabaseClient.post()
                    .uri("/rest/v1/establishments")
                    .body(body)
                    .retrieve()
                    .toBodilessEntity();
        } catch (Exception ignored) {
        }
    }
}

