package com.clubbook.backend;

import com.clubbook.backend.repository.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import java.util.List;

@Configuration
@Profile("demo")
public class DemoData {
    @Bean
    CommandLineRunner seedDemo(org.springframework.jdbc.core.JdbcTemplate db, UserRepository users, RoomRepository rooms, PasswordEncoder encoder,
            @Value("${DEMO_ADMIN_PASSWORD}") String admin, @Value("${DEMO_CLUB_PASSWORD}") String club) {
        return args -> {
            if (users.findByEmail("admin@clubbook.local").isEmpty())
                users.save(new User("admin@clubbook.local", encoder.encode(admin), UserRole.ADMIN, null));
            if (users.findByEmail("campusclub@lnmiit.in").isEmpty())
                users.save(new User("campusclub@lnmiit.in", encoder.encode(club), UserRole.CLUB, "Campus Club"));
            for (String name : db.queryForList("select name from lnmiit_directory where kind='Club or group'", String.class)) {
                String key = name.replaceAll("[^A-Za-z0-9]", "");
                if (users.findByClubNameIgnoreCase(name).isEmpty())
                    users.save(new User(key.toLowerCase(java.util.Locale.ROOT) + "@lnmiit.in", encoder.encode(key + "1234"), UserRole.CLUB, name));
            }
            if (rooms.count() == 0) rooms.saveAll(List.of(
                new Room("studio-01","Seminar Studio","Activity Centre",24),
                new Room("lab-02","Computing Lab","Academic Block",48),
                new Room("lh-01","Lecture Hall 1","Lecture Complex",120),
                new Room("aud-01","Main Auditorium","Campus Centre",300)));
        };
    }
}


