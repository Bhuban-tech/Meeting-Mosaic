package com.meetingmosaic.dto;

import com.meetingmosaic.model.MeetingInsight;

public class MeetingInsightResponse {

    private String icon;
    private String title;
    private String subtitle;

    public MeetingInsightResponse(MeetingInsight insight) {
        this.icon = insight.getIcon();
        this.title = insight.getTitle();
        this.subtitle = insight.getSubtitle();
    }

    public String getIcon() {
        return icon;
    }

    public String getTitle() {
        return title;
    }

    public String getSubtitle() {
        return subtitle;
    }
}
