package com.clubbook.backend.service;

import com.clubbook.backend.Booking;
import com.clubbook.backend.BookingStatus;
import com.clubbook.backend.User;
import com.clubbook.backend.UserRole;
import com.clubbook.backend.repository.BookingRepository;
import com.clubbook.backend.repository.UserRepository;

import org.springframework.stereotype.Service;
import org.springframework.security.access.AccessDeniedException;

import java.time.LocalTime;
import java.util.UUID;
import com.clubbook.backend.repository.RoomRepository;
import com.clubbook.backend.repository.EventRepository;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;
import java.util.List;

@Service
public class BookingService {

    private final BookingRepository bookingRepository;
    private final UserRepository userRepository;

    private final RoomRepository rooms;
    private final EventRepository events;

    public BookingService(
            BookingRepository bookingRepository,
            UserRepository userRepository, RoomRepository rooms, EventRepository events) {
        this.rooms = rooms;
        this.events = events;
        this.bookingRepository = bookingRepository;
        this.userRepository = userRepository;
    }

    // Create a booking using the authenticated user's identity
    @Transactional
    public Booking createBooking(Booking booking, String email) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found!"));

        // Only CLUB users can create bookings
        if (user.getRole() != UserRole.CLUB) {
            throw new AccessDeniedException(
                    "Only club accounts can create bookings."
            );
        }

        // Never trust the club name submitted by the frontend
        booking.setClubName(user.getClubName());

        if (booking.getClubName() == null || booking.getClubName().isBlank()) {
            throw new IllegalArgumentException("Club name is required!");
        }

        if (booking.getPurpose() == null || booking.getPurpose().isBlank()) {
            throw new IllegalArgumentException("Booking purpose is required!");
        }

        booking.setId(UUID.randomUUID().toString());
        validateSlot(booking);
        booking.setStatus(BookingStatus.PENDING);
        return bookingRepository.save(booking);
    }

    // ADMIN gets all bookings; CLUB gets only its own bookings
    public List<Booking> getBookingsForUser(String email) {

        User user = userRepository.findByEmail(email)
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found!"));

        if (user.getRole() == UserRole.ADMIN) {
            return bookingRepository.findAll();
        }

        return bookingRepository.findByClubName(user.getClubName());
    }

    // Admin-only pending bookings
    public List<Booking> getPendingBookings() {
        return bookingRepository.findByStatus(BookingStatus.PENDING);
    }

    private void validateSlot(Booking booking) {
        BookingSlot slot = BookingSlot.parse(booking.getDate(), booking.getStartTime(), booking.getEndTime(), booking.getAttendees());
        if (booking.getRoomId() == null) throw new IllegalArgumentException("Choose a room.");
        var room = rooms.lockForApproval(booking.getRoomId()).orElseThrow(() -> new IllegalArgumentException("Room does not exist."));
        if (booking.getAttendees() > room.getCapacity())
            throw new IllegalArgumentException("This room seats up to " + room.getCapacity() + " people.");
        for (Booking other : bookingRepository.findByRoomIdAndDate(room.getId(), slot.date().toString())) {
            if (other.getStatus() == BookingStatus.APPROVED && !other.getId().equals(booking.getId())
                    && slot.start().isBefore(LocalTime.parse(other.getEndTime()))
                    && slot.end().isAfter(LocalTime.parse(other.getStartTime())))
                throw new ResponseStatusException(HttpStatus.CONFLICT, "This room already has an approved booking in that slot.");
        }
    }

    @Transactional
    public Booking updateBookingStatus(String id, BookingStatus status) {
        if (events.existsByBookingId(id))
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Review this booking together with its event in Event requests.");
        return decide(id, status);
    }

    Booking decide(String id, BookingStatus status) {
        Booking booking = bookingRepository.lockForDecision(id)
                .orElseThrow(() -> new IllegalArgumentException("Booking not found."));
        if (booking.getStatus() == status) return booking;
        if (booking.getStatus() != BookingStatus.PENDING)
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This request already has a decision.");
        if (status == BookingStatus.APPROVED) {
            validateSlot(booking);
        }
        booking.setStatus(status);
        return bookingRepository.saveAndFlush(booking);
    }
}
