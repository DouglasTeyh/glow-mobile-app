package com.glow.api.controller;

import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardRequest;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardResponse;
import com.glow.api.service.OnboardingWizardService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/establishments")
public class EstablishmentOnboardingController {

    private final OnboardingWizardService onboardingWizardService;

    public EstablishmentOnboardingController(OnboardingWizardService onboardingWizardService) {
        this.onboardingWizardService = onboardingWizardService;
    }

    @PostMapping("/onboarding")
    public ResponseEntity<EstablishmentOnboardingWizardResponse> onboarding(@RequestBody EstablishmentOnboardingWizardRequest request) {
        EstablishmentOnboardingWizardResponse response = onboardingWizardService.register(request);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/active")
    public ResponseEntity<List<EstablishmentOnboardingWizardResponse>> getActive() {
        return ResponseEntity.ok(onboardingWizardService.getActiveEstablishments());
    }

    @GetMapping("/{id}")
    public ResponseEntity<EstablishmentOnboardingWizardResponse> getById(@PathVariable String id) {
        EstablishmentOnboardingWizardResponse est = onboardingWizardService.getEstablishment(id);
        if (est == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(est);
    }
}

