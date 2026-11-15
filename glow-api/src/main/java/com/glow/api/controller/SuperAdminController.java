package com.glow.api.controller;

import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardResponse;
import com.glow.api.service.OnboardingWizardService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/admin/establishments")
public class SuperAdminController {

    private final OnboardingWizardService onboardingWizardService;

    public SuperAdminController(OnboardingWizardService onboardingWizardService) {
        this.onboardingWizardService = onboardingWizardService;
    }

    @GetMapping("/pending")
    public ResponseEntity<List<EstablishmentOnboardingWizardResponse>> getPending() {
        return ResponseEntity.ok(onboardingWizardService.getPendingEstablishments());
    }

    @PatchMapping("/{id}/approve")
    public ResponseEntity<EstablishmentOnboardingWizardResponse> approve(@PathVariable String id) {
        try {
            EstablishmentOnboardingWizardResponse approved = onboardingWizardService.approveEstablishment(id);
            return ResponseEntity.ok(approved);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @PatchMapping("/{id}/reject")
    public ResponseEntity<EstablishmentOnboardingWizardResponse> reject(
            @PathVariable String id,
            @RequestBody(required = false) Map<String, String> body
    ) {
        String reason = body != null ? body.getOrDefault("reason", "Dados inconsistentes") : "Dados inconsistentes";
        try {
            EstablishmentOnboardingWizardResponse rejected = onboardingWizardService.rejectEstablishment(id, reason);
            return ResponseEntity.ok(rejected);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }
}

