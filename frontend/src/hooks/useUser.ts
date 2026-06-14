import { useState, useEffect, useCallback } from 'react';
import { userService } from '@/api';
import { User, UserStats } from '@/types';

export function useUser(userId: number | null) {
  const [user, setUser] = useState<User | null>(null);
  const [stats, setStats] = useState<UserStats | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchUser = useCallback(async () => {
    if (!userId) return;

    setLoading(true);
    setError(null);

    try {
      const [userData, statsData] = await Promise.all([
        userService.getById(userId),
        userService.getStats(userId),
      ]);
      setUser(userData);
      setStats(statsData);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to fetch user');
    } finally {
      setLoading(false);
    }
  }, [userId]);

  useEffect(() => {
    fetchUser();
  }, [fetchUser]);

  return { user, stats, loading, error, refetch: fetchUser };
}
