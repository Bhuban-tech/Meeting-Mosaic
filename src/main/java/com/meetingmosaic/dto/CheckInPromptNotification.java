package com.meetingmosaic.dto;

import java.time.LocalDateTime;

/**
 * Pushed over WebSocket to /topic/meetings/{meetingId}/checkin
 * to trigger the "How focused are you right now?" popup on the
 * client, mirroring the focus/distracted/lost levels.
 */
public class CheckInPromptNotification {

    private Long meetingId;
    private String type = "ATTENTION_CHECK_IN";
    private String message = "How focused are you right now?";
    private LocalDateTime sentAt;

    public CheckInPromptNotification(Long meetingId) {
        this.meetingId = meetingId;
        this.sentAt = LocalDateTime.now();
    }

    public Long getMeetingId() {
        return meetingId;
    }

    public String getType() {
        return type;
    }

    public String getMessage() {
        return message;
    }

    public LocalDateTime getSentAt() {
        return sentAt;
    }
}
