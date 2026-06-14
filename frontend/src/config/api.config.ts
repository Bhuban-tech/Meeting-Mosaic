// API Configuration
export const API_CONFIG = {
  BASE_URL: import.meta.env.VITE_API_URL || 'http://localhost:8080',
  ENDPOINTS: {
    // User endpoints
    USERS: '/api/users',
    USER_BY_ID: (id: number) => `/api/users/${id}`,
    USER_STATS: (id: number) => `/api/users/${id}/stats`,

    // Meeting endpoints
    MEETINGS: '/api/meetings',
    MEETING_BY_ID: (id: number) => `/api/meetings/${id}`,
    MEETING_CHECKINS: (id: number) => `/api/meetings/${id}/checkins`,
    MEETING_END: (id: number) => `/api/meetings/${id}/end`,
    MEETING_CHECKIN_PROMPT: (id: number) => `/api/meetings/${id}/checkins/prompt`,
  },
  WEBSOCKET: {
    URL: import.meta.env.VITE_WS_URL || 'http://localhost:8080/ws',
    TOPICS: {
      MEETING_CHECKIN: (id: number) => `/topic/meetings/${id}/checkin`,
      MEETING_UPDATES: (id: number) => `/topic/meetings/${id}/updates`,
    },
  },
};
