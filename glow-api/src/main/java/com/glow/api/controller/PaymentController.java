package com.glow.api.controller;

import com.glow.api.dto.CheckoutRequest;
import com.glow.api.dto.CheckoutResponse;
import com.glow.api.dto.PricingBreakdownResponse;
import com.glow.api.dto.PricingQuoteRequest;
import com.glow.api.service.AsaasIntegrationService;
import com.glow.api.service.PricingEngineService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/payments")
public class PaymentController {

    private final PricingEngineService pricingEngineService;
    private final AsaasIntegrationService asaasIntegrationService;

    public PaymentController(PricingEngineService pricingEngineService, AsaasIntegrationService asaasIntegrationService) {
        this.pricingEngineService = pricingEngineService;
        this.asaasIntegrationService = asaasIntegrationService;
    }

    @PostMapping("/quote")
    public ResponseEntity<PricingBreakdownResponse> quote(@Valid @RequestBody PricingQuoteRequest request) {
        PricingBreakdownResponse breakdown = pricingEngineService.calculate(request);
        return ResponseEntity.ok(breakdown);
    }

    @PostMapping("/checkout")
    public ResponseEntity<CheckoutResponse> checkout(@Valid @RequestBody CheckoutRequest request) {
        PricingQuoteRequest quoteReq = new PricingQuoteRequest(
                request.baseServiceAmount(),
                request.paymentScope(),
                request.paymentMethod(),
                request.installments(),
                request.feePayerMode()
        );

        PricingBreakdownResponse pricing = pricingEngineService.calculate(quoteReq);
        CheckoutResponse response = asaasIntegrationService.processPayment(request, pricing);
        return ResponseEntity.ok(response);
    }
}

