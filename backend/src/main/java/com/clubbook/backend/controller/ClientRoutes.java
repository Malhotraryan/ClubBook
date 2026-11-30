package com.clubbook.backend.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class ClientRoutes {
    @GetMapping({"/directory", "/rooms", "/rooms/{id}", "/login", "/events", "/book", "/dashboard", "/create-event", "/admin", "/admin/{page}"})
    String client() { return "forward:/index.html"; }
}
