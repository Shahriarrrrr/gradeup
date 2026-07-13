import {
  Activity as ActivityIcon,
  Award,
  CalendarDays,
  ClipboardList,
  Flame,
  MapPin,
  Medal,
  Smile,
  Target,
  TrendingUp,
  Trophy,
} from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../../api/client';
import type {
  Achievement,
  Activity,
  Assignment,
  Course,
  Mood,
  MoodEntry,
  ScheduleItem,
  StudentProfile,
} from '../../api/types';
import { MoodStrip } from '../../components/charts';
import { Badge, Button, Card, EmptyState, ErrorBanner, ProgressBar, Skeleton } from '../../components/ui';
import { useAsync } from '../../hooks/useAsync';
import { MOODS, daysUntil, dueLabel, formatDate, moodMeta, timeAgo } from '../../lib/format';

interface Bundle {
  profile: StudentProfile;
  courses: Course[];
  assignments: Assignment[];
  schedule: ScheduleItem[];
  activities: Activity[];
  achievements: Achievement[];
  moods: MoodEntry[];
}

/** JS weeks start on Sunday; the API's schedule starts on Monday (1–7). */
function todayIndex(): number {
  const day = new Date().getDay();
  return day === 0 ? 7 : day;
}

function greeting(): string {
  const h = new Date().getHours();
  if (h < 12) return 'Good morning';
  if (h < 18) return 'Good afternoon';
  return 'Good evening';
}

export function DashboardPage() {
  const state = useAsync<Bundle>(
    async () => {
      const [profile, courses, assignments, schedule, activities, achievements, moods] =
        await Promise.all([
          api.getProfile(),
          api.getCourses(),
          api.getAssignments(),
          api.getSchedule(),
          api.getActivities(6),
          api.getAchievements(),
          api.getMoods(),
        ]);
      return { profile, courses, assignments, schedule, activities, achievements, moods };
    },
    [],
  );

  const [savingMood, setSavingMood] = useState(false);

  if (state.loading && !state.data) {
    return (
      <>
        <Skeleton height={150} />
        <div className="grid cols-2" style={{ marginTop: 16 }}>
          <Skeleton height={220} />
          <Skeleton height={220} />
        </div>
      </>
    );
  }

  if (state.error && !state.data) {
    return <ErrorBanner error={state.error} onRetry={state.reload} />;
  }

  if (!state.data) return null;
  const { profile, courses, assignments, schedule, activities, achievements, moods } = state.data;

  const today = schedule.filter((s) => s.dayOfWeek === todayIndex());
  const upcoming = assignments
    .filter((a) => a.status !== 'Completed')
    .sort((a, b) => a.dueDate.localeCompare(b.dueDate))
    .slice(0, 5);
  const done = assignments.filter((a) => a.status === 'Completed').length;
  const recentMoods = moods.slice(0, 7).reverse();
  const loggedToday = moods.some(
    (m) => new Date(m.timestamp).toDateString() === new Date().toDateString(),
  );

  async function logMood(mood: Mood) {
    setSavingMood(true);
    try {
      await api.addMood(mood);
      state.reload();
    } finally {
      setSavingMood(false);
    }
  }

  return (
    <>
      {state.error && <ErrorBanner error={state.error} onRetry={state.reload} />}

      <section className="hero">
        <div className="row-between wrap" style={{ position: 'relative' }}>
          <div>
            <div style={{ fontSize: 13, color: 'rgba(255,255,255,0.62)' }}>
              {greeting()}, {profile.name.split(' ')[0]}
            </div>
            <h1 style={{ fontSize: 25, fontWeight: 680, letterSpacing: '-0.02em', marginTop: 3 }}>
              {profile.department}
            </h1>
            <div className="row wrap" style={{ gap: 8, marginTop: 9 }}>
              <span
                className="badge"
                style={{ background: 'rgba(255,255,255,0.14)', color: '#fff' }}
              >
                {profile.studentId}
              </span>
              <span
                className="badge"
                style={{ background: 'rgba(255,255,255,0.14)', color: '#fff' }}
              >
                Trimester {profile.semester}
              </span>
              <span
                className="badge"
                style={{ background: 'rgba(255,255,255,0.14)', color: '#fff' }}
              >
                Intake {profile.intake}
              </span>
            </div>
          </div>
          <div style={{ minWidth: 190 }}>
            <div className="row-between tiny" style={{ color: 'rgba(255,255,255,0.7)' }}>
              <span>Credits</span>
              <span className="mono">
                {profile.completedCredits} / {profile.totalCredits}
              </span>
            </div>
            <div style={{ marginTop: 6 }}>
              <ProgressBar value={profile.progressPercentage} onNavy />
            </div>
            <div className="tiny" style={{ color: 'rgba(255,255,255,0.55)', marginTop: 6 }}>
              {Math.round(profile.progressPercentage)}% of the degree done
            </div>
          </div>
        </div>

        <div className="hero-stats">
          <div>
            <div className="hero-stat-value">{profile.currentGPA.toFixed(2)}</div>
            <div className="hero-stat-label">Current GPA</div>
          </div>
          <div>
            <div className="hero-stat-value">{profile.targetGPA.toFixed(2)}</div>
            <div className="hero-stat-label">Target</div>
          </div>
          <div>
            <div className="hero-stat-value">{profile.studyStreak}d</div>
            <div className="hero-stat-label">Study streak</div>
          </div>
          <div>
            <div className="hero-stat-value">
              #{profile.classRank}
              <span style={{ fontSize: 14, opacity: 0.6 }}> / {profile.classSize}</span>
            </div>
            <div className="hero-stat-label">Class rank</div>
          </div>
          <div>
            <div className="hero-stat-value">{courses.length}</div>
            <div className="hero-stat-label">Courses this trimester</div>
          </div>
        </div>
      </section>

      <div className="split" style={{ marginTop: 16 }}>
        <div className="stack" style={{ gap: 16 }}>
          <Card
            title="Today's classes"
            icon={<CalendarDays size={17} />}
            action={
              <span className="small dim">
                {new Date().toLocaleDateString(undefined, { weekday: 'long' })}
              </span>
            }
          >
            {today.length === 0 ? (
              <EmptyState
                icon={<CalendarDays size={22} />}
                title="No classes today"
                hint="Enjoy the gap — or get ahead on an assignment."
              />
            ) : (
              <div className="list">
                {today.map((slot) => (
                  <div className="item" key={slot.id}>
                    <div
                      style={{
                        width: 62,
                        textAlign: 'center',
                        flex: 'none',
                        padding: '5px 0',
                        borderRadius: 8,
                        background: 'var(--navy-050)',
                        border: '1px solid var(--navy-100)',
                      }}
                    >
                      <div className="tiny" style={{ fontWeight: 650, color: 'var(--navy-700)' }}>
                        {slot.time}
                      </div>
                    </div>
                    <div className="item-body">
                      <div className="item-title truncate">{slot.course}</div>
                      <div className="item-sub row" style={{ gap: 5 }}>
                        <span className="mono">{slot.courseCode}</span>
                        <MapPin size={11} />
                        {slot.location}
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </Card>

          <Card
            title="Upcoming deadlines"
            icon={<ClipboardList size={17} />}
            action={
              <Link to="/assignments" className="small">
                View all
              </Link>
            }
          >
            {upcoming.length === 0 ? (
              <EmptyState
                icon={<Trophy size={22} />}
                title="Nothing due"
                hint={`All ${done} assignments are done.`}
              />
            ) : (
              <div className="list">
                {upcoming.map((a) => {
                  const left = daysUntil(a.dueDate);
                  const tone =
                    left < 0 ? 'rail-danger' : left <= 2 ? 'rail-warn' : 'rail-navy';
                  return (
                    <div className="item" key={a.id}>
                      <div className={`rail ${tone}`} style={{ height: 34 }} />
                      <div className="item-body">
                        <div className="item-title truncate">{a.title}</div>
                        <div className="item-sub">
                          <span className="mono">{a.course}</span> · {formatDate(a.dueDate)}
                        </div>
                      </div>
                      <Badge
                        tone={
                          left < 0 ? 'badge-danger' : left <= 2 ? 'badge-warn' : 'badge-neutral'
                        }
                      >
                        {dueLabel(a.dueDate)}
                      </Badge>
                    </div>
                  );
                })}
              </div>
            )}
          </Card>

          <Card title="Recent activity" icon={<ActivityIcon size={17} />}>
            {activities.length === 0 ? (
              <EmptyState title="Nothing yet" hint="Your grades and submissions land here." />
            ) : (
              <div className="list">
                {activities.map((a) => (
                  <div className="item" key={a.id}>
                    <div
                      style={{
                        width: 30,
                        height: 30,
                        borderRadius: 8,
                        background: 'var(--navy-050)',
                        color: 'var(--navy-600)',
                        display: 'grid',
                        placeItems: 'center',
                        flex: 'none',
                      }}
                    >
                      <TrendingUp size={14} />
                    </div>
                    <div className="item-body">
                      <div className="item-title truncate">{a.action}</div>
                      <div className="item-sub">
                        <span className="mono">{a.course}</span> · {timeAgo(a.timestamp)}
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </Card>
        </div>

        <div className="stack" style={{ gap: 16 }}>
          <Card title="How's today going?" icon={<Smile size={17} />}>
            <div className="mood-pick">
              {MOODS.map((m) => (
                <button
                  key={m.value}
                  className="mood-btn"
                  disabled={savingMood}
                  onClick={() => logMood(m.value)}
                >
                  <span className="mood-emoji">{m.emoji}</span>
                  {m.label}
                </button>
              ))}
            </div>
            {loggedToday && (
              <p className="tiny dim" style={{ marginTop: 10, textAlign: 'center' }}>
                Logged today — tap again to update.
              </p>
            )}
            {recentMoods.length > 0 && (
              <div style={{ marginTop: 16 }}>
                <div className="eyebrow" style={{ marginBottom: 8 }}>
                  Last {recentMoods.length} check-ins
                </div>
                <MoodStrip
                  entries={recentMoods.map((m) => ({
                    mood: m.mood,
                    emoji: moodMeta(m.mood).emoji,
                    date: formatDate(m.timestamp),
                  }))}
                />
              </div>
            )}
          </Card>

          <Card
            title="Achievements"
            icon={<Award size={17} />}
            action={<Badge tone="badge-gold">{achievements.length}</Badge>}
          >
            {achievements.length === 0 ? (
              <EmptyState icon={<Medal size={22} />} title="None yet" hint="Keep the streak going." />
            ) : (
              <div className="list">
                {achievements.slice(0, 4).map((a) => (
                  <div className="item" key={a.id}>
                    <div
                      style={{
                        width: 34,
                        height: 34,
                        borderRadius: 9,
                        background: 'var(--gold-bg)',
                        color: 'var(--gold)',
                        display: 'grid',
                        placeItems: 'center',
                        flex: 'none',
                      }}
                    >
                      <Trophy size={16} />
                    </div>
                    <div className="item-body">
                      <div className="item-title truncate">{a.title}</div>
                      <div className="item-sub truncate">{a.description}</div>
                    </div>
                    <span className="small mono muted">+{a.points}</span>
                  </div>
                ))}
              </div>
            )}
          </Card>

          <Card title="This trimester" icon={<Target size={17} />}>
            <div className="stack" style={{ gap: 11 }}>
              <div className="row-between">
                <span className="small muted">Assignments done</span>
                <span className="small mono" style={{ fontWeight: 600 }}>
                  {done} / {assignments.length}
                </span>
              </div>
              <ProgressBar
                value={assignments.length ? (done / assignments.length) * 100 : 0}
                tone="success"
              />
              <div className="row-between" style={{ marginTop: 4 }}>
                <span className="small muted">
                  <Flame size={13} style={{ verticalAlign: -2, color: 'var(--warn)' }} /> Longest
                  streak
                </span>
                <span className="small mono" style={{ fontWeight: 600 }}>
                  {profile.longestStreak} days
                </span>
              </div>
              <div className="row-between">
                <span className="small muted">Credits this trimester</span>
                <span className="small mono" style={{ fontWeight: 600 }}>
                  {courses.reduce((sum, c) => sum + c.credits, 0)}
                </span>
              </div>
              <Link to="/performance" style={{ marginTop: 4 }}>
                <Button variant="outline" size="sm" block>
                  <TrendingUp size={14} />
                  See performance
                </Button>
              </Link>
            </div>
          </Card>
        </div>
      </div>
    </>
  );
}
