package com.meetingmosaic.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * A tracked meeting session. Holds attention check-in samples
 * and derived insights once the meeting has ended.
 */
@Entity
@Table(name = "meetings")
public class Meeting {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private AppUser user;

    @Column(nullable = false)
    private String title;

    @Column(nullable = false)
    private LocalDateTime startedAt;

    private LocalDateTime endedAt;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private MeetingStatus status = MeetingStatus.ACTIVE;

    /**
     * Overall attention score, 0-100. Recomputed whenever a new
     * check-in is recorded.
     */
    private Double attentionScore = 0.0;

    @OneToMany(mappedBy = "meeting", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("checkedInAt ASC")
    private List<AttentionSample> samples = new ArrayList<>();

    @OneToMany(mappedBy = "meeting", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("id ASC")
    private List<MeetingInsight> insights = new ArrayList<>();

    public Meeting() {
    }

    public Meeting(String title, AppUser user) {
        this.title = title;
        this.user = user;
        this.startedAt = LocalDateTime.now();
        this.status = MeetingStatus.ACTIVE;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public AppUser getUser() {
        return user;
    }

    public void setUser(AppUser user) {
        this.user = user;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public LocalDateTime getStartedAt() {
        return startedAt;
    }

    public void setStartedAt(LocalDateTime startedAt) {
        this.startedAt = startedAt;
    }

    public LocalDateTime getEndedAt() {
        return endedAt;
    }

    public void setEndedAt(LocalDateTime endedAt) {
        this.endedAt = endedAt;
    }

    public MeetingStatus getStatus() {
        return status;
    }

    public void setStatus(MeetingStatus status) {
        this.status = status;
    }

    public Double getAttentionScore() {
        return attentionScore;
    }

    public void setAttentionScore(Double attentionScore) {
        this.attentionScore = attentionScore;
    }

    public List<AttentionSample> getSamples() {
        return samples;
    }

    public void setSamples(List<AttentionSample> samples) {
        this.samples = samples;
    }

    public List<MeetingInsight> getInsights() {
        return insights;
    }

    public void setInsights(List<MeetingInsight> insights) {
        this.insights = insights;
    }

    public void addSample(AttentionSample sample) {
        sample.setMeeting(this);
        this.samples.add(sample);
    }

    public void addInsight(MeetingInsight insight) {
        insight.setMeeting(this);
        this.insights.add(insight);
    }
}
