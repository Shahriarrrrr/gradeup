import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react';
import { ApiError, api, setToken } from '../api/client';
import type { AuthUser } from '../api/types';

const STORAGE_KEY = 'gradeup_token';

interface AuthState {
  user: AuthUser | null;
  token: string | null;
  /** True while a saved token is being checked against the server. */
  restoring: boolean;
  signIn: (username: string, password: string) => Promise<AuthUser>;
  signOut: () => Promise<void>;
}

const AuthContext = createContext<AuthState | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(null);
  const [token, setTokenState] = useState<string | null>(null);
  const [restoring, setRestoring] = useState(true);

  const forget = useCallback(() => {
    localStorage.removeItem(STORAGE_KEY);
    setToken(null);
    setTokenState(null);
    setUser(null);
  }, []);

  // A saved token is only worth trusting if the server still honours it — it may
  // have been invalidated by a logout elsewhere or a reseed.
  useEffect(() => {
    const saved = localStorage.getItem(STORAGE_KEY);
    if (!saved) {
      setRestoring(false);
      return;
    }
    setToken(saved);
    api
      .me()
      .then((me) => {
        setTokenState(saved);
        setUser(me);
      })
      .catch((error: unknown) => {
        // Keep the token on a network blip; only discard it if it was rejected.
        if (error instanceof ApiError && !error.isOffline) forget();
        else setToken(null);
      })
      .finally(() => setRestoring(false));
  }, [forget]);

  // Any 401 from anywhere in the app means the session is over.
  useEffect(() => {
    const onDead = () => forget();
    window.addEventListener('gradeup:unauthorized', onDead);
    return () => window.removeEventListener('gradeup:unauthorized', onDead);
  }, [forget]);

  const signIn = useCallback(async (username: string, password: string) => {
    const result = await api.login(username, password);
    localStorage.setItem(STORAGE_KEY, result.token);
    setToken(result.token);
    setTokenState(result.token);
    setUser(result.user);
    return result.user;
  }, []);

  const signOut = useCallback(async () => {
    try {
      await api.logout();
    } catch {
      // The token is going away locally regardless of what the server says.
    } finally {
      forget();
    }
  }, [forget]);

  const value = useMemo(
    () => ({ user, token, restoring, signIn, signOut }),
    [user, token, restoring, signIn, signOut],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthState {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used inside <AuthProvider>');
  return ctx;
}
