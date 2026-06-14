import { useParams } from 'react-router-dom';
import { useMeeting } from '@/hooks';
import { AttentionLevel } from '@/types';

const ATTENTION_LEVELS: { value: AttentionLevel; label: string }[] = [
  { value: 'VERY_LOW', label: 'Very Low' },
  { value: 'LOW', label: 'Low' },
  { value: 'MEDIUM', label: 'Medium' },
  { value: 'HIGH', label: 'High' },
  { value: 'VERY_HIGH', label: 'Very High' },
];

export default function MeetingPage() {
  const { id } = useParams<{ id: string }>();
  const meetingId = id ? parseInt(id, 10) : null;

  const {
    meeting,
    loading,
    error,
    checkInPrompt,
    checkIn,
    endMeeting,
    dismissPrompt,
  } = useMeeting(meetingId);

  const handleCheckIn = async (level: AttentionLevel) => {
    try {
      await checkIn({ level });
    } catch (err) {
      console.error('Check-in failed:', err);
    }
  };

  const handleEndMeeting = async () => {
    try {
      await endMeeting();
    } catch (err) {
      console.error('Failed to end meeting:', err);
    }
  };

  if (loading) return <div>Loading...</div>;
  if (error) return <div>Error: {error}</div>;
  if (!meeting) return <div>Meeting not found</div>;

  return (
    <div>
      <h1>{meeting.title}</h1>
      <p>Status: {meeting.status}</p>
      <p>Started: {new Date(meeting.startTime).toLocaleString()}</p>
      {meeting.endTime && <p>Ended: {new Date(meeting.endTime).toLocaleString()}</p>}
      {meeting.avgAttention && <p>Average Focus: {meeting.avgAttention}%</p>}

      {/* Check-in Prompt Modal */}
      {checkInPrompt && (
        <div className="modal">
          <h2>How focused are you right now?</h2>
          <p>{checkInPrompt.message}</p>
          <div>
            {ATTENTION_LEVELS.map(({ value, label }) => (
              <button key={value} onClick={() => handleCheckIn(value)}>
                {label}
              </button>
            ))}
          </div>
          <button onClick={dismissPrompt}>Dismiss</button>
        </div>
      )}

      {/* End Meeting Button */}
      {meeting.status === 'ACTIVE' && (
        <button onClick={handleEndMeeting}>End Meeting</button>
      )}

      {/* Attention Samples */}
      {meeting.samples.length > 0 && (
        <div>
          <h2>Check-ins</h2>
          <ul>
            {meeting.samples.map((sample) => (
              <li key={sample.id}>
                {sample.level} - {new Date(sample.recordedAt).toLocaleTimeString()}
                {sample.note && <span> ({sample.note})</span>}
              </li>
            ))}
          </ul>
        </div>
      )}

      {/* Insights (after meeting ends) */}
      {meeting.insights.length > 0 && (
        <div>
          <h2>Insights</h2>
          <ul>
            {meeting.insights.map((insight) => (
              <li key={insight.id}>
                <strong>{insight.title}</strong>
                <p>{insight.description}</p>
              </li>
            ))}
          </ul>
        </div>
      )}
    </div>
  );
}
