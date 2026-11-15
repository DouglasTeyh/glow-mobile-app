package com.glow.api.controller;

import com.glow.api.service.AsaasIntegrationService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class HealthController {

    private final AsaasIntegrationService asaasIntegrationService;

    public HealthController(AsaasIntegrationService asaasIntegrationService) {
        this.asaasIntegrationService = asaasIntegrationService;
    }

    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> health() {
        return ResponseEntity.ok(Map.of(
                "status", "UP",
                "service", "glow-api",
                "framework", "Spring Boot 3.x",
                "javaVersion", System.getProperty("java.version"),
                "timestamp", Instant.now().toString()
        ));
    }

    @GetMapping("/wallets/master")
    public ResponseEntity<Map<String, Object>> masterWallet() {
        return ResponseEntity.ok(asaasIntegrationService.getMasterWallet());
    }
}

