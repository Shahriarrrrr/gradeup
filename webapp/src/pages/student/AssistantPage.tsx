import { MessageSquare, Send, Sparkles } from 'lucide-react';
import { useEffect, useRef, useState, type FormEvent } from 'react';
import { api } from '../../api/client';
import type { ChatMessage } from '../../api/types';
import { PageHead } from '../../components/Shell';
import { Button, ErrorBanner, Spinner } from '../../components/ui';
import { useAsync } from '../../hooks/useAsync';
import { formatTime } from '../../lib/format';

const SUGGESTIONS = [
  'How is my GPA?',
  'What is due this week?',
  'How many credits do I have left?',
];

export function AssistantPage() {
  const history = useAsync(() => api.getChat(), []);
  const [messages, setMessages] = useState<ChatMessage[] | null>(null);
  const [text, setText] = useState('');
  const [sending, setSending] = useState(false);
  const [error, setError] = useState<Error | null>(null);
  const logRef = useRef<HTMLDivElement>(null);

  // Seed the local thread once, then own it — every send appends two messages.
  useEffect(() => {
    if (history.data && messages === null) setMessages(history.data);
  }, [history.data, messages]);

  useEffect(() => {
    logRef.current?.scrollTo({ top: logRef.current.scrollHeight, behavior: 'smooth' });
  }, [messages, sending]);

  async function send(body: string) {
    const trimmed = body.trim();
    if (!trimmed || sending) return;
    setSending(true);
    setError(null);
    setText('');
    try {
      const { userMessage, aiMessage } = await api.sendChat(trimmed);
      setMessages((prev) => [...(prev ?? []), userMessage, aiMessage]);
    } catch (e: unknown) {
      setError(e instanceof Error ? e : new Error('Could not send that message.'));
      setText(trimmed); // hand the text back rather than losing it
    } finally {
      setSending(false);
    }
  }

  function onSubmit(e: FormEvent) {
    e.preventDefault();
    send(text);
  }

  const thread = messages ?? [];

  return (
    <>
      <PageHead
        title="Study assistant"
        subtitle="Ask about your grades, credits and deadlines."
      />

      {error && <ErrorBanner error={error} />}
      {history.error && <ErrorBanner error={history.error} onRetry={history.reload} />}

      <div className="card chat" style={{ padding: 0 }}>
        <div className="chat-log" ref={logRef}>
          {history.loading && messages === null ? (
            <Spinner label="Loading your thread…" />
          ) : thread.length === 0 ? (
            <div className="empty" style={{ margin: 'auto' }}>
              <div className="empty-icon">
                <MessageSquare size={22} />
              </div>
              <div className="h3">Ask me something</div>
              <div className="small">I can see your courses, grades and deadlines.</div>
              <div className="row wrap" style={{ gap: 8, marginTop: 12, justifyContent: 'center' }}>
                {SUGGESTIONS.map((s) => (
                  <button key={s} className="chip" onClick={() => send(s)}>
                    {s}
                  </button>
                ))}
              </div>
            </div>
          ) : (
            thread.map((m) => (
              <div key={`${m.id}-${m.timestamp}`} className={`bubble ${m.isUser ? 'me' : 'them'}`}>
                {m.text}
                <div className="bubble-time">{formatTime(m.timestamp)}</div>
              </div>
            ))
          )}

          {sending && (
            <div className="bubble them row" style={{ gap: 8 }}>
              <Sparkles size={14} style={{ color: 'var(--violet)' }} />
              <span className="muted small">Thinking…</span>
            </div>
          )}
        </div>

        <form className="chat-form" onSubmit={onSubmit}>
          <input
            className="input"
            value={text}
            onChange={(e) => setText(e.target.value)}
            placeholder="Ask about your GPA, credits or deadlines…"
            disabled={sending}
          />
          <Button type="submit" disabled={!text.trim()} busy={sending}>
            {!sending && <Send size={15} />}
            Send
          </Button>
        </form>
      </div>

      <p className="tiny dim" style={{ marginTop: 10 }}>
        Replies come from the backend's rule-based responder — the real model isn't wired up yet.
      </p>
    </>
  );
}
