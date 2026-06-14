package com.meetingmosaic.dto;

import com.meetingmosaic.model.Meeting;
import com.meetingmosaic.model.MeetingStatus;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

/**
 * Full meeting representation including samples and insights,
 * used for the "Meeting Recap" / results screen and the active
 * meeting screen.
 */
public class MeetingResponse {

    private Long id;
    private String title;
    private LocalDateTime startedAt;
    private LocalDateTime endedAt;
    private MeetingStatus status;
    private Double attentionScore;
    private List<AttentionSampleResponse> samples;
    private List<MeetingInsightResponse> insights;

    public MeetingResponse(Meeting meeting) {
        this.id = meeting.getId();
        this.title = meeting.getTitle();
        this.startedAt = meeting.getStartedAt();
        this.endedAt = meeting.getEndedAt();
        this.status = meeting.getStatus();
        this.attentionScore = meeting.getAttentionScore();
        this.samples = meeting.getSamples().stream()
                .map(AttentionSampleResponse::new)
                .collect(Collectors.toList());
        this.insights = meeting.getInsights().stream()
                .map(MeetingInsightResponse::new)
                .collect(Collectors.toList());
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

    public List<AttentionSampleResponse> getSamples() {
        return samples;
    }

    public List<MeetingInsightResponse> getInsights() {
        return insights;
    }
}
