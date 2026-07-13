/**
 * Thin client over the GradeUp REST API — one function per endpoint, so the
 * pages stay free of HTTP details. Mirrors the Flutter `ApiService`.
 */
import type {
  Achievement,
  Activity,
  AppNotification,
  Assignment,
  AuthUser,
  CatalogCourse,
  ChatMessage,
  Course,
  MoodEntry,
  Resource,
  RosterEntry,
  ScheduleItem,
  SemesterRecord,
  StudentProfile,
  TeacherCourse,
} from './types';

/** Same-origin by default: nginx (prod) and Vite (dev) both proxy /api. */
const BASE = import.meta.env.VITE_API_BASE_URL ?? '/api';

export class ApiError extends Error {
  status?: number;

  constructor(message: string, status?: number) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
  }

  get isUnauthorized(): boolean {
    return this.status === 401;
  }

  /** True when the request never reached the server. */
  get isOffline(): boolean {
    return this.status === undefined;
  }
}

let token: string | null = null;

export function setToken(value: string | null): void {
  token = value;
}

type Query = Record<string, string | number | boolean | undefined>;

function url(path: string, query?: Query): string {
  if (!query) return `${BASE}${path}`;
  const params = new URLSearchParams();
  for (const [key, value] of Object.entries(query)) {
    if (value !== undefined && value !== '') params.set(key, String(value));
  }
  const qs = params.toString();
  return qs ? `${BASE}${path}?${qs}` : `${BASE}${path}`;
}

async function request<T>(
  method: string,
  path: string,
  options: { body?: unknown; query?: Query } = {},
): Promise<T> {
  let res: Response;
  try {
    res = await fetch(url(path, options.query), {
      method,
      headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json',
        ...(token ? { Authorization: `Token ${token}` } : {}),
      },
      body: options.body === undefined ? undefined : JSON.stringify(options.body),
    });
  } catch {
    throw new ApiError("Can't reach the server.");
  }

  if (res.status === 204 || res.headers.get('content-length') === '0') {
    return undefined as T;
  }

  const text = await res.text();
  let data: unknown = null;
  try {
    data = text ? JSON.parse(text) : null;
  } catch {
    data = null;
  }

  if (!res.ok) {
    // Surface the server's own message ("Incorrect ID/username or password.")
    // rather than a raw JSON blob.
    const detail =
      data && typeof data === 'object' && 'detail' in data
        ? String((data as { detail: unknown }).detail)
        : text.slice(0, 200) || res.statusText;

    // A dead token must log the user out wherever they are in the app.
    if (res.status === 401) window.dispatchEvent(new Event('gradeup:unauthorized'));
    throw new ApiError(detail, res.status);
  }

  return data as T;
}

const get = <T>(path: string, query?: Query) => request<T>('GET', path, { query });
const post = <T>(path: string, body?: unknown) => request<T>('POST', path, { body });
const patch = <T>(path: string, body: unknown) => request<T>('PATCH', path, { body });
const del = (path: string) => request<void>('DELETE', path);

export const api = {
  // --- Auth ----------------------------------------------------------------
  login: (username: string, password: string) =>
    post<{ token: string; user: AuthUser }>('/auth/login/', { username, password }),
  me: () => get<AuthUser>('/auth/me/'),
  logout: () => post<void>('/auth/logout/'),

  // --- Profile -------------------------------------------------------------
  getProfile: () => get<StudentProfile>('/profile/'),
  updateProfile: (fields: Partial<StudentProfile>) =>
    patch<StudentProfile>('/profile/', fields),

  // --- Courses (the student's own enrolments) -------------------------------
  getCourses: () => get<Course[]>('/courses/'),
  addCourse: (body: { code: string; semester?: string; grade?: string }) =>
    post<Course>('/courses/', body),
  updateCourse: (id: number, fields: Partial<Course>) =>
    patch<Course>(`/courses/${id}/`, fields),
  deleteCourse: (id: number) => del(`/courses/${id}/`),

  // --- Catalogue -----------------------------------------------------------
  getCatalog: (department?: string) => get<CatalogCourse[]>('/catalog/', { department }),

  // --- Assignments ---------------------------------------------------------
  getAssignments: () => get<Assignment[]>('/assignments/'),
  createAssignment: (body: Omit<Assignment, 'id'>) => post<Assignment>('/assignments/', body),
  updateAssignment: (id: number, fields: Partial<Assignment>) =>
    patch<Assignment>(`/assignments/${id}/`, fields),
  deleteAssignment: (id: number) => del(`/assignments/${id}/`),

  // --- Mood ----------------------------------------------------------------
  getMoods: () => get<MoodEntry[]>('/moods/'),
  addMood: (mood: string, notes?: string, tags: string[] = []) =>
    post<MoodEntry>('/moods/', { mood, notes: notes || null, tags }),

  // --- Resources -----------------------------------------------------------
  getResources: (filters: {
    subject?: string;
    search?: string;
    bookmarked?: boolean;
    downloaded?: boolean;
    recent?: boolean;
  } = {}) =>
    get<Resource[]>('/resources/', {
      subject: filters.subject && filters.subject !== 'All' ? filters.subject : undefined,
      search: filters.search || undefined,
      bookmarked: filters.bookmarked ? 1 : undefined,
      downloaded: filters.downloaded ? 1 : undefined,
      recent: filters.recent ? 1 : undefined,
    }),
  toggleBookmark: (id: number) => post<Resource>(`/resources/${id}/bookmark/`),
  toggleDownload: (id: number) => post<Resource>(`/resources/${id}/download/`),
  openResource: (id: number) => post<Resource>(`/resources/${id}/open/`),

  // --- Dashboard bits ------------------------------------------------------
  getAchievements: () => get<Achievement[]>('/achievements/'),
  getSchedule: () => get<ScheduleItem[]>('/schedule/'),
  getActivities: (limit = 10) => get<Activity[]>('/activities/', { limit }),
  getSemesters: () => get<SemesterRecord[]>('/semesters/'),

  // --- Notifications -------------------------------------------------------
  getNotifications: () => get<AppNotification[]>('/notifications/'),
  markNotificationRead: (id: number) =>
    patch<AppNotification>(`/notifications/${id}/`, { isRead: true }),
  markAllNotificationsRead: () => post<void>('/notifications/mark-all-read/'),

  // --- Teacher -------------------------------------------------------------
  getTeacherCourses: () => get<TeacherCourse[]>('/teacher/courses/'),
  getRoster: (courseId: number) =>
    get<RosterEntry[]>(`/teacher/courses/${courseId}/students/`),
  setGrade: (enrollmentId: number, grade: string) =>
    patch<RosterEntry>(`/teacher/enrollments/${enrollmentId}/grade/`, { grade }),

  // --- Chat ----------------------------------------------------------------
  getChat: () => get<ChatMessage[]>('/chat/messages/'),
  sendChat: (text: string) =>
    post<{ userMessage: ChatMessage; aiMessage: ChatMessage }>('/chat/messages/', { text }),
};
