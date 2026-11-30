package com.clubbook.backend.controller;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import java.util.*;

@RestController
public class DirectoryController {
    private final JdbcTemplate db;
    public DirectoryController(JdbcTemplate db) { this.db = db; }
    @GetMapping("/api/directory")
    public Map<String, Object> directory() {
        return Map.of("entries", db.queryForList("select name,kind,parent_name,description from lnmiit_directory order by name"),
                      "roles", db.queryForList("select organization,person,role from lnmiit_directory_roles order by organization,person"));
    }
}
