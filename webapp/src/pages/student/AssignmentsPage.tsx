import { CalendarClock, ClipboardList, Plus, Trash2 } from 'lucide-react';
import { useMemo, useState } from 'react';
import { api } from '../../api/client';
import {
  ASSIGNMENT_STATUSES,
  PRIORITIES,
  type Assignment,
  type AssignmentStatus,
  type Course,
  type Priority,
} from '../../api/types';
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
import {
  daysUntil,
  dueLabel,
  formatDate,
  fromDateInput,
  priorityBadge,
  statusBadge,
  toDateInput,
} from '../../lib/format';

type Filter = 'All' | AssignmentStatus;
const FILTERS: Filter[] = ['All', 'Not Started', 'In Progress', 'Completed'];

export function AssignmentsPage() {
  const state = useAsync(
    async () => {
      const [assignments, courses] = await Promise.all([api.getAssignments(), api.getCourses()]);
      return { assignments, courses };
    },
    [],
  );
  const [filter, setFilter] = useState<Filter>('All');
  const [editing, setEditing] = useState<Assignment | null>(null);
  const [creating, setCreating] = useState(false);
  const [busyId, setBusyId] = useState<number | null>(null);

  const assignments = state.data?.assignments ?? [];
  const courses = state.data?.courses ?? [];

  const shown = useMemo(() => {
    const list = filter === 'All' ? assignments : assignments.filter((a) => a.status === filter);
    // Soonest first, but finished work sinks to the bottom — it needs no attention.
    return [...list].sort((a, b) => {
      if (a.status === 'Completed' && b.status !== 'Completed') return 1;
      if (b.status === 'Completed' && a.status !== 'Completed') return -1;
      return a.dueDate.localeCompare(b.dueDate);
    });
  }, [assignments, filter]);

  const counts = (f: Filter) =>
    f === 'All' ? assignments.length : assignments.filter((a) => a.status === f).length;

  async function setStatus(a: Assignment, status: AssignmentStatus) {
    setBusyId(a.id);
    try {
      const updated = await api.updateAssignment(a.id, { status });
      state.set({
        courses,
        assignments: assignments.map((x) => (x.id === a.id ? updated : x)),
      });
    } finally {
      setBusyId(null);
    }
  }

  async function remove(a: Assignment) {
    if (!confirm(`Delete "${a.title}"?`)) return;
    setBusyId(a.id);
    try {
      await api.deleteAssignment(a.id);
      state.set({ courses, assignments: assignments.filter((x) => x.id !== a.id) });
    } finally {
      setBusyId(null);
    }
  }

  return (
    <>
      <PageHead
        title="Assignments"
        subtitle="Everything due, ordered by how soon it bites."
        action={
          <Button onClick={() => setCreating(true)} disabled={courses.length === 0}>
            <Plus size={16} />
            New assignment
          </Button>
        }
      />

      {state.error && <ErrorBanner error={state.error} onRetry={state.reload} />}

      <div className="row wrap" style={{ gap: 8, marginBottom: 16 }}>
        {FILTERS.map((f) => (
          <button
            key={f}
            className={`chip ${filter === f ? 'on' : ''}`}
            onClick={() => setFilter(f)}
          >
            {f} · {counts(f)}
          </button>
        ))}
      </div>

      {state.loading && !state.data ? (
        <div className="stack">
          <Skeleton height={78} />
          <Skeleton height={78} />
          <Skeleton height={78} />
        </div>
      ) : shown.length === 0 ? (
        <div className="card">
          <EmptyState
            icon={<ClipboardList size={22} />}
            title={filter === 'All' ? 'No assignments' : `Nothing ${filter.toLowerCase()}`}
            hint={
              courses.length === 0
                ? 'Add a course first — assignments hang off one.'
                : 'Add one to start tracking a deadline.'
            }
            action={
              courses.length > 0 ? (
                <Button onClick={() => setCreating(true)}>
                  <Plus size={16} />
                  New assignment
                </Button>
              ) : undefined
            }
          />
        </div>
      ) : (
        <div className="stack">
          {shown.map((a) => {
            const left = daysUntil(a.dueDate);
            const overdue = left < 0 && a.status !== 'Completed';
            const urgent = left <= 2 && left >= 0 && a.status !== 'Completed';
            const rail =
              a.status === 'Completed'
                ? 'rail-success'
                : overdue
                  ? 'rail-danger'
                  : urgent
                    ? 'rail-warn'
                    : 'rail-navy';

            return (
              <article className="tile" key={a.id}>
                <div className={`rail ${rail}`} />
                <div className="item-body">
                  <div className="row-between wrap" style={{ alignItems: 'flex-start', gap: 10 }}>
                    <div style={{ minWidth: 0, flex: 1 }}>
                      <div className="row wrap" style={{ gap: 7 }}>
                        <h3
                          className="h3"
                          style={{
                            textDecoration:
                              a.status === 'Completed' ? 'line-through' : undefined,
                            color: a.status === 'Completed' ? 'var(--ink-3)' : undefined,
                          }}
                        >
                          {a.title}
                        </h3>
                        <Badge tone={priorityBadge(a.priority)}>{a.priority}</Badge>
                        <Badge tone={statusBadge(a.status)}>{a.status}</Badge>
                      </div>
                      <div className="item-sub row wrap" style={{ gap: 6, marginTop: 3 }}>
                        <span className="mono" style={{ fontWeight: 600 }}>
                          {a.course}
                        </span>
                        <span>·</span>
                        <CalendarClock size={12} />
                        <span>{formatDate(a.dueDate)}</span>
                        <span
                          style={{
                            color: overdue
                              ? 'var(--danger)'
                              : urgent
                                ? 'var(--warn)'
                                : undefined,
                            fontWeight: overdue || urgent ? 600 : undefined,
                          }}
                        >
                          {a.status === 'Completed' ? 'Done' : `· ${dueLabel(a.dueDate)}`}
                        </span>
                      </div>
                      {a.description && (
                        <p className="small muted" style={{ marginTop: 7 }}>
                          {a.description}
                        </p>
                      )}
                    </div>

                    <div className="row" style={{ gap: 7 }}>
                      <select
                        className="select"
                        style={{ width: 145 }}
                        value={a.status}
                        disabled={busyId === a.id}
                        onChange={(e) => setStatus(a, e.target.value as AssignmentStatus)}
                        aria-label={`Status of ${a.title}`}
                      >
                        {ASSIGNMENT_STATUSES.map((s) => (
                          <option key={s} value={s}>
                            {s}
                          </option>
                        ))}
                      </select>
                      <Button
                        variant="outline"
                        size="sm"
                        onClick={() => setEditing(a)}
                        disabled={busyId === a.id}
                      >
                        Edit
                      </Button>
                      <Button
                        variant="danger"
                        size="sm"
                        onClick={() => remove(a)}
                        disabled={busyId === a.id}
                        aria-label={`Delete ${a.title}`}
                      >
                        <Trash2 size={14} />
                      </Button>
                    </div>
                  </div>
                </div>
              </article>
            );
          })}
        </div>
      )}

      {(creating || editing) && (
        <AssignmentModal
          courses={courses}
          existing={editing}
          onClose={() => {
            setCreating(false);
            setEditing(null);
          }}
          onSaved={() => {
            setCreating(false);
            setEditing(null);
            state.reload();
          }}
        />
      )}
    </>
  );
}

function AssignmentModal({
  courses,
  existing,
  onClose,
  onSaved,
}: {
  courses: Course[];
  existing: Assignment | null;
  onClose: () => void;
  onSaved: () => void;
}) {
  const [title, setTitle] = useState(existing?.title ?? '');
  const [course, setCourse] = useState(existing?.course ?? courses[0]?.code ?? '');
  const [due, setDue] = useState(
    existing ? toDateInput(existing.dueDate) : toDateInput(new Date().toISOString()),
  );
  const [status, setStatus] = useState<AssignmentStatus>(existing?.status ?? 'Not Started');
  const [priority, setPriority] = useState<Priority>(existing?.priority ?? 'medium');
  const [description, setDescription] = useState(existing?.description ?? '');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<Error | null>(null);

  async function submit() {
    if (!title.trim() || !course || !due) return;
    setBusy(true);
    setError(null);
    const body = {
      title: title.trim(),
      course,
      dueDate: fromDateInput(due),
      status,
      description: description.trim(),
      priority,
    };
    try {
      if (existing) await api.updateAssignment(existing.id, body);
      else await api.createAssignment(body);
      onSaved();
    } catch (e: unknown) {
      setError(e instanceof Error ? e : new Error('Could not save the assignment.'));
    } finally {
      setBusy(false);
    }
  }

  return (
    <Modal
      title={existing ? 'Edit assignment' : 'New assignment'}
      onClose={onClose}
      footer={
        <>
          <Button variant="ghost" onClick={onClose}>
            Cancel
          </Button>
          <Button onClick={submit} busy={busy} disabled={!title.trim() || !course}>
            {existing ? 'Save changes' : 'Create'}
          </Button>
        </>
      }
    >
      <div className="modal-body">
        {error && <ErrorBanner error={error} />}

        <Field label="Title">
          <input
            className="input"
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            placeholder="Data structures — assignment 3"
            autoFocus
          />
        </Field>

        <Field label="Course">
          <select className="select" value={course} onChange={(e) => setCourse(e.target.value)}>
            {courses.map((c) => (
              <option key={c.id} value={c.code}>
                {c.code} — {c.name}
              </option>
            ))}
          </select>
        </Field>

        <div className="grid cols-2" style={{ gap: 12 }}>
          <Field label="Due date">
            <input
              className="input"
              type="date"
              value={due}
              onChange={(e) => setDue(e.target.value)}
            />
          </Field>
          <Field label="Priority">
            <select
              className="select"
              value={priority}
              onChange={(e) => setPriority(e.target.value as Priority)}
            >
              {PRIORITIES.map((p) => (
                <option key={p} value={p}>
                  {p}
                </option>
              ))}
            </select>
          </Field>
        </div>

        <Field label="Status">
          <select
            className="select"
            value={status}
            onChange={(e) => setStatus(e.target.value as AssignmentStatus)}
          >
            {ASSIGNMENT_STATUSES.map((s) => (
              <option key={s} value={s}>
                {s}
              </option>
            ))}
          </select>
        </Field>

        <Field label="Notes (optional)">
          <textarea
            className="textarea"
            value={description}
            onChange={(e) => setDescription(e.target.value)}
            placeholder="What has to be handed in?"
          />
        </Field>
      </div>
    </Modal>
  );
}
