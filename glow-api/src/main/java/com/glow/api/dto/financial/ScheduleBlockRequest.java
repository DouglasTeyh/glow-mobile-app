package com.glow.api.dto.financial;

public record ScheduleBlockRequest(
        String employeeCpf,
        String date,
        String startTime,
        String endTime,
        String reason
) {}

