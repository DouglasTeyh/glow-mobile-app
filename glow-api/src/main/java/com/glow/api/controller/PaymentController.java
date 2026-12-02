package com.glow.api.controller;

import com.glow.api.dto.CheckoutRequest;
import com.glow.api.dto.CheckoutResponse;
import com.glow.api.dto.PricingBreakdownResponse;
import com.glow.api.dto.PricingQuoteRequest;
import com.glow.api.dto.booking.BookingDTO;
import com.glow.api.service.AsaasIntegrationService;
import com.glow.api.service.DataPersistenceService;
import com.glow.api.service.FinancialLedgerService;
import com.glow.api.service.PricingEngineService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.time.Instant;

@RestController
@RequestMapping("/api/v1/payments")
public class PaymentController {

    private final PricingEngineService pricingEngineService;
    private final AsaasIntegrationService asaasIntegrationService;
    private final DataPersistenceService persistenceService;
    private final FinancialLedgerService ledgerService;

    public PaymentController(
            PricingEngineService pricingEngineService,
            AsaasIntegrationService asaasIntegrationService,
            DataPersistenceService persistenceService,
            FinancialLedgerService ledgerService
    ) {
        this.pricingEngineService = pricingEngineService;
        this.asaasIntegrationService = asaasIntegrationService;
        this.persistenceService = persistenceService;
        this.ledgerService = ledgerService;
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

        String pixPayload = response.pix() != null ? response.pix().payload() : "";
        String pixImage = response.pix() != null ? response.pix().encodedImage() : "";

        String employeeCpf = request.employeeCpf();
        if (employeeCpf == null || employeeCpf.isBlank()) {
            employeeCpf = ledgerService.findFirstEmployeeCpf(request.establishmentId());
        }
        if (employeeCpf == null || employeeCpf.isBlank()) {
            employeeCpf = request.customerCpfCnpj();
        }

        BookingDTO booking = new BookingDTO(
                request.bookingId(),
                request.establishmentId(),
                request.salonName(),
                request.serviceId() != null ? request.serviceId() : "srv_default",
                request.serviceName() != null ? request.serviceName() : "Procedimento Agendado",
                employeeCpf,
                "Profissional Responsável",
                request.customerName(),
                request.customerEmail(),
                request.customerCpfCnpj(),
                request.bookingDate() != null ? request.bookingDate() : Instant.now().toString().substring(0, 10),
                request.bookingTime() != null ? request.bookingTime() : "10:00",
                pricing.baseServiceAmount(),
                pricing.finalChargeAmount(),
                request.paymentScope() != null ? request.paymentScope().name() : "DEPOSIT_20_PERCENT",
                request.paymentMethod() != null ? request.paymentMethod().name() : "PIX",
                response.status() != null ? response.status() : "PENDING",
                response.paymentId(),
                pixPayload,
                pixImage,
                Instant.now().toString()
        );
        persistenceService.saveBooking(booking);

        long depositCents = pricing.finalChargeAmount().multiply(new BigDecimal(100)).longValue();
        ledgerService.recordBookingDepositEscrow(request.establishmentId(), employeeCpf, depositCents, new BigDecimal("40.0"));

        return ResponseEntity.ok(response);
    }
}
