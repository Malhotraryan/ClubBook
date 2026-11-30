package com.clubbook.backend.service;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;

public record BookingSlot(LocalDate date, LocalTime start, LocalTime end) {
    public static final ZoneId CAMPUS = ZoneId.of("Asia/Kolkata");

    public static BookingSlot parse(String date, String start, String end, int seats) {
        if (date == null || start == null || end == null || seats < 1)
            throw new IllegalArgumentException("Enter a date, both times and at least one attendee.");
        try {
            var slot = new BookingSlot(LocalDate.parse(date), LocalTime.parse(start), LocalTime.parse(end));
            if (!slot.end.isAfter(slot.start))
                throw new IllegalArgumentException("End time must be after start time on the same day.");
            if (!slot.date.atTime(slot.start).isAfter(java.time.LocalDateTime.now(CAMPUS)))
                throw new IllegalArgumentException("Choose a future start time (campus time).");
            return slot;
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException("Enter a valid date and time.");
        }
    }
}
