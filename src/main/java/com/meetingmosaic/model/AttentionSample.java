package com.meetingmosaic.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

/**
 * A single attention check-in captured during a meeting, e.g.
 * "Fully Focused" at 14:32, optionally with a free-text note
 * about what distracted the user.
 */
@Entity
@Table(name = "attention_samples")
public class AttentionSample {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "meeting_id", nullable = false)
    private Meeting meeting;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AttentionLevel level;

    @Column(nullable = false)
    private LocalDateTime checkedInAt;

    /**
     * Optional free-text note, e.g. "Thinking about pizza".
     */
    @Column(length = 500)
    private String note;

    public AttentionSample() {
    }

    public AttentionSample(AttentionLevel level, LocalDateTime checkedInAt, String note) {
        this.level = level;
        this.checkedInAt = checkedInAt;
        this.note = note;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Meeting getMeeting() {
        return meeting;
    }

    public void setMeeting(Meeting meeting) {
        this.meeting = meeting;
    }

    public AttentionLevel getLevel() {
        return level;
    }

    public void setLevel(AttentionLevel level) {
        this.level = level;
    }

    public LocalDateTime getCheckedInAt() {
        return checkedInAt;
    }

    public void setCheckedInAt(LocalDateTime checkedInAt) {
        this.checkedInAt = checkedInAt;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }

    /**
     * Numeric value (0-1) used for chart rendering on the client.
     */
    @Transient
    public double getValue() {
        return switch (level) {
            case FOCUSED -> 0.9;
            case DISTRACTED -> 0.5;
            case LOST -> 0.2;
        };
    }
}
