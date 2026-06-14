import apiClient from '../client';
import { API_CONFIG } from '@/config/api.config';
import { Meeting, MeetingSummary, CreateMeetingRequest, CheckInRequest } from '@/types';

export const meetingService = {
  /**
   * Start a new meeting
   */
  create: async (data: CreateMeetingRequest): Promise<Meeting> => {
    const response = await apiClient.post<Meeting>(API_CONFIG.ENDPOINTS.MEETINGS, data);
    return response.data;
  },

  /**
   * Get all meetings for a user
   */
  getByUserId: async (userId: number): Promise<MeetingSummary[]> => {
    const response = await apiClient.get<MeetingSummary[]>(API_CONFIG.ENDPOINTS.MEETINGS, {
      params: { userId },
    });
    return response.data;
  },

  /**
   * Get meeting by ID with full details
   */
  getById: async (id: number): Promise<Meeting> => {
    const response = await apiClient.get<Meeting>(API_CONFIG.ENDPOINTS.MEETING_BY_ID(id));
    return response.data;
  },

  /**
   * Record an attention check-in
   */
  checkIn: async (meetingId: number, data: CheckInRequest): Promise<Meeting> => {
    const response = await apiClient.post<Meeting>(
      API_CONFIG.ENDPOINTS.MEETING_CHECKINS(meetingId),
      data
    );
    return response.data;
  },

  /**
   * End a meeting and generate insights
   */
  end: async (id: number): Promise<Meeting> => {
    const response = await apiClient.post<Meeting>(API_CONFIG.ENDPOINTS.MEETING_END(id));
    return response.data;
  },

  /**
   * Manually trigger a check-in prompt (for testing)
   */
  triggerCheckInPrompt: async (id: number): Promise<void> => {
    await apiClient.post(API_CONFIG.ENDPOINTS.MEETING_CHECKIN_PROMPT(id));
  },
};
