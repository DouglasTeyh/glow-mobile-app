package com.glow.api.controller;

import com.glow.api.dto.financial.PayoutExecutionResponse;
import com.glow.api.dto.financial.PayoutRequestDTO;
import com.glow.api.service.FinancialLedgerService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/payout-requests")
public class PayoutRequestController {

    private final FinancialLedgerService financialLedgerService;

    public PayoutRequestController(FinancialLedgerService financialLedgerService) {
        this.financialLedgerService = financialLedgerService;
    }

    @PostMapping
    public ResponseEntity<PayoutRequestDTO> createRequest(@RequestBody PayoutRequestDTO request) {
        return ResponseEntity.ok(financialLedgerService.createPayoutRequest(request));
    }

    @GetMapping("/pending/{establishmentId}")
    public ResponseEntity<List<PayoutRequestDTO>> getPending(@PathVariable String establishmentId) {
        return ResponseEntity.ok(financialLedgerService.getOwnerDashboardSummary(establishmentId).pendingAdvanceRequests());
    }

    @PatchMapping("/{id}/approve")
    public ResponseEntity<PayoutExecutionResponse> approve(@PathVariable String id) {
        return ResponseEntity.ok(financialLedgerService.approvePayoutRequest(id));
    }

    @PatchMapping("/{id}/reject")
    public ResponseEntity<PayoutRequestDTO> reject(@PathVariable String id) {
        return ResponseEntity.ok(financialLedgerService.rejectPayoutRequest(id));
    }
}

