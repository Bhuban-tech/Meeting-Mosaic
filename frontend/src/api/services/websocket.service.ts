import { Client, IMessage } from '@stomp/stompjs';
import SockJS from 'sockjs-client';
import { API_CONFIG } from '@/config/api.config';
import { CheckInPromptNotification, Meeting } from '@/types';

type MessageHandler<T> = (data: T) => void;

class WebSocketService {
  private client: Client | null = null;
  private subscriptions: Map<string, { unsubscribe: () => void }> = new Map();

  /**
   * Connect to WebSocket server
   */
  connect(): Promise<void> {
    return new Promise((resolve, reject) => {
      this.client = new Client({
        webSocketFactory: () => new SockJS(API_CONFIG.WEBSOCKET.URL),
        reconnectDelay: 5000,
        heartbeatIncoming: 4000,
        heartbeatOutgoing: 4000,
        onConnect: () => {
          console.log('WebSocket connected');
          resolve();
        },
        onStompError: (frame) => {
          console.error('WebSocket error:', frame);
          reject(new Error(frame.headers['message']));
        },
      });

      this.client.activate();
    });
  }

  /**
   * Disconnect from WebSocket server
   */
  disconnect(): void {
    if (this.client) {
      this.subscriptions.forEach((sub) => sub.unsubscribe());
      this.subscriptions.clear();
      this.client.deactivate();
      this.client = null;
    }
  }

  /**
   * Subscribe to check-in prompts for a meeting
   */
  subscribeToCheckInPrompts(
    meetingId: number,
    handler: MessageHandler<CheckInPromptNotification>
  ): void {
    const topic = API_CONFIG.WEBSOCKET.TOPICS.MEETING_CHECKIN(meetingId);
    this.subscribe(topic, handler);
  }

  /**
   * Subscribe to meeting updates
   */
  subscribeToMeetingUpdates(meetingId: number, handler: MessageHandler<Meeting>): void {
    const topic = API_CONFIG.WEBSOCKET.TOPICS.MEETING_UPDATES(meetingId);
    this.subscribe(topic, handler);
  }

  /**
   * Unsubscribe from a topic
   */
  unsubscribe(topic: string): void {
    const subscription = this.subscriptions.get(topic);
    if (subscription) {
      subscription.unsubscribe();
      this.subscriptions.delete(topic);
    }
  }

  /**
   * Generic subscribe method
   */
  private subscribe<T>(topic: string, handler: MessageHandler<T>): void {
    if (!this.client || !this.client.connected) {
      console.error('WebSocket not connected');
      return;
    }

    const subscription = this.client.subscribe(topic, (message: IMessage) => {
      try {
        const data = JSON.parse(message.body) as T;
        handler(data);
      } catch (error) {
        console.error('Error parsing WebSocket message:', error);
      }
    });

    this.subscriptions.set(topic, subscription);
  }
}

export const websocketService = new WebSocketService();
