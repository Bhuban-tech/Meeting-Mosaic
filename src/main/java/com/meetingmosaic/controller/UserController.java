package com.meetingmosaic.controller;

import com.meetingmosaic.dto.UserStatsResponse;
import com.meetingmosaic.model.AppUser;
import com.meetingmosaic.service.UserService;
import jakarta.validation.constraints.NotBlank;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/users")
@CrossOrigin(origins = "*")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @PostMapping
    public ResponseEntity<AppUser> createUser(@RequestBody CreateUserRequest request) {
        AppUser user = userService.createUser(request.name, request.email);
        return ResponseEntity.ok(user);
    }

    @GetMapping("/{id}")
    public ResponseEntity<AppUser> getUser(@PathVariable Long id) {
        return ResponseEntity.ok(userService.getUser(id));
    }

    /** Stats for the home screen: AVG FOCUS / MEETINGS / HOURS. */
    @GetMapping("/{id}/stats")
    public ResponseEntity<UserStatsResponse> getStats(@PathVariable Long id) {
        return ResponseEntity.ok(userService.getStats(id));
    }

    public static class CreateUserRequest {
        @NotBlank
        public String name;

        @NotBlank
        public String email;
    }
}
