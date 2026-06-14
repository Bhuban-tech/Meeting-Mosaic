# Meeting Mosaic — Spring Boot Backend

REST + WebSocket API for the Meeting Mosaic meeting-attention-tracker app.

## Run

```bash
mvn spring-boot:run
```

Runs on `http://localhost:8080`. Uses an in-memory H2 database
(console at `/h2-console`, JDBC URL `jdbc:h2:mem:meetingmosaic`).

## REST API

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/users` | Create a user `{name, email}` |
| GET | `/api/users/{id}` | Get user |
| GET | `/api/users/{id}/stats` | Home screen stats: avg focus %, meeting count, total hours |
| POST | `/api/meetings` | Start a meeting `{title, userId}` |
| GET | `/api/meetings?userId=` | List meetings for a user (home/history) |
| GET | `/api/meetings/{id}` | Full meeting detail (samples + insights) |
| POST | `/api/meetings/{id}/checkins` | Submit attention check-in `{level: FOCUSED\|DISTRACTED\|LOST, note?}` |
| POST | `/api/meetings/{id}/end` | End meeting, generate recap insights |
| POST | `/api/meetings/{id}/checkins/prompt` | Manually trigger a check-in prompt over WebSocket (for testing) |

## WebSocket (STOMP over SockJS)

Connect to `ws://localhost:8080/ws`.

### Topics

- `/topic/meetings/{meetingId}/checkin` — pushed automatically **every 30
  minutes** while a meeting is `ACTIVE`. Payload:
  ```json
  {
    "meetingId": 1,
    "type": "ATTENTION_CHECK_IN",
    "message": "How focused are you right now?",
    "sentAt": "2026-06-13T10:30:00"
  }
  ```
  The client shows the "How focused are you right now?" popup
  (Fully Focused / Somewhat Distracted / Not Focused at all) on
  receipt of this message.

- `/topic/meetings/{meetingId}/updates` — pushed whenever a check-in
  is recorded or the meeting ends, with the full updated
  `MeetingResponse` (score, samples, insights).

### Example client (JS / stomp.js)

```js
const socket = new SockJS('http://localhost:8080/ws');
const client = Stomp.over(socket);

client.connect({}, () => {
  client.subscribe(`/topic/meetings/${meetingId}/checkin`, (msg) => {
    const prompt = JSON.parse(msg.body);
    showAttentionCheckInDialog(prompt); // green/yellow/red popup
  });

  client.subscribe(`/topic/meetings/${meetingId}/updates`, (msg) => {
    const meeting = JSON.parse(msg.body);
    updateAttentionScore(meeting.attentionScore);
  });
});
```

## Attention scoring

Each check-in level maps to a value used for the running score:

| Level | Value |
|---|---|
| FOCUSED | 0.9 |
| DISTRACTED | 0.5 |
| LOST | 0.2 |

`attentionScore = average(values) * 100`, rounded to 1 decimal.

## Folder structure

```
src/main/java/com/meetingmosaic/
├── MeetingMosaicApplication.java
├── config/
│   └── WebSocketConfig.java       # STOMP/SockJS setup
├── model/
│   ├── AppUser.java
│   ├── Meeting.java
│   ├── AttentionSample.java
│   ├── MeetingInsight.java
│   ├── AttentionLevel.java        # FOCUSED / DISTRACTED / LOST
│   └── MeetingStatus.java         # ACTIVE / ENDED
├── repository/
│   ├── AppUserRepository.java
│   ├── MeetingRepository.java
│   └── AttentionSampleRepository.java
├── service/
│   ├── MeetingService.java        # start/checkin/end, scoring, insights
│   ├── UserService.java           # dashboard stats
│   ├── CheckInScheduler.java       # pushes 30-min check-in prompts via WS
│   └── ResourceNotFoundException.java
├── controller/
│   ├── UserController.java
│   └── MeetingController.java
└── dto/
    ├── CreateMeetingRequest.java
    ├── CheckInRequest.java
    ├── CheckInPromptNotification.java
    ├── MeetingResponse.java
    ├── MeetingSummaryResponse.java
    ├── AttentionSampleResponse.java
    ├── MeetingInsightResponse.java
    └── UserStatsResponse.java
```
