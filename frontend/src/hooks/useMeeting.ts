import { useState, useEffect, useCallback } from 'react';
import { meetingService, websocketService } from '@/api';
import { Meeting, CheckInRequest, CheckInPromptNotification } from '@/types';
import { API_CONFIG } from '@/config/api.config';

export function useMeeting(meetingId: number | null) {
  const [meeting, setMeeting] = useState<Meeting | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [checkInPrompt, setCheckInPrompt] = useState<CheckInPromptNotification | null>(null);

  const fetchMeeting = useCallback(async () => {
    if (!meetingId) return;

    setLoading(true);
    setError(null);

    try {
      const data = await meetingService.getById(meetingId);
      setMeeting(data);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to fetch meeting');
    } finally {
      setLoading(false);
    }
  }, [meetingId]);

  const checkIn = useCallback(
    async (data: CheckInRequest) => {
      if (!meetingId) throw new Error('Meeting ID required');

      const updatedMeeting = await meetingService.checkIn(meetingId, data);
      setMeeting(updatedMeeting);
      setCheckInPrompt(null); // Clear prompt after check-in
      return updatedMeeting;
    },
    [meetingId]
  );

  const endMeeting = useCallback(async () => {
    if (!meetingId) throw new Error('Meeting ID required');

    const updatedMeeting = await meetingService.end(meetingId);
    setMeeting(updatedMeeting);
    return updatedMeeting;
  }, [meetingId]);

  // Setup WebSocket subscriptions
  useEffect(() => {
    if (!meetingId) return;

    const setupWebSocket = async () => {
      try {
        await websocketService.connect();

        // Subscribe to check-in prompts
        websocketService.subscribeToCheckInPrompts(meetingId, (prompt) => {
          setCheckInPrompt(prompt);
        });

        // Subscribe to meeting updates
        websocketService.subscribeToMeetingUpdates(meetingId, (updatedMeeting) => {
          setMeeting(updatedMeeting);
        });
      } catch (err) {
        console.error('WebSocket connection failed:', err);
      }
    };

    setupWebSocket();

    return () => {
      websocketService.unsubscribe(API_CONFIG.WEBSOCKET.TOPICS.MEETING_CHECKIN(meetingId));
      websocketService.unsubscribe(API_CONFIG.WEBSOCKET.TOPICS.MEETING_UPDATES(meetingId));
    };
  }, [meetingId]);

  useEffect(() => {
    fetchMeeting();
  }, [fetchMeeting]);

  return {
    meeting,
    loading,
    error,
    checkInPrompt,
    refetch: fetchMeeting,
    checkIn,
    endMeeting,
    dismissPrompt: () => setCheckInPrompt(null),
  };
}
