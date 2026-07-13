import { GraduationCap, LogIn, ShieldCheck, TrendingUp, Users } from 'lucide-react';
import { useState, type FormEvent } from 'react';
import { Navigate } from 'react-router-dom';
import { useAuth } from '../auth/AuthContext';
import { Button, ErrorBanner, Field } from '../components/ui';

/** The seeded demo accounts, so a reviewer can get in without hunting for the doc. */
const DEMO = [
  { role: 'Student', username: '011213045', password: 'Student@123' },
  { role: 'Faculty', username: 't.nasima', password: 'Teacher@123' },
  { role: 'Admin', username: 'admin', password: 'Admin@123' },
];

export function LoginPage() {
  const { user, signIn } = useAuth();
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<Error | null>(null);

  if (user) return <Navigate to="/" replace />;

  async function onSubmit(e: FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      await signIn(username.trim(), password);
      // The router re-renders on the new user; no navigation needed here.
    } catch (err: unknown) {
      setError(err instanceof Error ? err : new Error('Sign in failed.'));
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="login">
      <aside className="login-aside">
        <div className="row" style={{ gap: 11 }}>
          <div
            className="brand-mark"
            style={{ background: 'rgba(255,255,255,0.14)', width: 38, height: 38 }}
          >
            <GraduationCap size={21} />
          </div>
          <span style={{ fontSize: 19, fontWeight: 680, letterSpacing: '-0.02em' }}>GradeUp</span>
        </div>

        <div style={{ position: 'relative' }}>
          <h1
            style={{
              fontSize: 34,
              fontWeight: 680,
              letterSpacing: '-0.03em',
              lineHeight: 1.2,
              margin: 0,
            }}
          >
            Every grade, deadline and
            <br />
            trimester in one place.
          </h1>
          <p
            style={{
              marginTop: 14,
              color: 'rgba(255,255,255,0.7)',
              fontSize: 15,
              maxWidth: 400,
            }}
          >
            Track your GPA across trimesters, stay ahead of deadlines, and see exactly where your
            credits stand.
          </p>

          <div className="stack" style={{ gap: 14, marginTop: 34 }}>
            {[
              { icon: <TrendingUp size={16} />, text: 'GPA trend across every trimester' },
              { icon: <Users size={16} />, text: 'Faculty post grades straight to your feed' },
              { icon: <ShieldCheck size={16} />, text: 'Your data is scoped to you by the API' },
            ].map((f) => (
              <div key={f.text} className="row" style={{ gap: 11 }}>
                <div
                  style={{
                    width: 30,
                    height: 30,
                    borderRadius: 8,
                    background: 'rgba(255,255,255,0.12)',
                    display: 'grid',
                    placeItems: 'center',
                    flex: 'none',
                  }}
                >
                  {f.icon}
                </div>
                <span style={{ fontSize: 14, color: 'rgba(255,255,255,0.86)' }}>{f.text}</span>
              </div>
            ))}
          </div>
        </div>

        <div className="tiny" style={{ color: 'rgba(255,255,255,0.45)' }}>
          Demo environment — seeded data.
        </div>
      </aside>

      <div className="login-form-wrap">
        <form className="login-form" onSubmit={onSubmit}>
          <div>
            <h2 className="h1">Sign in</h2>
            <p className="muted small" style={{ marginTop: 5 }}>
              Students use their <strong>student ID</strong>. Faculty and admins use their username.
            </p>
          </div>

          {error && <ErrorBanner error={error} />}

          <Field label="Student ID or username">
            <input
              className="input"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              placeholder="011213045"
              autoComplete="username"
              autoFocus
              required
            />
          </Field>

          <Field label="Password">
            <input
              className="input"
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="••••••••"
              autoComplete="current-password"
              required
            />
          </Field>

          <Button type="submit" busy={busy} block>
            {!busy && <LogIn size={16} />}
            Sign in
          </Button>

          <div className="hint">
            <div className="eyebrow" style={{ marginBottom: 6 }}>
              Demo accounts — click to fill
            </div>
            {DEMO.map((d) => (
              <div
                key={d.username}
                className="hint-row"
                onClick={() => {
                  setUsername(d.username);
                  setPassword(d.password);
                }}
                role="button"
                tabIndex={0}
                onKeyDown={(e) => {
                  if (e.key === 'Enter' || e.key === ' ') {
                    setUsername(d.username);
                    setPassword(d.password);
                  }
                }}
              >
                <span>{d.role}</span>
                <span>
                  <code>{d.username}</code> <code>{d.password}</code>
                </span>
              </div>
            ))}
          </div>
        </form>
      </div>
    </div>
  );
}
