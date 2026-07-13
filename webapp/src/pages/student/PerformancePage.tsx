import { Award, BarChart3, Sparkles, Target, TrendingUp, Trophy, Users } from 'lucide-react';
import { api } from '../../api/client';
import type { Achievement, Course, SemesterRecord, StudentProfile } from '../../api/types';
import { GpaTrend, GradeBars, ProgressRing } from '../../components/charts';
import { PageHead } from '../../components/Shell';
import { Badge, Card, EmptyState, ErrorBanner, Skeleton, Stat } from '../../components/ui';
import { useAsync } from '../../hooks/useAsync';
import { formatDate, gradeClass, gradePoints } from '../../lib/format';

const DISTRIBUTION_BUCKETS = ['A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'D', 'F'];

export function PerformancePage() {
  const state = useAsync(
    async () => {
      const [profile, semesters, courses, achievements] = await Promise.all([
        api.getProfile(),
        api.getSemesters(),
        api.getCourses(),
        api.getAchievements(),
      ]);
      return { profile, semesters, courses, achievements };
    },
    [],
  );

  if (state.loading && !state.data) {
    return (
      <>
        <PageHead title="Performance" />
        <Skeleton height={260} />
      </>
    );
  }

  if (state.error && !state.data) {
    return (
      <>
        <PageHead title="Performance" />
        <ErrorBanner error={state.error} onRetry={state.reload} />
      </>
    );
  }

  if (!state.data) return null;
  const { profile, semesters, courses, achievements } = state.data as {
    profile: StudentProfile;
    semesters: SemesterRecord[];
    courses: Course[];
    achievements: Achievement[];
  };

  const ordered = [...semesters].sort((a, b) => a.order - b.order);
  const points = ordered.map((s) => ({ label: s.name, value: s.gpa }));

  const last = ordered[ordered.length - 1];
  const prev = ordered[ordered.length - 2];
  const delta = last && prev ? last.gpa - prev.gpa : null;

  const best = ordered.reduce<SemesterRecord | null>(
    (top, s) => (!top || s.gpa > top.gpa ? s : top),
    null,
  );

  const distribution = DISTRIBUTION_BUCKETS.map((grade) => ({
    grade,
    count: courses.filter((c) => c.grade === grade).length,
  }));

  const gradedCourses = courses.filter((c) => gradePoints(c.grade) !== null);
  const points100 = achievements.reduce((sum, a) => sum + a.points, 0);

  return (
    <>
      <PageHead
        title="Performance"
        subtitle="Where your GPA has been, and what it's made of."
      />

      {state.error && <ErrorBanner error={state.error} onRetry={state.reload} />}

      <div className="grid cols-4" style={{ marginBottom: 16 }}>
        <Stat
          icon={<TrendingUp size={17} />}
          value={profile.currentGPA.toFixed(2)}
          label="Current GPA"
          tone="navy"
          foot={
            delta !== null ? (
              <Badge tone={delta >= 0 ? 'badge-success' : 'badge-danger'}>
                {delta >= 0 ? '▲' : '▼'} {Math.abs(delta).toFixed(2)} vs last trimester
              </Badge>
            ) : undefined
          }
        />
        <Stat
          icon={<Target size={17} />}
          value={profile.targetGPA.toFixed(2)}
          label="Target GPA"
          tone="gold"
          foot={
            <Badge
              tone={profile.currentGPA >= profile.targetGPA ? 'badge-success' : 'badge-neutral'}
            >
              {profile.currentGPA >= profile.targetGPA
                ? 'On target'
                : `${(profile.targetGPA - profile.currentGPA).toFixed(2)} to go`}
            </Badge>
          }
        />
        <Stat
          icon={<Users size={17} />}
          value={`#${profile.classRank}`}
          label={`Class rank of ${profile.classSize}`}
          tone="teal"
          foot={
            <Badge tone="badge-teal">
              Top {Math.max(1, Math.round((profile.classRank / profile.classSize) * 100))}%
            </Badge>
          }
        />
        <Stat
          icon={<Trophy size={17} />}
          value={achievements.length}
          label="Achievements"
          tone="violet"
          foot={<Badge tone="badge-violet">{points100} points</Badge>}
        />
      </div>

      <div className="split">
        <div className="stack" style={{ gap: 16 }}>
          <Card
            title="GPA by trimester"
            icon={<TrendingUp size={17} />}
            action={
              best && (
                <span className="small dim">
                  Best: {best.name} · {best.gpa.toFixed(2)}
                </span>
              )
            }
          >
            {points.length === 0 ? (
              <EmptyState title="No trimester history yet" />
            ) : (
              <GpaTrend points={points} target={profile.targetGPA} />
            )}
          </Card>

          <Card title="Grade distribution" icon={<BarChart3 size={17} />}>
            {gradedCourses.length === 0 ? (
              <EmptyState
                title="No grades yet"
                hint="Grades appear once your teachers post them."
              />
            ) : (
              <GradeBars data={distribution} />
            )}
          </Card>

          <Card title="Trimester history" icon={<Award size={17} />} padded={false}>
            <div className="table-scroll" style={{ margin: 0, padding: '0 18px 18px' }}>
              <table className="table">
                <thead>
                  <tr>
                    <th>Trimester</th>
                    <th>GPA</th>
                    <th>Credits</th>
                    <th>Courses</th>
                  </tr>
                </thead>
                <tbody>
                  {[...ordered].reverse().map((s) => (
                    <tr key={s.id}>
                      <td style={{ fontWeight: 550 }}>{s.name}</td>
                      <td>
                        <span
                          className="mono"
                          style={{
                            fontWeight: 650,
                            color:
                              s.gpa >= 3.5
                                ? 'var(--success)'
                                : s.gpa >= 3
                                  ? 'var(--navy-600)'
                                  : 'var(--warn)',
                          }}
                        >
                          {s.gpa.toFixed(2)}
                        </span>
                      </td>
                      <td className="mono muted">{s.credits}</td>
                      <td className="mono muted">{s.coursesCount}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </Card>
        </div>

        <div className="stack" style={{ gap: 16 }}>
          <Card title="Degree progress" icon={<Target size={17} />}>
            <ProgressRing
              value={profile.progressPercentage}
              caption={`${profile.completedCredits} of ${profile.totalCredits} credits`}
              sub="complete"
            />
            <div className="note" style={{ marginTop: 14 }}>
              {profile.totalCredits - profile.completedCredits} credits left — roughly{' '}
              {Math.max(1, Math.ceil((profile.totalCredits - profile.completedCredits) / 12))}{' '}
              more trimesters at your current load.
            </div>
          </Card>

          <Card title="This trimester's courses" icon={<Award size={17} />}>
            {courses.length === 0 ? (
              <EmptyState title="No courses" />
            ) : (
              <div className="list">
                {courses.map((c) => (
                  <div className="item" key={c.id}>
                    <div className="item-body">
                      <div className="item-title truncate">{c.name}</div>
                      <div className="item-sub mono">
                        {c.code} · {c.credits} cr
                      </div>
                    </div>
                    <div className={`grade ${gradeClass(c.grade)}`} style={{ height: 30, minWidth: 32 }}>
                      {c.grade || '—'}
                    </div>
                  </div>
                ))}
              </div>
            )}
          </Card>

          {/* The AI feature, deliberately still a placeholder — same as the Flutter app. */}
          <Card title="GPA prediction" icon={<Sparkles size={17} />}>
            <div
              style={{
                border: '1px dashed var(--line-strong)',
                borderRadius: 'var(--r)',
                padding: '18px 16px',
                textAlign: 'center',
                background: 'var(--violet-bg)',
              }}
            >
              <Sparkles size={20} style={{ color: 'var(--violet)' }} />
              <div className="h3" style={{ marginTop: 6, color: 'var(--violet)' }}>
                Coming soon
              </div>
              <p className="small muted" style={{ marginTop: 4 }}>
                A forecast of next trimester's GPA from your current trajectory. Not wired to a
                model yet.
              </p>
            </div>
          </Card>

          {achievements.length > 0 && (
            <Card title="Unlocked" icon={<Trophy size={17} />}>
              <div className="list">
                {achievements.map((a) => (
                  <div className="item" key={a.id}>
                    <div
                      style={{
                        width: 32,
                        height: 32,
                        borderRadius: 9,
                        background: 'var(--gold-bg)',
                        color: 'var(--gold)',
                        display: 'grid',
                        placeItems: 'center',
                        flex: 'none',
                      }}
                    >
                      <Trophy size={15} />
                    </div>
                    <div className="item-body">
                      <div className="item-title truncate">{a.title}</div>
                      <div className="item-sub">{formatDate(a.unlockedDate)}</div>
                    </div>
                    <Badge tone="badge-gold">+{a.points}</Badge>
                  </div>
                ))}
              </div>
            </Card>
          )}
        </div>
      </div>
    </>
  );
}
