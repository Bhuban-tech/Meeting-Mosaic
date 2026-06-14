package com.meetingmosaic.service;

import com.meetingmosaic.dto.CheckInRequest;
import com.meetingmosaic.dto.MeetingResponse;
import com.meetingmosaic.model.*;
import com.meetingmosaic.repository.AppUserRepository;
import com.meetingmosaic.repository.MeetingRepository;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Comparator;
import java.util.List;

@Service
@Transactional
public class MeetingService {

    private final MeetingRepository meetingRepository;
    private final AppUserRepository userRepository;
    private final SimpMessagingTemplate messagingTemplate;

    public MeetingService(MeetingRepository meetingRepository,
                           AppUserRepository userRepository,
                           SimpMessagingTemplate messagingTemplate) {
        this.meetingRepository = meetingRepository;
        this.userRepository = userRepository;
        this.messagingTemplate = messagingTemplate;
    }

    /** Starts a new meeting for the given user. */
    public Meeting startMeeting(String title, Long userId) {
        AppUser user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found: " + userId));

        Meeting meeting = new Meeting(title, user);
        return meetingRepository.save(meeting);
    }

    public Meeting getMeeting(Long id) {
        return meetingRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Meeting not found: " + id));
    }

    public List<Meeting> getMeetingsForUser(Long userId) {
        return meetingRepository.findByUserIdOrderByStartedAtDesc(userId);
    }

    public List<Meeting> getAllMeetings() {
        return meetingRepository.findAll();
    }

    /**
     * Records an attention check-in for an active meeting and
     * recalculates the running attention score.
     */
    public Meeting recordCheckIn(Long meetingId, CheckInRequest request) {
        Meeting meeting = getMeeting(meetingId);

        AttentionSample sample = new AttentionSample(
                request.getLevel(),
                LocalDateTime.now(),
                request.getNote()
        );
        meeting.addSample(sample);

        recalculateScore(meeting);
        Meeting saved = meetingRepository.save(meeting);

        messagingTemplate.convertAndSend(
                "/topic/meetings/" + meetingId + "/updates",
                new MeetingResponse(saved)
        );

        return saved;
    }

    /**
     * Ends a meeting: stamps the end time, finalizes the score,
     * and generates recap insights.
     */
    public Meeting endMeeting(Long meetingId) {
        Meeting meeting = getMeeting(meetingId);

        if (meeting.getStatus() == MeetingStatus.ENDED) {
            return meeting;
        }

        meeting.setEndedAt(LocalDateTime.now());
        meeting.setStatus(MeetingStatus.ENDED);
        recalculateScore(meeting);
        generateInsights(meeting);

        Meeting saved = meetingRepository.save(meeting);

        messagingTemplate.convertAndSend(
                "/topic/meetings/" + meetingId + "/updates",
                new MeetingResponse(saved)
        );

        return saved;
    }

    /** Recomputes the 0-100 attention score from recorded samples. */
    private void recalculateScore(Meeting meeting) {
        List<AttentionSample> samples = meeting.getSamples();
        if (samples.isEmpty()) {
            meeting.setAttentionScore(0.0);
            return;
        }

        double total = samples.stream()
                .mapToDouble(AttentionSample::getValue)
                .sum();

        double score = (total / samples.size()) * 100;
        meeting.setAttentionScore(Math.round(score * 10) / 10.0);
    }

    /**
     * Builds simple human-readable insights from the recorded
     * check-ins, e.g. the most-distracted moment and the longest
     * focused streak.
     */
    private void generateInsights(Meeting meeting) {
        meeting.getInsights().clear();

        List<AttentionSample> samples = meeting.getSamples();
        if (samples.isEmpty()) {
            return;
        }

        DateTimeFormatter timeFmt = DateTimeFormatter.ofPattern("h:mm a");

        // Most distracted / lost moment (prefer one with a note).
        samples.stream()
                .filter(s -> s.getLevel() != AttentionLevel.FOCUSED)
                .max(Comparator.comparingDouble(s -> s.getNote() != null ? 1 : 0))
                .ifPresent(worst -> {
                    String title = "Most distracted at " + worst.getCheckedInAt().format(timeFmt);
                    String subtitle = (worst.getNote() != null && !worst.getNote().isBlank())
                            ? "\"" + worst.getNote() + "\""
                            : null;
                    meeting.addInsight(new MeetingInsight("🔔", title, subtitle));
                });

        // Longest consecutive run of FOCUSED check-ins.
        int bestStreak = 0;
        int currentStreak = 0;
        AttentionSample streakStart = null;
        AttentionSample bestStreakStart = null;
        int bestStreakLen = 0;

        for (AttentionSample sample : samples) {
            if (sample.getLevel() == AttentionLevel.FOCUSED) {
                if (currentStreak == 0) {
                    streakStart = sample;
                }
                currentStreak++;
                if (currentStreak > bestStreak) {
                    bestStreak = currentStreak;
                    bestStreakStart = streakStart;
                    bestStreakLen = currentStreak;
                }
            } else {
                currentStreak = 0;
            }
        }

        if (bestStreakStart != null && bestStreakLen > 1) {
            String title = "Peak focus streak";
            String subtitle = bestStreakLen + " consecutive focused check-ins starting "
                    + bestStreakStart.getCheckedInAt().format(timeFmt);
            meeting.addInsight(new MeetingInsight("🎯", title, subtitle));
        }

        // Overall summary insight.
        long focusedCount = samples.stream()
                .filter(s -> s.getLevel() == AttentionLevel.FOCUSED)
                .count();
        String summaryTitle = focusedCount + " of " + samples.size() + " check-ins were focused";
        meeting.addInsight(new MeetingInsight("📊", summaryTitle, null));
    }

    /** Duration of a meeting in minutes (uses now() if still active). */
    public long durationMinutes(Meeting meeting) {
        LocalDateTime end = meeting.getEndedAt() != null ? meeting.getEndedAt() : LocalDateTime.now();
        return Duration.between(meeting.getStartedAt(), end).toMinutes();
    }
}
