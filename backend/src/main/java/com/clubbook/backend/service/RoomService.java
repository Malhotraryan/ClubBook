package com.clubbook.backend.service;

import com.clubbook.backend.Booking;
import com.clubbook.backend.BookingStatus;
import com.clubbook.backend.Room;
import com.clubbook.backend.dto.RoomBookingResponse;
import com.clubbook.backend.repository.BookingRepository;
import com.clubbook.backend.repository.RoomRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

@Service
public class RoomService {

    private final RoomRepository roomRepository;
    private final BookingRepository bookingRepository;

    public RoomService(
            RoomRepository roomRepository,
            BookingRepository bookingRepository) {
        this.roomRepository = roomRepository;
        this.bookingRepository = bookingRepository;
    }

    public Room addRoom(Room room) {
        validateRoom(room);
        if (room.getId() == null || room.getId().isBlank()) room.setId(java.util.UUID.randomUUID().toString());
        if (roomRepository.existsById(room.getId())) throw new IllegalArgumentException("Room ID is already in use.");
        return roomRepository.save(room);
    }

    private RuntimeException missingRoom() {
        return new org.springframework.web.server.ResponseStatusException(org.springframework.http.HttpStatus.NOT_FOUND, "Room not found.");
    }

    public Room getRoomById(String id) {
        return roomRepository.findById(id).orElseThrow(this::missingRoom);
    }

    @org.springframework.transaction.annotation.Transactional
    public Room updateRoom(String id, Room updatedRoom) {
        Room current = roomRepository.lockForApproval(id).orElseThrow(this::missingRoom);
        if (updatedRoom.getCapacity() < current.getCapacity()) {
            var now = java.time.LocalDateTime.now(BookingSlot.CAMPUS);
            var approved = bookingRepository.findByRoomIdAndStatusAndDateGreaterThanEqualOrderByDateAscStartTimeAsc(
                    id, BookingStatus.APPROVED, now.toLocalDate().toString());
            if (approved.stream().anyMatch(b -> b.getAttendees() > updatedRoom.getCapacity()
                    && LocalDate.parse(b.getDate()).atTime(LocalTime.parse(b.getEndTime())).isAfter(now)))
                throw new IllegalArgumentException("An approved booking needs more seats than the proposed capacity.");
        }

        validateRoom(updatedRoom);
        updatedRoom.setId(id);
        return roomRepository.save(updatedRoom);
    }

    @org.springframework.transaction.annotation.Transactional
    public boolean deleteRoom(String id) {
        roomRepository.lockForApproval(id).orElseThrow(this::missingRoom);

        if (bookingRepository.existsByRoomId(id))
            throw new IllegalArgumentException("This room has booking history and must remain in the catalogue.");
        roomRepository.deleteById(id);
        return true;
    }

    public List<Room> getAllRooms() {
        return roomRepository.findAll();
    }

    public List<RoomBookingResponse> getUpcomingBookings(String roomId) {

        if (!roomRepository.existsById(roomId)) {
            throw missingRoom();
        }

        LocalDate today = LocalDate.now(BookingSlot.CAMPUS);
        LocalTime now = LocalTime.now(BookingSlot.CAMPUS);

        List<Booking> bookings =
                bookingRepository
                        .findByRoomIdAndStatusAndDateGreaterThanEqualOrderByDateAscStartTimeAsc(
                                roomId,
                                BookingStatus.APPROVED,
                                today.toString()
                        );

        return bookings.stream()
                .filter(booking -> {
                    LocalDate bookingDate = LocalDate.parse(booking.getDate());
                    LocalTime bookingStart = LocalTime.parse(booking.getStartTime());

                    return bookingDate.isAfter(today)
                            || (bookingDate.isEqual(today) && bookingStart.isAfter(now));
                })
                .map(booking -> new RoomBookingResponse(
                        booking.getId(),
                        booking.getDate(),
                        booking.getStartTime(),
                        booking.getEndTime(),
                        booking.getPurpose(),
                        booking.getClubName()
                ))
                .toList();
    }

    private void validateRoom(Room room) {
        if (room.getName() == null || room.getName().isBlank() || room.getBuilding() == null
                || room.getBuilding().isBlank() || room.getCapacity() < 1)
            throw new IllegalArgumentException("Enter a room name, building and positive capacity.");
    }

    public List<Room> available(String date, String start, String end, int attendees) {
        BookingSlot slot = BookingSlot.parse(date, start, end, attendees);
        var occupied = bookingRepository.byDateAndStatus(date, BookingStatus.APPROVED).stream()
                .filter(b -> slot.start().isBefore(LocalTime.parse(b.getEndTime()))
                        && slot.end().isAfter(LocalTime.parse(b.getStartTime())))
                .map(Booking::getRoomId).collect(java.util.stream.Collectors.toSet());
        return roomRepository.findAll().stream()
                .filter(room -> room.getCapacity() >= attendees && !occupied.contains(room.getId()))
                .sorted(java.util.Comparator.comparingInt(Room::getCapacity).thenComparing(Room::getName))
                .toList();
    }
}
