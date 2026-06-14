package com.meetingmosaic.repository;

import com.meetingmosaic.model.Meeting;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MeetingRepository extends JpaRepository<Meeting, Long> {
    List<Meeting> findByUserIdOrderByStartedAtDesc(Long userId);
}
