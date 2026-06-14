import apiClient from '../client';
import { API_CONFIG } from '@/config/api.config';
import { User, CreateUserRequest, UserStats } from '@/types';

export const userService = {
  /**
   * Create a new user
   */
  create: async (data: CreateUserRequest): Promise<User> => {
    const response = await apiClient.post<User>(API_CONFIG.ENDPOINTS.USERS, data);
    return response.data;
  },

  /**
   * Get user by ID
   */
  getById: async (id: number): Promise<User> => {
    const response = await apiClient.get<User>(API_CONFIG.ENDPOINTS.USER_BY_ID(id));
    return response.data;
  },

  /**
   * Get user stats (AVG FOCUS / MEETINGS / HOURS)
   */
  getStats: async (id: number): Promise<UserStats> => {
    const response = await apiClient.get<UserStats>(API_CONFIG.ENDPOINTS.USER_STATS(id));
    return response.data;
  },
};
