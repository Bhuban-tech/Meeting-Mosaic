package com.meetingmosaic.controller;

import com.meetingmosaic.dto.*;
import com.meetingmosaic.model.Meeting;
import com.meetingmosaic.service.CheckInScheduler;
import com.meetingmosaic.service.MeetingService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

/**
 * REST API backing the Meeting Mosaic mobile app:
 * - Home screen: GET /api/meetings?userId=
 * - Active meeting: POST /api/meetings (start), GET /api/meetings/{id}
 * - Attention check-in popup: POST /api/meetings/{id}/checkins
 * - Recap / results screen: POST /api/meetings/{id}/end, GET /api/meetings/{id}
 *
 * Real-time check-in prompts are pushed over WebSocket/STOMP at
 * /topic/meetings/{id}/checkin (every 30 min while a meeting is
 * ACTIVE) and meeting updates at /topic/meetings/{id}/updates.
 */
@RestController
@RequestMapping("/api/meetings")
@CrossOrigin(origins = "*")
public class MeetingController {

    private final MeetingService meetingService;
    private final CheckInScheduler checkInScheduler;

    public MeetingController(MeetingService meetingService, CheckInScheduler checkInScheduler) {
        this.meetingService = meetingService;
        this.checkInScheduler = checkInScheduler;
    }

    /** Starts a new meeting. Used when the "Start New Meeting" button is tapped. */
    @PostMapping
    public ResponseEntity<MeetingResponse> startMeeting(@Valid @RequestBody CreateMeetingRequest request) {
        Meeting meeting = meetingService.startMeeting(request.getTitle(), request.getUserId());
        return ResponseEntity.ok(new MeetingResponse(meeting));
    }

    /** Returns recent meetings for a user (home / history screens). */
    @GetMapping
    public ResponseEntity<List<MeetingSummaryResponse>> getMeetings(@RequestParam Long userId) {
        List<MeetingSummaryResponse> meetings = meetingService.getMeetingsForUser(userId).stream()
                .map(MeetingSummaryResponse::new)
                .collect(Collectors.toList());
        return ResponseEntity.ok(meetings);
    }

    /** Returns full meeting detail, including samples and insights. */
    @GetMapping("/{id}")
    public ResponseEntity<MeetingResponse> getMeeting(@PathVariable Long id) {
        Meeting meeting = meetingService.getMeeting(id);
        return ResponseEntity.ok(new MeetingResponse(meeting));
    }

    /** Records an attention check-in from the popup dialog. */
    @PostMapping("/{id}/checkins")
    public ResponseEntity<MeetingResponse> checkIn(
            @PathVariable Long id,
            @Valid @RequestBody CheckInRequest request) {
        Meeting meeting = meetingService.recordCheckIn(id, request);
        return ResponseEntity.ok(new MeetingResponse(meeting));
    }

    /** Ends the meeting and generates recap insights. */
    @PostMapping("/{id}/end")
    public ResponseEntity<MeetingResponse> endMeeting(@PathVariable Long id) {
        Meeting meeting = meetingService.endMeeting(id);
        return ResponseEntity.ok(new MeetingResponse(meeting));
    }

    /**
     * Manually triggers a "How focused are you right now?" prompt
     * over WebSocket for this meeting. Useful for testing the
     * 30-minute scheduled prompt without waiting.
     */
    @PostMapping("/{id}/checkins/prompt")
    public ResponseEntity<Void> triggerCheckInPrompt(@PathVariable Long id) {
        checkInScheduler.sendPrompt(id);
        return ResponseEntity.accepted().build();
    }
}
