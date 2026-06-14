package com.meetingmosaic.dto;

import com.meetingmosaic.model.AttentionLevel;
import jakarta.validation.constraints.NotNull;

/**
 * Request body for the attention check-in popup
 * ("How focused are you right now?").
 */
public class CheckInRequest {

    @NotNull
    private AttentionLevel level;

    /**
     * Optional free-text note describing the distraction.
     */
    private String note;

    public CheckInRequest() {
    }

    public AttentionLevel getLevel() {
        return level;
    }

    public void setLevel(AttentionLevel level) {
        this.level = level;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }
}
