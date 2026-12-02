package com.glow.api.controller;

import com.glow.api.dto.EstablishmentRequest;
import com.glow.api.dto.EstablishmentResponse;
import com.glow.api.dto.onboarding.EmployeeOnboardingDTO;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardResponse;
import com.glow.api.service.EstablishmentOnboardingService;
import com.glow.api.service.OnboardingWizardService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/establishments")
public class EstablishmentController {

    private final EstablishmentOnboardingService onboardingService;
    private final OnboardingWizardService onboardingWizardService;

    public EstablishmentController(
            EstablishmentOnboardingService onboardingService,
            OnboardingWizardService onboardingWizardService
    ) {
        this.onboardingService = onboardingService;
        this.onboardingWizardService = onboardingWizardService;
    }

    @GetMapping
    public ResponseEntity<List<EstablishmentOnboardingWizardResponse>> getAllActiveEstablishments() {
        List<EstablishmentOnboardingWizardResponse> sanitized = onboardingWizardService.getActiveEstablishments()
                .stream()
                .map(this::sanitizePublic)
                .toList();
        return ResponseEntity.ok(sanitized);
    }

    @PostMapping
    public ResponseEntity<EstablishmentResponse> registerEstablishment(@Valid @RequestBody EstablishmentRequest request) {
        EstablishmentResponse response = onboardingService.registerEstablishment(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping("/{id}")
    public ResponseEntity<EstablishmentOnboardingWizardResponse> getEstablishment(@PathVariable String id) {
        EstablishmentOnboardingWizardResponse response = onboardingWizardService.getEstablishment(id);
        if (response == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(sanitizePublic(response));
    }

    private EstablishmentOnboardingWizardResponse sanitizePublic(EstablishmentOnboardingWizardResponse e) {
        List<EmployeeOnboardingDTO> safeEmployees = e.employees() == null ? List.of() : e.employees().stream()
                .map(emp -> new EmployeeOnboardingDTO(
                        emp.fullName(),
                        "",
                        "",
                        "",
                        emp.specialties(),
                        "",
                        "",
                        "",
                        "",
                        emp.commissionPercentage(),
                        emp.payoutCycle(),
                        emp.workingDays(),
                        emp.entryTime(),
                        emp.breakTime(),
                        emp.exitTime(),
                        emp.corporateEmail() != null ? emp.corporateEmail() : "",
                        false
                ))
                .toList();

        return new EstablishmentOnboardingWizardResponse(
                e.establishmentId(),
                e.establishmentName(),
                e.status(),
                e.ownerFullName(),
                "",
                "",
                "",
                "",
                false,
                "",
                "",
                e.asaasWalletId(),
                safeEmployees,
                e.services(),
                e.addressSummary(),
                e.latitude(),
                e.longitude(),
                e.city(),
                e.state(),
                e.noShowSplitRule(),
                e.createdAt(),
                e.logoBase64(),
                e.bannerBase64()
        );
    }
}
