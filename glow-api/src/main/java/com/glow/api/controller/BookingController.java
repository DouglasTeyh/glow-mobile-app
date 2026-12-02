package com.glow.api.controller;

import com.glow.api.domain.exception.BusinessValidationException;
import com.glow.api.dto.booking.BookingCompleteRequest;
import com.glow.api.dto.booking.BookingDTO;
import com.glow.api.dto.booking.TimeSlotDTO;
import com.glow.api.dto.financial.CounterSettlementMethod;
import com.glow.api.dto.financial.CounterSettlementRequest;
import com.glow.api.dto.financial.CounterSettlementResponse;
import com.glow.api.dto.onboarding.EstablishmentOnboardingWizardResponse;
import com.glow.api.dto.onboarding.ServiceOnboardingDTO;
import com.glow.api.service.DataPersistenceService;
import com.glow.api.service.FinancialLedgerService;
import com.glow.api.service.OnboardingWizardService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

@RestController
@RequestMapping("/api/v1")
public class BookingController {

    private final DataPersistenceService persistenceService;
    private final OnboardingWizardService onboardingService;
    private final FinancialLedgerService ledgerService;

    public BookingController(
            DataPersistenceService persistenceService,
            OnboardingWizardService onboardingService,
            FinancialLedgerService ledgerService
    ) {
        this.persistenceService = persistenceService;
        this.onboardingService = onboardingService;
        this.ledgerService = ledgerService;
    }

    @GetMapping("/establishments/{id}/available-slots")
    public ResponseEntity<List<TimeSlotDTO>> getAvailableSlots(
            @PathVariable String id,
            @RequestParam(required = false) String serviceId,
            @RequestParam(required = false) String employeeId,
            @RequestParam(required = false) String date
    ) {
        EstablishmentOnboardingWizardResponse est = onboardingService.getEstablishment(id);
        int durationMinutes = 45;
        if (est != null && est.services() != null && serviceId != null) {
            for (ServiceOnboardingDTO s : est.services()) {
                if (serviceId.equals(s.name()) || serviceId.equals(String.valueOf(s.durationMinutes()))) {
                    durationMinutes = s.durationMinutes() + s.bufferMinutes();
                    break;
                }
            }
        }

        LocalTime openTime = LocalTime.of(9, 0);
        LocalTime closeTime = LocalTime.of(19, 0);

        List<BookingDTO> existingBookings = persistenceService.getAllBookings().stream()
                .filter(b -> id.equals(b.establishmentId()))
                .filter(b -> date == null || date.equals(b.date()))
                .filter(b -> employeeId == null || employeeId.equals(b.employeeCpf()) || employeeId.equals(b.employeeName()))
                .toList();

        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("HH:mm");
        List<TimeSlotDTO> slots = new ArrayList<>();
        LocalTime cursor = openTime;

        while (cursor.plusMinutes(durationMinutes).isBefore(closeTime) || cursor.plusMinutes(durationMinutes).equals(closeTime)) {
            String timeStr = cursor.format(fmt);
            LocalTime end = cursor.plusMinutes(durationMinutes);
            String endTimeStr = end.format(fmt);

            boolean occupied = existingBookings.stream().anyMatch(b -> timeStr.equals(b.time()));
            slots.add(new TimeSlotDTO(timeStr, endTimeStr, !occupied));
            cursor = cursor.plusMinutes(durationMinutes);
        }

        return ResponseEntity.ok(slots);
    }

    @GetMapping("/bookings")
    public ResponseEntity<List<BookingDTO>> getBookings(
            @RequestParam(required = false) String customerEmail,
            @RequestParam(required = false) String establishmentId,
            @RequestParam(required = false) String employeeCpf
    ) {
        List<BookingDTO> list = persistenceService.getAllBookings().stream()
                .filter(b -> customerEmail == null || customerEmail.equalsIgnoreCase(b.customerEmail()))
                .filter(b -> establishmentId == null || establishmentId.equals(b.establishmentId()))
                .filter(b -> employeeCpf == null || employeeCpf.equals(b.employeeCpf()))
                .toList();
        return ResponseEntity.ok(list);
    }

    @PostMapping("/bookings/{id}/complete")
    public ResponseEntity<CounterSettlementResponse> completeBooking(
            @PathVariable String id,
            @RequestBody(required = false) BookingCompleteRequest request
    ) {
        BookingDTO booking = persistenceService.getBooking(id);
        if (booking == null) {
            throw new BusinessValidationException("Reserva não encontrada: " + id);
        }

        CounterSettlementMethod method = CounterSettlementMethod.SALON_PIX;
        if (request != null && request.counterPaymentMethod() != null) {
            try {
                method = CounterSettlementMethod.valueOf(request.counterPaymentMethod());
            } catch (Exception ignored) {}
        }

        BigDecimal upsell = request != null && request.upsellPrice() != null ? request.upsellPrice() : BigDecimal.ZERO;
        boolean isNoShow = request != null && request.isNoShow();

        long basePriceCents = booking.totalAmount().multiply(new BigDecimal(100)).longValue();
        long depositPaidCents = booking.depositPaid().multiply(new BigDecimal(100)).longValue();
        long upsellCents = upsell.multiply(new BigDecimal(100)).longValue();

        CounterSettlementRequest settlementReq = new CounterSettlementRequest(
                id,
                booking.establishmentId(),
                booking.employeeCpf(),
                basePriceCents,
                depositPaidCents,
                upsellCents,
                0L,
                new BigDecimal("40.0"),
                method,
                isNoShow,
                "PROPORTIONAL_COMMISSION"
        );

        CounterSettlementResponse response = ledgerService.settleCounterAndComplete(settlementReq);

        BookingDTO updatedBooking = new BookingDTO(
                booking.id(),
                booking.establishmentId(),
                booking.establishmentName(),
                booking.serviceId(),
                booking.serviceName(),
                booking.employeeCpf(),
                booking.employeeName(),
                booking.customerName(),
                booking.customerEmail(),
                booking.customerCpf(),
                booking.date(),
                booking.time(),
                booking.totalAmount(),
                booking.depositPaid(),
                booking.paymentScope(),
                booking.paymentMethod(),
                isNoShow ? "NO_SHOW" : "COMPLETED",
                booking.asaasPaymentId(),
                booking.pixQrCodePayload(),
                booking.pixEncodedImage(),
                booking.createdAt()
        );
        persistenceService.saveBooking(updatedBooking);

        return ResponseEntity.ok(response);
    }
}

