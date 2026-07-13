import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react';
import { api } from '../api/client';
import type { AppNotification } from '../api/types';

interface NotificationsState {
  items: AppNotification[];
  unread: number;
  loading: boolean;
  error: Error | null;
  reload: () => void;
  markRead: (id: number) => Promise<void>;
  markAllRead: () => Promise<void>;
}

const Ctx = createContext<NotificationsState | null>(null);

/** One source of truth, so the sidebar badge and the list can't drift apart. */
export function NotificationsProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<AppNotification[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<Error | null>(null);

  const reload = useCallback(() => {
    setLoading(true);
    api
      .getNotifications()
      .then((list) => {
        setItems(list);
        setError(null);
      })
      .catch((e: unknown) => setError(e instanceof Error ? e : new Error(String(e))))
      .finally(() => setLoading(false));
  }, []);

  useEffect(reload, [reload]);

  const markRead = useCallback(async (id: number) => {
    const updated = await api.markNotificationRead(id);
    setItems((list) => list.map((n) => (n.id === id ? updated : n)));
  }, []);

  const markAllRead = useCallback(async () => {
    await api.markAllNotificationsRead();
    setItems((list) => list.map((n) => ({ ...n, isRead: true })));
  }, []);

  const value = useMemo(
    () => ({
      items,
      unread: items.filter((n) => !n.isRead).length,
      loading,
      error,
      reload,
      markRead,
      markAllRead,
    }),
    [items, loading, error, reload, markRead, markAllRead],
  );

  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useNotifications(): NotificationsState {
  const ctx = useContext(Ctx);
  if (!ctx) throw new Error('useNotifications must be used inside <NotificationsProvider>');
  return ctx;
}
