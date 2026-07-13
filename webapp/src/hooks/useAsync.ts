import { useCallback, useEffect, useRef, useState } from 'react';

interface AsyncState<T> {
  data: T | null;
  error: Error | null;
  loading: boolean;
  reload: () => void;
  /** Apply a server response locally without a round trip. */
  set: (value: T) => void;
}

/**
 * Runs `fn` on mount and whenever `deps` change. Late responses from a
 * superseded run are discarded, so a fast filter change can't be overwritten by
 * a slow earlier request.
 */
export function useAsync<T>(fn: () => Promise<T>, deps: unknown[]): AsyncState<T> {
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<Error | null>(null);
  const [loading, setLoading] = useState(true);
  const [nonce, setNonce] = useState(0);

  const run = useRef(fn);
  run.current = fn;

  const runId = useRef(0);

  useEffect(() => {
    const id = ++runId.current;
    setLoading(true);
    run
      .current()
      .then((value) => {
        if (id !== runId.current) return;
        setData(value);
        setError(null);
      })
      .catch((e: unknown) => {
        if (id !== runId.current) return;
        setError(e instanceof Error ? e : new Error(String(e)));
      })
      .finally(() => {
        if (id === runId.current) setLoading(false);
      });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [...deps, nonce]);

  const reload = useCallback(() => setNonce((n) => n + 1), []);

  return { data, error, loading, reload, set: setData };
}
