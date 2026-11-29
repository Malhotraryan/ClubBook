package com.clubbook.backend.repository;

import com.clubbook.backend.Event;
import com.clubbook.backend.EventStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface EventRepository extends JpaRepository<Event, String> {

    boolean existsByBookingId(String bookingId);

    List<Event> findByStatus(EventStatus status);

    List<Event> findByClubName(String clubName);
}
