package com.meetingmosaic.repository;

import com.meetingmosaic.model.AttentionSample;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AttentionSampleRepository extends JpaRepository<AttentionSample, Long> {
    List<AttentionSample> findByMeetingIdOrderByCheckedInAtAsc(Long meetingId);
}
