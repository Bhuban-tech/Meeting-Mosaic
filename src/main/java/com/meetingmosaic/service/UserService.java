package com.meetingmosaic.service;

import com.meetingmosaic.dto.UserStatsResponse;
import com.meetingmosaic.model.AppUser;
import com.meetingmosaic.model.Meeting;
import com.meetingmosaic.model.MeetingStatus;
import com.meetingmosaic.repository.AppUserRepository;
import com.meetingmosaic.repository.MeetingRepository;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.List;

@Service
public class UserService {

    private final AppUserRepository userRepository;
    private final MeetingRepository meetingRepository;

    public UserService(AppUserRepository userRepository, MeetingRepository meetingRepository) {
        this.userRepository = userRepository;
        this.meetingRepository = meetingRepository;
    }

    public AppUser getUser(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found: " + id));
    }

    public AppUser createUser(String name, String email) {
        return userRepository.save(new AppUser(name, email));
    }

    /**
     * Computes dashboard stats: average attention score across ended
     * meetings, total meeting count, and total tracked hours.
     */
    public UserStatsResponse getStats(Long userId) {
        List<Meeting> meetings = meetingRepository.findByUserIdOrderByStartedAtDesc(userId);

        List<Meeting> ended = meetings.stream()
                .filter(m -> m.getStatus() == MeetingStatus.ENDED)
                .toList();

        double avgFocus = ended.stream()
                .mapToDouble(Meeting::getAttentionScore)
                .average()
                .orElse(0.0);

        double totalHours = ended.stream()
                .mapToLong(m -> Duration.between(m.getStartedAt(), m.getEndedAt()).toMinutes())
                .sum() / 60.0;

        return new UserStatsResponse(
                Math.round(avgFocus * 10) / 10.0,
                meetings.size(),
                Math.round(totalHours * 10) / 10.0
        );
    }
}
