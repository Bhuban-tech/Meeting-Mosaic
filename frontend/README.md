# Meeting Mosaic Frontend

## Setup

```bash
cd frontend
npm install
npm run dev
```

## Folder Structure

```
src/
├── api/                 # API layer
│   ├── services/        # API service modules
│   ├── client.ts        # Axios instance
│   └── index.ts         # Exports
├── config/              # Configuration
├── hooks/               # React hooks
├── pages/               # Page components
├── types/               # TypeScript types
└── utils/               # Utility functions
```

## API Integration

All API calls go through the services in `src/api/services/`. Use the custom hooks for data fetching:

- `useUser(userId)` - User data and stats
- `useMeetings(userId)` - List of meetings
- `useMeeting(meetingId)` - Single meeting with WebSocket
