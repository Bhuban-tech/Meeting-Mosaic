import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useUser, useMeetings } from '@/hooks';

// TODO: Replace with actual user ID from auth
const CURRENT_USER_ID = 1;

export default function HomePage() {
  const navigate = useNavigate();
  const { user, stats, loading: userLoading } = useUser(CURRENT_USER_ID);
  const { meetings, loading: meetingsLoading, createMeeting } = useMeetings(CURRENT_USER_ID);
  const [newMeetingTitle, setNewMeetingTitle] = useState('');
  const [creating, setCreating] = useState(false);

  const handleStartMeeting = async () => {
    if (!newMeetingTitle.trim()) return;

    setCreating(true);
    try {
      const meeting = await createMeeting(newMeetingTitle);
      navigate(`/meeting/${meeting.id}`);
    } catch (error) {
      console.error('Failed to create meeting:', error);
    } finally {
      setCreating(false);
    }
  };

  if (userLoading || meetingsLoading) {
    return <div>Loading...</div>;
  }

  return (
    <div>
      <h1>Welcome, {user?.name}</h1>

      {/* User Stats */}
      {stats && (
        <div>
          <p>Avg Focus: {stats.avgFocus}%</p>
          <p>Total Meetings: {stats.totalMeetings}</p>
          <p>Total Hours: {stats.totalHours}</p>
        </div>
      )}

      {/* Start New Meeting */}
      <div>
        <input
          type="text"
          placeholder="Meeting title"
          value={newMeetingTitle}
          onChange={(e) => setNewMeetingTitle(e.target.value)}
        />
        <button onClick={handleStartMeeting} disabled={creating}>
          {creating ? 'Starting...' : 'Start New Meeting'}
        </button>
      </div>

      {/* Meeting History */}
      <h2>Recent Meetings</h2>
      <ul>
        {meetings.map((meeting) => (
          <li key={meeting.id} onClick={() => navigate(`/meeting/${meeting.id}`)}>
            <strong>{meeting.title}</strong>
            <span> - {meeting.status}</span>
            {meeting.avgAttention && <span> ({meeting.avgAttention}% focus)</span>}
          </li>
        ))}
      </ul>
    </div>
  );
}
