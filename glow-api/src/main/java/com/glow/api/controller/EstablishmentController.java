package com.glow.api.controller;

import com.glow.api.dto.EstablishmentRequest;
import com.glow.api.dto.EstablishmentResponse;
import com.glow.api.service.EstablishmentOnboardingService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/establishments")
public class EstablishmentController {

    private final EstablishmentOnboardingService onboardingService;

    public EstablishmentController(EstablishmentOnboardingService onboardingService) {
        this.onboardingService = onboardingService;
    }

    @PostMapping
    public ResponseEntity<EstablishmentResponse> registerEstablishment(@Valid @RequestBody EstablishmentRequest request) {
        EstablishmentResponse response = onboardingService.registerEstablishment(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping("/{id}")
    public ResponseEntity<EstablishmentResponse> getEstablishment(@PathVariable String id) {
        EstablishmentResponse response = onboardingService.getEstablishment(id);
        if (response == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(response);
    }
}

