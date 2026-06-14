import { useState, useEffect, useCallback } from 'react';
import { meetingService } from '@/api';
import { MeetingSummary, CreateMeetingRequest } from '@/types';

export function useMeetings(userId: number | null) {
  const [meetings, setMeetings] = useState<MeetingSummary[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchMeetings = useCallback(async () => {
    if (!userId) return;

    setLoading(true);
    setError(null);

    try {
      const data = await meetingService.getByUserId(userId);
      setMeetings(data);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to fetch meetings');
    } finally {
      setLoading(false);
    }
  }, [userId]);

  const createMeeting = useCallback(
    async (title: string) => {
      if (!userId) throw new Error('User ID required');

      const request: CreateMeetingRequest = { title, userId };
      const meeting = await meetingService.create(request);
      await fetchMeetings(); // Refresh list
      return meeting;
    },
    [userId, fetchMeetings]
  );

  useEffect(() => {
    fetchMeetings();
  }, [fetchMeetings]);

  return { meetings, loading, error, refetch: fetchMeetings, createMeeting };
}
