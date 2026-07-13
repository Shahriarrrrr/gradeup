import { BookOpen, Plus, Trash2, User } from 'lucide-react';
import { useState } from 'react';
import { api } from '../../api/client';
import { GRADE_OPTIONS, type CatalogCourse, type Course } from '../../api/types';
import { PageHead } from '../../components/Shell';
import {
  Badge,
  Button,
  EmptyState,
  ErrorBanner,
  Field,
  Modal,
  Skeleton,
} from '../../components/ui';
import { useAsync } from '../../hooks/useAsync';
import { gradeClass, gradePoints } from '../../lib/format';

export function CoursesPage() {
  const courses = useAsync(() => api.getCourses(), []);
  const [adding, setAdding] = useState(false);
  const [busyId, setBusyId] = useState<number | null>(null);

  async function changeGrade(course: Course, grade: string) {
    setBusyId(course.id);
    try {
      const updated = await api.updateCourse(course.id, { grade });
      courses.set((courses.data ?? []).map((c) => (c.id === course.id ? updated : c)));
    } finally {
      setBusyId(null);
    }
  }

  async function remove(course: Course) {
    if (!confirm(`Drop ${course.code} — ${course.name}?`)) return;
    setBusyId(course.id);
    try {
      await api.deleteCourse(course.id);
      courses.set((courses.data ?? []).filter((c) => c.id !== course.id));
    } finally {
      setBusyId(null);
    }
  }

  const list = courses.data ?? [];
  const graded = list.filter((c) => gradePoints(c.grade) !== null);
  const credits = list.reduce((sum, c) => sum + c.credits, 0);
  const gpa =
    graded.length > 0
      ? graded.reduce((sum, c) => sum + (gradePoints(c.grade) ?? 0) * c.credits, 0) /
        graded.reduce((sum, c) => sum + c.credits, 0)
      : null;

  return (
    <>
      <PageHead
        title="Courses"
        subtitle="Your enrolments, their grades and who teaches them."
        action={
          <Button onClick={() => setAdding(true)}>
            <Plus size={16} />
            Add course
          </Button>
        }
      />

      {courses.error && <ErrorBanner error={courses.error} onRetry={courses.reload} />}

      {list.length > 0 && (
        <div className="row wrap" style={{ gap: 8, marginBottom: 16 }}>
          <Badge tone="badge-neutral">{list.length} enrolled</Badge>
          <Badge tone="badge-neutral">{credits} credits</Badge>
          {gpa !== null && <Badge tone="badge-success">{gpa.toFixed(2)} GPA from graded work</Badge>}
        </div>
      )}

      {courses.loading && !courses.data ? (
        <div className="grid cols-2">
          <Skeleton height={92} />
          <Skeleton height={92} />
          <Skeleton height={92} />
          <Skeleton height={92} />
        </div>
      ) : list.length === 0 ? (
        <div className="card">
          <EmptyState
            icon={<BookOpen size={22} />}
            title="No courses yet"
            hint="Add one from the catalogue to start tracking it."
            action={
              <Button onClick={() => setAdding(true)}>
                <Plus size={16} />
                Add course
              </Button>
            }
          />
        </div>
      ) : (
        <div className="grid cols-2">
          {list.map((c) => (
            <article className="tile" key={c.id}>
              <div className={`rail ${c.grade ? 'rail-navy' : ''}`} />
              <div className="item-body">
                <div className="row-between" style={{ alignItems: 'flex-start' }}>
                  <div style={{ minWidth: 0 }}>
                    <div className="row" style={{ gap: 7 }}>
                      <span className="mono small" style={{ fontWeight: 650, color: 'var(--navy-600)' }}>
                        {c.code}
                      </span>
                      <Badge tone="badge-neutral">{c.credits} cr</Badge>
                    </div>
                    <h3 className="h3 truncate" style={{ marginTop: 3 }}>
                      {c.name}
                    </h3>
                    <div className="item-sub row" style={{ gap: 5 }}>
                      <User size={11} />
                      <span className="truncate">{c.teacher || 'Unassigned'}</span>
                      {c.semester && <span className="dim">· {c.semester}</span>}
                    </div>
                  </div>
                  <div className={`grade ${gradeClass(c.grade)}`}>{c.grade || '—'}</div>
                </div>

                <div className="row" style={{ gap: 7, marginTop: 12 }}>
                  <select
                    className="select"
                    style={{ maxWidth: 150 }}
                    value={c.grade}
                    disabled={busyId === c.id}
                    onChange={(e) => changeGrade(c, e.target.value)}
                    aria-label={`Grade for ${c.code}`}
                  >
                    <option value="">Not graded</option>
                    {GRADE_OPTIONS.map((g) => (
                      <option key={g} value={g}>
                        {g}
                      </option>
                    ))}
                  </select>
                  <div className="spacer" />
                  <Button
                    variant="danger"
                    size="sm"
                    disabled={busyId === c.id}
                    onClick={() => remove(c)}
                    aria-label={`Drop ${c.code}`}
                  >
                    <Trash2 size={14} />
                  </Button>
                </div>
              </div>
            </article>
          ))}
        </div>
      )}

      {adding && (
        <AddCourseModal
          enrolled={list.map((c) => c.code)}
          onClose={() => setAdding(false)}
          onAdded={() => {
            setAdding(false);
            courses.reload();
          }}
        />
      )}
    </>
  );
}

function AddCourseModal({
  enrolled,
  onClose,
  onAdded,
}: {
  enrolled: string[];
  onClose: () => void;
  onAdded: () => void;
}) {
  const catalog = useAsync(() => api.getCatalog(), []);
  const [code, setCode] = useState('');
  const [trimester, setTrimester] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<Error | null>(null);

  const options: CatalogCourse[] = (catalog.data ?? []).filter(
    (c) => !enrolled.includes(c.code),
  );

  async function submit() {
    if (!code) return;
    setBusy(true);
    setError(null);
    try {
      await api.addCourse({ code, semester: trimester || undefined });
      onAdded();
    } catch (e: unknown) {
      setError(e instanceof Error ? e : new Error('Could not add the course.'));
    } finally {
      setBusy(false);
    }
  }

  return (
    <Modal
      title="Add a course"
      onClose={onClose}
      footer={
        <>
          <Button variant="ghost" onClick={onClose}>
            Cancel
          </Button>
          <Button onClick={submit} busy={busy} disabled={!code}>
            Add course
          </Button>
        </>
      }
    >
      <div className="modal-body">
        {error && <ErrorBanner error={error} />}

        {catalog.loading ? (
          <Skeleton height={70} />
        ) : (
          <Field label="Course">
            <select className="select" value={code} onChange={(e) => setCode(e.target.value)}>
              <option value="">Choose from the catalogue…</option>
              {options.map((c) => (
                <option key={c.id} value={c.code}>
                  {c.code} — {c.name} ({c.department}, {c.credits} cr)
                </option>
              ))}
            </select>
          </Field>
        )}

        <Field label="Trimester (optional)">
          <input
            className="input"
            value={trimester}
            onChange={(e) => setTrimester(e.target.value)}
            placeholder="e.g. Spring 2026"
          />
        </Field>

        <p className="tiny dim">
          The grade starts empty — your teacher posts it, or you can set it yourself.
        </p>
      </div>
    </Modal>
  );
}
