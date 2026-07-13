import { Bell, Check, GraduationCap, LogOut, Mail, Settings, Target, User } from 'lucide-react';
import { useState } from 'react';
import { api } from '../../api/client';
import type { StudentProfile } from '../../api/types';
import { PageHead } from '../../components/Shell';
import { ProgressRing } from '../../components/charts';
import {
  Badge,
  Button,
  Card,
  ErrorBanner,
  Field,
  Skeleton,
  Switch,
} from '../../components/ui';
import { useAuth } from '../../auth/AuthContext';
import { useAsync } from '../../hooks/useAsync';
import { formatDate, initials } from '../../lib/format';

export function ProfilePage() {
  const { signOut } = useAuth();
  const profile = useAsync(() => api.getProfile(), []);
  const [saving, setSaving] = useState(false);
  const [saved, setSaved] = useState(false);
  const [error, setError] = useState<Error | null>(null);
  const [target, setTarget] = useState<string | null>(null);

  const p = profile.data;

  async function patch(fields: Partial<StudentProfile>) {
    setSaving(true);
    setError(null);
    try {
      const updated = await api.updateProfile(fields);
      profile.set(updated);
      setSaved(true);
      setTimeout(() => setSaved(false), 1800);
    } catch (e: unknown) {
      setError(e instanceof Error ? e : new Error('Could not save.'));
    } finally {
      setSaving(false);
    }
  }

  if (profile.loading && !p) {
    return (
      <>
        <PageHead title="Profile" />
        <Skeleton height={220} />
      </>
    );
  }

  if (profile.error && !p) {
    return (
      <>
        <PageHead title="Profile" />
        <ErrorBanner error={profile.error} onRetry={profile.reload} />
      </>
    );
  }

  if (!p) return null;

  return (
    <>
      <PageHead
        title="Profile"
        subtitle="Your record, your targets and what you get notified about."
        action={
          saved ? (
            <Badge tone="badge-success">
              <Check size={13} /> Saved
            </Badge>
          ) : undefined
        }
      />

      {error && <ErrorBanner error={error} />}

      <div className="split">
        <div className="stack" style={{ gap: 16 }}>
          <Card title="Student record" icon={<User size={17} />}>
            <div className="row wrap" style={{ gap: 16, alignItems: 'flex-start' }}>
              <div
                className="avatar"
                style={{ width: 64, height: 64, fontSize: 22, borderRadius: 18 }}
              >
                {initials(p.name)}
              </div>
              <div style={{ flex: 1, minWidth: 200 }}>
                <h2 className="h2">{p.name}</h2>
                <div className="row wrap" style={{ gap: 6, marginTop: 6 }}>
                  <Badge tone="badge-neutral">{p.studentId}</Badge>
                  <Badge>{p.departmentShort}</Badge>
                  <Badge tone="badge-teal">Trimester {p.semester}</Badge>
                </div>
                <div className="small muted row" style={{ gap: 6, marginTop: 9 }}>
                  <Mail size={13} />
                  {p.email}
                </div>
              </div>
            </div>

            <div className="grid cols-2" style={{ gap: 12, marginTop: 18 }}>
              {[
                ['Department', p.department],
                ['University', p.university],
                ['Intake', p.intake],
                ['Joined', formatDate(p.joinDate)],
                ['Class rank', `#${p.classRank} of ${p.classSize}`],
                ['Study streak', `${p.studyStreak} days (best ${p.longestStreak})`],
              ].map(([label, value]) => (
                <div key={label}>
                  <div className="eyebrow">{label}</div>
                  <div className="small" style={{ fontWeight: 550, marginTop: 2 }}>
                    {value}
                  </div>
                </div>
              ))}
            </div>
          </Card>

          <Card title="Academic target" icon={<Target size={17} />}>
            <div className="row wrap" style={{ gap: 12, alignItems: 'flex-end' }}>
              <Field label="Target GPA">
                <input
                  className="input"
                  style={{ width: 130 }}
                  type="number"
                  min="0"
                  max="4"
                  step="0.05"
                  value={target ?? p.targetGPA.toFixed(2)}
                  onChange={(e) => setTarget(e.target.value)}
                />
              </Field>
              <Button
                busy={saving}
                disabled={target === null || Number(target) === p.targetGPA}
                onClick={() => {
                  const value = Number(target);
                  if (Number.isFinite(value) && value >= 0 && value <= 4) {
                    patch({ targetGPA: value }).then(() => setTarget(null));
                  }
                }}
              >
                Update target
              </Button>
              <div className="spacer" />
              <div className="small muted">
                Current GPA <strong className="mono">{p.currentGPA.toFixed(2)}</strong>
              </div>
            </div>
          </Card>

          <Card title="Notifications" icon={<Bell size={17} />}>
            <div className="list">
              {[
                {
                  key: 'pushNotifications' as const,
                  label: 'Push notifications',
                  hint: 'The master switch — off means the server raises none at all.',
                },
                {
                  key: 'emailNotifications' as const,
                  label: 'Email notifications',
                  hint: 'Send the same alerts to your inbox.',
                },
                {
                  key: 'gradeUpdates' as const,
                  label: 'Grade updates',
                  hint: 'Tell me when a teacher posts a grade.',
                },
              ].map((row) => (
                <div className="item" key={row.key}>
                  <div className="item-body">
                    <div className="item-title">{row.label}</div>
                    <div className="item-sub">{row.hint}</div>
                  </div>
                  <Switch
                    label={row.label}
                    checked={p[row.key]}
                    onChange={(next) => patch({ [row.key]: next } as Partial<StudentProfile>)}
                  />
                </div>
              ))}
            </div>
            <p className="tiny dim" style={{ marginTop: 12 }}>
              These are enforced server-side: with push or grade updates off, the API simply
              doesn't create the notification.
            </p>
          </Card>

          <Card title="Preferences" icon={<Settings size={17} />}>
            <Field label="Language">
              <select
                className="select"
                style={{ maxWidth: 220 }}
                value={p.language}
                onChange={(e) => patch({ language: e.target.value })}
              >
                <option value="en">English</option>
                <option value="bn">বাংলা (Bangla)</option>
              </select>
            </Field>
            <p className="tiny dim" style={{ marginTop: 8 }}>
              Stored on your profile and shared with the mobile app. This web client is
              English-only for now.
            </p>
          </Card>
        </div>

        <div className="stack" style={{ gap: 16 }}>
          <Card title="Degree progress" icon={<GraduationCap size={17} />}>
            <ProgressRing
              value={p.progressPercentage}
              caption={`${p.completedCredits} of ${p.totalCredits} credits`}
              sub="complete"
            />
          </Card>

          <Card title="Session">
            <p className="small muted" style={{ marginBottom: 12 }}>
              Signing out invalidates this token on the server, so it can't be reused.
            </p>
            <Button variant="danger" block onClick={signOut}>
              <LogOut size={15} />
              Sign out
            </Button>
          </Card>
        </div>
      </div>
    </>
  );
}
