package com.glow.api.dto.booking;

public record TimeSlotDTO(
        String time,
        String endTime,
        boolean available
) {}

