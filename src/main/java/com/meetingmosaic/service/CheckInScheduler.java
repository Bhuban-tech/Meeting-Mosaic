package com.meetingmosaic.service;

import com.meetingmosaic.dto.CheckInPromptNotification;
import com.meetingmosaic.model.Meeting;
import com.meetingmosaic.model.MeetingStatus;
import com.meetingmosaic.repository.MeetingRepository;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;

/**
 * Periodically pushes "How focused are you right now?" prompts to
 * every ACTIVE meeting over WebSocket, so the client can show the
 * attention check-in popup without polling.
 *
 * Each meeting is prompted roughly every CHECK_IN_INTERVAL after it
 * starts (and at the same interval thereafter), matching the
 * "checked in every few minutes" behavior on the active meeting
 * screen.
 */
@Service
public class CheckInScheduler {

    /** How often each active meeting receives a check-in prompt. */
    private static final Duration CHECK_IN_INTERVAL = Duration.ofMinutes(30);

    /** How often this scheduler scans for due meetings. */
    private static final long SCAN_RATE_MS = 60_000; // 1 minute

    private final MeetingRepository meetingRepository;
    private final SimpMessagingTemplate messagingTemplate;

    public CheckInScheduler(MeetingRepository meetingRepository,
                             SimpMessagingTemplate messagingTemplate) {
        this.meetingRepository = meetingRepository;
        this.messagingTemplate = messagingTemplate;
    }

    @Scheduled(fixedRate = SCAN_RATE_MS)
    public void pushDueCheckIns() {
        List<Meeting> activeMeetings = meetingRepository.findAll().stream()
                .filter(m -> m.getStatus() == MeetingStatus.ACTIVE)
                .toList();

        LocalDateTime now = LocalDateTime.now();

        for (Meeting meeting : activeMeetings) {
            if (isCheckInDue(meeting, now)) {
                sendPrompt(meeting.getId());
            }
        }
    }

    /**
     * A check-in is due if the time since the meeting started (or
     * since the last sample) is a multiple of CHECK_IN_INTERVAL,
     * within one scan tick.
     */
    private boolean isCheckInDue(Meeting meeting, LocalDateTime now) {
        LocalDateTime reference = meeting.getSamples().isEmpty()
                ? meeting.getStartedAt()
                : meeting.getSamples().get(meeting.getSamples().size() - 1).getCheckedInAt();

        long minutesSince = Duration.between(reference, now).toMinutes();
        long intervalMinutes = CHECK_IN_INTERVAL.toMinutes();

        return minutesSince > 0 && minutesSince % intervalMinutes == 0;
    }

    /** Pushes a check-in prompt for a specific meeting immediately. */
    public void sendPrompt(Long meetingId) {
        messagingTemplate.convertAndSend(
                "/topic/meetings/" + meetingId + "/checkin",
                new CheckInPromptNotification(meetingId)
        );
    }
}
