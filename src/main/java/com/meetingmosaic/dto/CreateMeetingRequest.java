package com.meetingmosaic.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

/**
 * Request body for starting a new meeting.
 */
public class CreateMeetingRequest {

    @NotBlank
    private String title;

    @NotNull
    private Long userId;

    public CreateMeetingRequest() {
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }
}
