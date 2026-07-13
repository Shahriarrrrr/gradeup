import { ArrowLeft, Check, Loader2, Users } from 'lucide-react';
import { useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { api } from '../../api/client';
import { GRADE_OPTIONS, type RosterEntry } from '../../api/types';
import { PageHead } from '../../components/Shell';
import { Badge, Card, EmptyState, ErrorBanner, Skeleton, Stat } from '../../components/ui';
import { useAsync } from '../../hooks/useAsync';
import { gradeClass, gradePoints } from '../../lib/format';

export function RosterPage() {
  const { id } = useParams<{ id: string }>();
  const courseId = Number(id);

  const state = useAsync(
    async () => {
      const [courses, roster] = await Promise.all([
        api.getTeacherCourses(),
        api.getRoster(courseId),
      ]);
      return { course: courses.find((c) => c.id === courseId), roster };
    },
    [courseId],
  );

  const [savingId, setSavingId] = useState<number | null>(null);
  const [savedId, setSavedId] = useState<number | null>(null);
  const [error, setError] = useState<Error | null>(null);

  const course = state.data?.course;
  const roster = state.data?.roster ?? [];

  async function post(entry: RosterEntry, grade: string) {
    if (!grade) return;
    setSavingId(entry.id);
    setError(null);
    try {
      const updated = await api.setGrade(entry.id, grade);
      state.set({
        course,
        roster: roster.map((r) => (r.id === entry.id ? updated : r)),
      });
      setSavedId(entry.id);
      setTimeout(() => setSavedId((cur) => (cur === entry.id ? null : cur)), 1600);
    } catch (e: unknown) {
      setError(e instanceof Error ? e : new Error('Could not post that grade.'));
    } finally {
      setSavingId(null);
    }
  }

  const graded = roster.filter((r) => r.grade);
  const average =
    graded.length > 0
      ? graded.reduce((sum, r) => sum + (gradePoints(r.grade) ?? 0), 0) / graded.length
      : null;

  return (
    <>
      <Link to="/teacher" className="row small" style={{ gap: 5, marginBottom: 12 }}>
        <ArrowLeft size={15} />
        All courses
      </Link>

      <PageHead
        title={course ? `${course.code} — ${course.name}` : 'Roster'}
        subtitle="Post a grade and the student is notified straight away."
      />

      {state.error && <ErrorBanner error={state.error} onRetry={state.reload} />}
      {error && <ErrorBanner error={error} />}

      <div className="grid cols-3" style={{ marginBottom: 18 }}>
        <Stat icon={<Users size={17} />} value={roster.length} label="Students enrolled" />
        <Stat
          icon={<Check size={17} />}
          value={`${graded.length}/${roster.length}`}
          label="Graded"
          tone={graded.length === roster.length && roster.length > 0 ? 'success' : 'warn'}
        />
        <Stat
          icon={<Users size={17} />}
          value={average !== null ? average.toFixed(2) : '—'}
          label="Class average (graded)"
          tone="teal"
        />
      </div>

      <Card title="Gradebook" icon={<Users size={17} />} padded={false}>
        {state.loading && !state.data ? (
          <div style={{ padding: 18 }}>
            <Skeleton height={160} />
          </div>
        ) : roster.length === 0 ? (
          <EmptyState icon={<Users size={22} />} title="Nobody enrolled yet" />
        ) : (
          <div className="table-scroll" style={{ margin: 0, padding: '0 18px 18px' }}>
            <table className="table">
              <thead>
                <tr>
                  <th>Student</th>
                  <th>ID</th>
                  <th>Dept</th>
                  <th>Trimester</th>
                  <th>Current</th>
                  <th style={{ width: 170 }}>Post grade</th>
                </tr>
              </thead>
              <tbody>
                {roster.map((r) => (
                  <tr key={r.id}>
                    <td style={{ fontWeight: 550 }}>{r.studentName}</td>
                    <td className="mono muted">{r.studentId}</td>
                    <td>
                      <Badge tone="badge-neutral">{r.department}</Badge>
                    </td>
                    <td className="muted small">{r.trimester || '—'}</td>
                    <td>
                      <span
                        className={`grade ${gradeClass(r.grade)}`}
                        style={{ height: 30, minWidth: 34, fontSize: 13 }}
                      >
                        {r.grade || '—'}
                      </span>
                    </td>
                    <td>
                      <div className="row" style={{ gap: 7 }}>
                        <select
                          className="select"
                          value={r.grade}
                          disabled={savingId === r.id}
                          onChange={(e) => post(r, e.target.value)}
                          aria-label={`Grade for ${r.studentName}`}
                        >
                          <option value="">Select…</option>
                          {GRADE_OPTIONS.map((g) => (
                            <option key={g} value={g}>
                              {g}
                            </option>
                          ))}
                        </select>
                        {savingId === r.id && (
                          <Loader2 size={15} className="spin" style={{ color: 'var(--ink-3)' }} />
                        )}
                        {savedId === r.id && (
                          <Check size={16} style={{ color: 'var(--success)' }} />
                        )}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>
    </>
  );
}
