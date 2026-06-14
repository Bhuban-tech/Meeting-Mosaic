package com.meetingmosaic.dto;

/**
 * Aggregate stats shown in the home screen stat cards:
 * average focus %, total meeting count, and total hours tracked.
 */
public class UserStatsResponse {

    private double avgFocus;
    private long meetingCount;
    private double totalHours;

    public UserStatsResponse(double avgFocus, long meetingCount, double totalHours) {
        this.avgFocus = avgFocus;
        this.meetingCount = meetingCount;
        this.totalHours = totalHours;
    }

    public double getAvgFocus() {
        return avgFocus;
    }

    public long getMeetingCount() {
        return meetingCount;
    }

    public double getTotalHours() {
        return totalHours;
    }
}
