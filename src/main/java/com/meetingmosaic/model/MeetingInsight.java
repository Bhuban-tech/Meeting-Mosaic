package com.meetingmosaic.model;

import jakarta.persistence.*;

/**
 * A derived, human-readable insight shown on the meeting recap
 * screen, e.g. "Most distracted at 2:30 PM - Thinking about pizza".
 */
@Entity
@Table(name = "meeting_insights")
public class MeetingInsight {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "meeting_id", nullable = false)
    private Meeting meeting;

    /**
     * Emoji or icon key, e.g. "🔔" or "🎯".
     */
    @Column(nullable = false)
    private String icon;

    @Column(nullable = false)
    private String title;

    private String subtitle;

    public MeetingInsight() {
    }

    public MeetingInsight(String icon, String title, String subtitle) {
        this.icon = icon;
        this.title = title;
        this.subtitle = subtitle;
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

    public String getIcon() {
        return icon;
    }

    public void setIcon(String icon) {
        this.icon = icon;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getSubtitle() {
        return subtitle;
    }

    public void setSubtitle(String subtitle) {
        this.subtitle = subtitle;
    }
}
