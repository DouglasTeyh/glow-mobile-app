package com.glow.api.service;

import com.glow.api.domain.exception.BusinessValidationException;
import com.glow.api.dto.financial.*;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

@Service
public class FinancialLedgerService {

    private final AsaasIntegrationService asaasIntegrationService;

    private static class EmployeeState {
        String establishmentId;
        String employeeCpf;
        String employeeName;
        String corporateEmail;
        String pixKey;
        PayoutCycle payoutCycle;
        BigDecimal commissionPercent;
        long availableBalanceCents;
        long pendingFutureBalanceCents;
        int completedProceduresToday;
        int completedProceduresWeek;
        int completedProceduresMonth;
        long totalRevenueGeneratedCents;
        double ratingAverage;
        int reviewCount;
        long creditLimitCents;
        String nextScheduledPayoutDate;
        List<ScheduleBlockRequest> blockedWindows = new ArrayList<>();
    }

    private final Map<String, EmployeeState> employeesByCpf = new ConcurrentHashMap<>();
    private final Map<String, PayoutRequestDTO> payoutRequestsById = new ConcurrentHashMap<>();
    private long totalGrossRevenueAccumulator = 385000L;
    private long totalNetRevenueAccumulator = 345000L;
    private long totalStaffCommissionsAccumulator = 138000L;

    public FinancialLedgerService(AsaasIntegrationService asaasIntegrationService) {
        this.asaasIntegrationService = asaasIntegrationService;
        seedDefaultStaff();
    }

    private void seedDefaultStaff() {
        EmployeeState lucas = new EmployeeState();
        lucas.establishmentId = "est_studio_noir";
        lucas.employeeCpf = "12345678901";
        lucas.employeeName = "Lucas P.";
        lucas.corporateEmail = "lucas272006.studionoirbeleza@glow.com";
        lucas.pixKey = "12345678901";
        lucas.payoutCycle = PayoutCycle.SEMANAL;
        lucas.commissionPercent = new BigDecimal("40.0");
        lucas.availableBalanceCents = 24500L;
        lucas.pendingFutureBalanceCents = 1500L;
        lucas.completedProceduresToday = 3;
        lucas.completedProceduresWeek = 14;
        lucas.completedProceduresMonth = 52;
        lucas.totalRevenueGeneratedCents = 390000L;
        lucas.ratingAverage = 4.9;
        lucas.reviewCount = 98;
        lucas.creditLimitCents = 20000L;
        lucas.nextScheduledPayoutDate = LocalDate.now().plusDays(2).toString();
        employeesByCpf.put(lucas.employeeCpf, lucas);

        EmployeeState carla = new EmployeeState();
        carla.establishmentId = "est_studio_noir";
        carla.employeeCpf = "98765432100";
        carla.employeeName = "Carla M.";
        carla.corporateEmail = "carla101995.studionoirbeleza@glow.com";
        carla.pixKey = "98765432100";
        carla.payoutCycle = PayoutCycle.QUINZENAL;
        carla.commissionPercent = new BigDecimal("45.0");
        carla.availableBalanceCents = 41200L;
        carla.pendingFutureBalanceCents = 3200L;
        carla.completedProceduresToday = 2;
        carla.completedProceduresWeek = 11;
        carla.completedProceduresMonth = 45;
        carla.totalRevenueGeneratedCents = 360000L;
        carla.ratingAverage = 5.0;
        carla.reviewCount = 112;
        carla.creditLimitCents = 30000L;
        carla.nextScheduledPayoutDate = LocalDate.now().plusDays(5).toString();
        employeesByCpf.put(carla.employeeCpf, carla);
    }

    public synchronized void recordBookingDepositEscrow(String establishmentId, String employeeCpf, long basePriceCents, BigDecimal commissionPercent) {
        EmployeeState employee = getOrCreateEmployee(establishmentId, employeeCpf, "Profissional", commissionPercent);
        long estimatedCommission = calculateCommissionAmount(basePriceCents, 0L, 0L, commissionPercent);
        employee.pendingFutureBalanceCents += estimatedCommission;
    }

    public synchronized CounterSettlementResponse settleCounterAndComplete(CounterSettlementRequest req) {
        EmployeeState employee = getOrCreateEmployee(req.establishmentId(), req.employeeCpf(), "Profissional", req.employeeCommissionPercent());

        long totalGross = req.baseServicePriceCents() + req.upsellPriceCents();
        long fixedGlowFee = 200L;
        long fixedAsaasFee = 199L;
        long serviceNetAfterFees = Math.max(0L, totalGross - fixedGlowFee - fixedAsaasFee);

        long employeeCommission;
        long cashDeduction = 0L;

        if (req.isNoShow()) {
            long netDeposit = Math.max(0L, req.depositPaidCents() - fixedGlowFee - fixedAsaasFee);
            String rule = req.noShowSplitRule() != null ? req.noShowSplitRule() : "PROPORTIONAL_COMMISSION";
            if ("100_SALON".equals(rule)) {
                employeeCommission = 0L;
            } else if ("100_EMPLOYEE".equals(rule)) {
                employeeCommission = netDeposit;
            } else {
                employeeCommission = Math.round(netDeposit * (req.employeeCommissionPercent().doubleValue() / 100.0));
            }

            long estimatedOldDepositCommission = calculateCommissionAmount(req.baseServicePriceCents(), 0L, 0L, req.employeeCommissionPercent());
            employee.pendingFutureBalanceCents = Math.max(0L, employee.pendingFutureBalanceCents - estimatedOldDepositCommission);
            employee.availableBalanceCents += employeeCommission;
        } else {
            long commissionBase = Math.max(0L, serviceNetAfterFees - req.supplyFixedCostCents());
            employeeCommission = Math.round(commissionBase * (req.employeeCommissionPercent().doubleValue() / 100.0));

            long estimatedOldDepositCommission = calculateCommissionAmount(req.baseServicePriceCents(), 0L, 0L, req.employeeCommissionPercent());
            employee.pendingFutureBalanceCents = Math.max(0L, employee.pendingFutureBalanceCents - estimatedOldDepositCommission);

            if (req.counterPaymentMethod() == CounterSettlementMethod.CASH_TO_EMPLOYEE) {
                long cashCollectedAtCounter = Math.max(0L, req.baseServicePriceCents() - req.depositPaidCents()) + req.upsellPriceCents();
                long salonShareOfCash = cashCollectedAtCounter - employeeCommission;
                if (salonShareOfCash > 0) {
                    cashDeduction = salonShareOfCash;
                    employee.availableBalanceCents -= cashDeduction;
                } else {
                    employee.availableBalanceCents += (-salonShareOfCash);
                }
            } else {
                employee.availableBalanceCents += employeeCommission;
            }

            employee.completedProceduresToday++;
            employee.completedProceduresWeek++;
            employee.completedProceduresMonth++;
            employee.totalRevenueGeneratedCents += totalGross;
        }

        totalGrossRevenueAccumulator += totalGross;
        totalNetRevenueAccumulator += serviceNetAfterFees;
        totalStaffCommissionsAccumulator += employeeCommission;

        long salonNetProfit = Math.max(0L, serviceNetAfterFees - employeeCommission);

        return new CounterSettlementResponse(
                req.bookingId(),
                totalGross,
                serviceNetAfterFees,
                employeeCommission,
                salonNetProfit,
                cashDeduction,
                employee.availableBalanceCents,
                employee.pendingFutureBalanceCents,
                "Liquidação concluída com sucesso via " + req.counterPaymentMethod()
        );
    }

    public synchronized PayoutExecutionResponse executePayout(String establishmentId, PayoutExecutionRequest req) {
        if (req.amountCents() <= 0) {
            throw new BusinessValidationException("Valor de pagamento deve ser maior que zero.");
        }

        EmployeeState employee = employeesByCpf.get(req.employeeCpf());
        if (employee == null) {
            throw new BusinessValidationException("Funcionário não localizado: " + req.employeeCpf());
        }

        long maxAllowed = employee.availableBalanceCents + (req.isAdvance() ? employee.creditLimitCents : 0L);
        if (req.amountCents() > maxAllowed) {
            throw new BusinessValidationException("Saldo insuficiente. Disponível: R$ "
                    + (employee.availableBalanceCents / 100.0)
                    + (req.isAdvance() ? " (+ limite R$ " + (employee.creditLimitCents / 100.0) + ")" : ""));
        }

        BigDecimal transferValue = BigDecimal.valueOf(req.amountCents()).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
        Map<String, Object> asaasResp = asaasIntegrationService.transferPix(transferValue, req.pixKey(), req.note());

        employee.availableBalanceCents -= req.amountCents();

        String payoutId = "pay_" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        String asaasId = asaasResp.getOrDefault("id", "trf_mock_" + payoutId).toString();

        return new PayoutExecutionResponse(
                payoutId,
                req.employeeCpf(),
                req.amountCents(),
                "DONE",
                asaasId,
                LocalDate.now().toString(),
                employee.availableBalanceCents
        );
    }

    public synchronized PayoutRequestDTO createPayoutRequest(PayoutRequestDTO req) {
        if (req.amountCents() <= 0) {
            throw new BusinessValidationException("Valor da solicitação deve ser positivo.");
        }

        EmployeeState employee = employeesByCpf.get(req.employeeCpf());
        if (employee != null) {
            long maxAllowed = employee.availableBalanceCents + employee.creditLimitCents;
            if (req.amountCents() > maxAllowed) {
                throw new BusinessValidationException("Valor excede o limite disponível para adiantamento.");
            }
        }

        String id = req.id() != null && !req.id().isBlank() ? req.id() : "req_" + UUID.randomUUID().toString().substring(0, 8);
        PayoutRequestDTO created = new PayoutRequestDTO(
                id,
                req.establishmentId(),
                req.employeeCpf(),
                employee != null ? employee.employeeName : req.employeeName(),
                employee != null ? employee.corporateEmail : req.corporateEmail(),
                employee != null ? employee.pixKey : req.pixKey(),
                req.amountCents(),
                req.note(),
                PayoutRequestStatus.PENDING_OWNER_APPROVAL,
                LocalDate.now().toString(),
                null
        );

        payoutRequestsById.put(id, created);
        return created;
    }

    public synchronized PayoutExecutionResponse approvePayoutRequest(String requestId) {
        PayoutRequestDTO request = payoutRequestsById.get(requestId);
        if (request == null) {
            throw new BusinessValidationException("Solicitação de adiantamento não encontrada: " + requestId);
        }

        PayoutExecutionRequest execReq = new PayoutExecutionRequest(
                request.employeeCpf(),
                request.amountCents(),
                request.pixKey(),
                true,
                "Adiantamento aprovado pelo gestor"
        );

        PayoutExecutionResponse response = executePayout(request.establishmentId(), execReq);

        PayoutRequestDTO updated = new PayoutRequestDTO(
                request.id(),
                request.establishmentId(),
                request.employeeCpf(),
                request.employeeName(),
                request.corporateEmail(),
                request.pixKey(),
                request.amountCents(),
                request.note(),
                PayoutRequestStatus.APPROVED_PAID,
                request.requestedAt(),
                LocalDate.now().toString()
        );
        payoutRequestsById.put(requestId, updated);

        return response;
    }

    public synchronized PayoutRequestDTO rejectPayoutRequest(String requestId) {
        PayoutRequestDTO request = payoutRequestsById.get(requestId);
        if (request == null) {
            throw new BusinessValidationException("Solicitação de adiantamento não encontrada: " + requestId);
        }

        PayoutRequestDTO updated = new PayoutRequestDTO(
                request.id(),
                request.establishmentId(),
                request.employeeCpf(),
                request.employeeName(),
                request.corporateEmail(),
                request.pixKey(),
                request.amountCents(),
                request.note(),
                PayoutRequestStatus.REJECTED,
                request.requestedAt(),
                LocalDate.now().toString()
        );
        payoutRequestsById.put(requestId, updated);
        return updated;
    }

    public synchronized OwnerDashboardSummaryDTO getOwnerDashboardSummary(String establishmentId) {
        List<EmployeeFinancialProfileDTO> employeeList = employeesByCpf.values().stream()
                .filter(e -> establishmentId == null || establishmentId.equals(e.establishmentId) || "all".equals(establishmentId))
                .map(this::mapToProfileDTO)
                .collect(Collectors.toList());

        List<PayoutRequestDTO> pendingRequests = payoutRequestsById.values().stream()
                .filter(r -> r.status() == PayoutRequestStatus.PENDING_OWNER_APPROVAL)
                .filter(r -> establishmentId == null || establishmentId.equals(r.establishmentId()) || "all".equals(establishmentId))
                .collect(Collectors.toList());

        long staffCommissions = employeeList.stream().mapToLong(EmployeeFinancialProfileDTO::availableBalanceCents).sum();
        long netProfit = Math.max(0L, totalNetRevenueAccumulator - staffCommissions);

        return new OwnerDashboardSummaryDTO(
                establishmentId != null ? establishmentId : "est_studio_noir",
                "Studio Noir Beleza & Estética",
                totalGrossRevenueAccumulator,
                totalNetRevenueAccumulator,
                staffCommissions,
                netProfit,
                employeeList,
                pendingRequests
        );
    }

    public synchronized EmployeeDashboardSummaryDTO getEmployeeDashboardSummary(String establishmentId, String employeeCpf) {
        EmployeeState employee = employeesByCpf.get(employeeCpf);
        if (employee == null) {
            employee = getOrCreateEmployee(establishmentId, employeeCpf, "Profissional", new BigDecimal("40.0"));
        }

        long avgTicket = employee.completedProceduresMonth > 0
                ? employee.totalRevenueGeneratedCents / employee.completedProceduresMonth
                : 7500L;

        List<PayoutRequestDTO> employeeRequests = payoutRequestsById.values().stream()
                .filter(r -> r.employeeCpf().equals(employeeCpf))
                .collect(Collectors.toList());

        return new EmployeeDashboardSummaryDTO(
                employee.establishmentId,
                employee.employeeCpf,
                employee.employeeName,
                employee.corporateEmail,
                employee.pixKey,
                employee.availableBalanceCents / 2,
                employee.availableBalanceCents,
                employee.pendingFutureBalanceCents,
                employee.creditLimitCents,
                employee.completedProceduresMonth,
                avgTicket,
                employee.ratingAverage,
                employee.reviewCount,
                employee.payoutCycle,
                employee.nextScheduledPayoutDate,
                employeeRequests
        );
    }

    public synchronized void blockSchedule(String employeeCpf, ScheduleBlockRequest req) {
        EmployeeState employee = employeesByCpf.get(employeeCpf);
        if (employee != null) {
            employee.blockedWindows.add(req);
        }
    }

    public synchronized List<ScheduleBlockRequest> getBlockedSchedule(String employeeCpf) {
        EmployeeState employee = employeesByCpf.get(employeeCpf);
        return employee != null ? Collections.unmodifiableList(employee.blockedWindows) : Collections.emptyList();
    }

    private EmployeeState getOrCreateEmployee(String establishmentId, String cpf, String name, BigDecimal commissionPercent) {
        return employeesByCpf.computeIfAbsent(cpf, k -> {
            EmployeeState e = new EmployeeState();
            e.establishmentId = establishmentId != null ? establishmentId : "est_studio_noir";
            e.employeeCpf = cpf;
            e.employeeName = name;
            e.corporateEmail = cpf + "@glow.com";
            e.pixKey = cpf;
            e.payoutCycle = PayoutCycle.SEMANAL;
            e.commissionPercent = commissionPercent != null ? commissionPercent : new BigDecimal("40.0");
            e.availableBalanceCents = 0L;
            e.pendingFutureBalanceCents = 0L;
            e.completedProceduresToday = 0;
            e.completedProceduresWeek = 0;
            e.completedProceduresMonth = 0;
            e.totalRevenueGeneratedCents = 0L;
            e.ratingAverage = 5.0;
            e.reviewCount = 0;
            e.creditLimitCents = 20000L;
            e.nextScheduledPayoutDate = LocalDate.now().plusDays(7).toString();
            return e;
        });
    }

    private long calculateCommissionAmount(long grossCents, long supplyCents, long feesCents, BigDecimal percent) {
        long net = Math.max(0L, grossCents - supplyCents - feesCents);
        double pct = percent != null ? percent.doubleValue() : 40.0;
        return Math.round(net * (pct / 100.0));
    }

    private EmployeeFinancialProfileDTO mapToProfileDTO(EmployeeState e) {
        return new EmployeeFinancialProfileDTO(
                e.employeeCpf,
                e.employeeName,
                e.corporateEmail,
                e.pixKey,
                e.payoutCycle,
                e.commissionPercent,
                e.availableBalanceCents,
                e.pendingFutureBalanceCents,
                e.completedProceduresToday,
                e.completedProceduresWeek,
                e.completedProceduresMonth,
                e.totalRevenueGeneratedCents,
                e.ratingAverage,
                e.reviewCount,
                e.creditLimitCents,
                e.nextScheduledPayoutDate
        );
    }
}
