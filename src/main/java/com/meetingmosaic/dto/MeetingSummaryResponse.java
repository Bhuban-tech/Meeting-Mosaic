package com.meetingmosaic.dto;

import com.meetingmosaic.model.Meeting;
import com.meetingmosaic.model.MeetingStatus;

import java.time.LocalDateTime;

/**
 * Lightweight meeting representation for list views (home /
 * history screens) - omits samples and insights for a smaller
 * payload.
 */
public class MeetingSummaryResponse {

    private Long id;
    private String title;
    private LocalDateTime startedAt;
    private LocalDateTime endedAt;
    private MeetingStatus status;
    private Double attentionScore;

    public MeetingSummaryResponse(Meeting meeting) {
        this.id = meeting.getId();
        this.title = meeting.getTitle();
        this.startedAt = meeting.getStartedAt();
        this.endedAt = meeting.getEndedAt();
        this.status = meeting.getStatus();
        this.attentionScore = meeting.getAttentionScore();
    }

    public Long getId() {
        return id;
    }

    public String getTitle() {
        return title;
    }

    public LocalDateTime getStartedAt() {
        return startedAt;
    }

    public LocalDateTime getEndedAt() {
        return endedAt;
    }

    public MeetingStatus getStatus() {
        return status;
    }

    public Double getAttentionScore() {
        return attentionScore;
    }
}
