package com.glow.api.controller;

import com.glow.api.dto.financial.*;
import com.glow.api.service.FinancialLedgerService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/establishments")
public class FinancialLedgerController {

    private final FinancialLedgerService financialLedgerService;

    public FinancialLedgerController(FinancialLedgerService financialLedgerService) {
        this.financialLedgerService = financialLedgerService;
    }

    @GetMapping("/{id}/financial-dashboard")
    public ResponseEntity<OwnerDashboardSummaryDTO> getOwnerDashboardSummary(@PathVariable String id) {
        return ResponseEntity.ok(financialLedgerService.getOwnerDashboardSummary(id));
    }

    @PostMapping("/{id}/counter-settlement")
    public ResponseEntity<CounterSettlementResponse> settleCounter(
            @PathVariable String id,
            @RequestBody CounterSettlementRequest request) {
        return ResponseEntity.ok(financialLedgerService.settleCounterAndComplete(request));
    }

    @PostMapping("/{id}/payouts")
    public ResponseEntity<PayoutExecutionResponse> executePayout(
            @PathVariable String id,
            @RequestBody PayoutExecutionRequest request) {
        return ResponseEntity.ok(financialLedgerService.executePayout(id, request));
    }

    @GetMapping("/{id}/employees/{cpf}/dashboard")
    public ResponseEntity<EmployeeDashboardSummaryDTO> getEmployeeDashboard(
            @PathVariable String id,
            @PathVariable String cpf) {
        return ResponseEntity.ok(financialLedgerService.getEmployeeDashboardSummary(id, cpf));
    }

    @PostMapping("/{id}/employees/{cpf}/schedule-blocks")
    public ResponseEntity<Void> blockSchedule(
            @PathVariable String id,
            @PathVariable String cpf,
            @RequestBody ScheduleBlockRequest request) {
        financialLedgerService.blockSchedule(cpf, request);
        return ResponseEntity.ok().build();
    }

    @GetMapping("/{id}/employees/{cpf}/schedule-blocks")
    public ResponseEntity<List<ScheduleBlockRequest>> getScheduleBlocks(
            @PathVariable String id,
            @PathVariable String cpf) {
        return ResponseEntity.ok(financialLedgerService.getBlockedSchedule(cpf));
    }
}

