package com.clubbook.backend.repository;

import com.clubbook.backend.Booking;
import com.clubbook.backend.BookingStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface BookingRepository extends JpaRepository<Booking, String> {

    @org.springframework.data.jpa.repository.Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @org.springframework.data.jpa.repository.Query("select b from Booking b where b.id = :id")
    java.util.Optional<Booking> lockForDecision(String id);

    @org.springframework.data.jpa.repository.Query("select b from Booking b where b.date = :date and b.status = :status")
    List<Booking> byDateAndStatus(String date, BookingStatus status);

    boolean existsByRoomId(String roomId);

    List<Booking> findByRoomIdAndDate(String roomId, String date);

    List<Booking> findByStatus(BookingStatus status);

    List<Booking> findByClubName(String clubName);

    List<Booking> findByRoomIdAndStatusAndDateGreaterThanEqualOrderByDateAscStartTimeAsc(
            String roomId,
            BookingStatus status,
            String date
    );
}
