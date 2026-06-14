// User Types
export interface User {
  id: number;
  name: string;
  email: string;
  createdAt: string;
}

export interface CreateUserRequest {
  name: string;
  email: string;
}

export interface UserStats {
  avgFocus: number;
  totalMeetings: number;
  totalHours: number;
}

// Meeting Types
export type MeetingStatus = 'SCHEDULED' | 'ACTIVE' | 'ENDED';
export type AttentionLevel = 'VERY_LOW' | 'LOW' | 'MEDIUM' | 'HIGH' | 'VERY_HIGH';

export interface AttentionSample {
  id: number;
  level: AttentionLevel;
  note: string | null;
  recordedAt: string;
}

export interface MeetingInsight {
  id: number;
  title: string;
  description: string;
  type: string;
}

export interface Meeting {
  id: number;
  title: string;
  status: MeetingStatus;
  startTime: string;
  endTime: string | null;
  avgAttention: number | null;
  samples: AttentionSample[];
  insights: MeetingInsight[];
}

export interface MeetingSummary {
  id: number;
  title: string;
  status: MeetingStatus;
  startTime: string;
  endTime: string | null;
  avgAttention: number | null;
}

export interface CreateMeetingRequest {
  title: string;
  userId: number;
}

export interface CheckInRequest {
  level: AttentionLevel;
  note?: string;
}

// WebSocket Types
export interface CheckInPromptNotification {
  meetingId: number;
  promptTime: string;
  message: string;
}
