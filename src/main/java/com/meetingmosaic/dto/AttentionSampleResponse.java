package com.meetingmosaic.dto;

import com.meetingmosaic.model.AttentionLevel;
import com.meetingmosaic.model.AttentionSample;

import java.time.LocalDateTime;

public class AttentionSampleResponse {

    private Long id;
    private AttentionLevel level;
    private LocalDateTime checkedInAt;
    private String note;
    private double value;

    public AttentionSampleResponse(AttentionSample sample) {
        this.id = sample.getId();
        this.level = sample.getLevel();
        this.checkedInAt = sample.getCheckedInAt();
        this.note = sample.getNote();
        this.value = sample.getValue();
    }

    public Long getId() {
        return id;
    }

    public AttentionLevel getLevel() {
        return level;
    }

    public LocalDateTime getCheckedInAt() {
        return checkedInAt;
    }

    public String getNote() {
        return note;
    }

    public double getValue() {
        return value;
    }
}
