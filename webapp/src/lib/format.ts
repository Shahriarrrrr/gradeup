import type { AssignmentStatus, Mood, Priority } from '../api/types';

export function initials(name: string): string {
  return name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase() ?? '')
    .join('');
}

export function formatDate(iso: string | null | undefined): string {
  if (!iso) return '—';
  return new Date(iso).toLocaleDateString(undefined, {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  });
}

export function formatDateTime(iso: string | null | undefined): string {
  if (!iso) return '—';
  return new Date(iso).toLocaleString(undefined, {
    day: 'numeric',
    month: 'short',
    hour: 'numeric',
    minute: '2-digit',
  });
}

export function formatTime(iso: string): string {
  return new Date(iso).toLocaleTimeString(undefined, {
    hour: 'numeric',
    minute: '2-digit',
  });
}

/** "3 days ago", "in 2 hours" — the relative language a feed needs. */
export function timeAgo(iso: string): string {
  const then = new Date(iso).getTime();
  const diff = then - Date.now();
  const abs = Math.abs(diff);
  const rtf = new Intl.RelativeTimeFormat(undefined, { numeric: 'auto' });

  const units: [Intl.RelativeTimeFormatUnit, number][] = [
    ['year', 365 * 24 * 3600e3],
    ['month', 30 * 24 * 3600e3],
    ['day', 24 * 3600e3],
    ['hour', 3600e3],
    ['minute', 60e3],
  ];
  for (const [unit, ms] of units) {
    if (abs >= ms) return rtf.format(Math.round(diff / ms), unit);
  }
  return 'just now';
}

/** Whole days until the due date — negative once it's overdue. */
export function daysUntil(iso: string): number {
  const day = 24 * 3600e3;
  const due = new Date(iso);
  const today = new Date();
  due.setHours(0, 0, 0, 0);
  today.setHours(0, 0, 0, 0);
  return Math.round((due.getTime() - today.getTime()) / day);
}

export function dueLabel(iso: string): string {
  const days = daysUntil(iso);
  if (days < 0) return `${Math.abs(days)}d overdue`;
  if (days === 0) return 'Due today';
  if (days === 1) return 'Due tomorrow';
  return `${days} days left`;
}

export function gradeClass(grade: string): string {
  if (!grade) return 'grade-none';
  const letter = grade[0].toUpperCase();
  if (letter === 'A') return 'grade-a';
  if (letter === 'B') return 'grade-b';
  if (letter === 'C') return 'grade-c';
  return 'grade-f'; // D and F both read as "needs attention"
}

const GRADE_POINTS: Record<string, number> = {
  A: 4.0,
  'A-': 3.7,
  'B+': 3.3,
  B: 3.0,
  'B-': 2.7,
  'C+': 2.3,
  C: 2.0,
  'C-': 1.7,
  'D+': 1.3,
  D: 1.0,
  F: 0.0,
};

export const gradePoints = (grade: string): number | null =>
  grade in GRADE_POINTS ? GRADE_POINTS[grade] : null;

export function priorityBadge(priority: Priority): string {
  if (priority === 'high') return 'badge-danger';
  if (priority === 'medium') return 'badge-warn';
  return 'badge-neutral';
}

export function statusBadge(status: AssignmentStatus): string {
  if (status === 'Completed') return 'badge-success';
  if (status === 'In Progress') return 'badge-teal';
  return 'badge-neutral';
}

export const MOODS: { value: Mood; emoji: string; label: string }[] = [
  { value: 'excellent', emoji: '😄', label: 'Excellent' },
  { value: 'good', emoji: '🙂', label: 'Good' },
  { value: 'okay', emoji: '😐', label: 'Okay' },
  { value: 'bad', emoji: '😞', label: 'Rough' },
];

export const moodMeta = (mood: string) =>
  MOODS.find((m) => m.value === mood) ?? { value: mood as Mood, emoji: '🙂', label: mood };

/** ISO date string for an <input type="date"> value. */
export function toDateInput(iso: string): string {
  const d = new Date(iso);
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}

/** A date input holds no clock time; deadlines land at end of day. */
export function fromDateInput(value: string): string {
  const d = new Date(`${value}T23:59:00`);
  return d.toISOString();
}
