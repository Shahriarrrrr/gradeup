/** Mirrors the JSON the Django serializers emit — camelCase, no wrapper. */

export type Role = 'student' | 'teacher' | 'admin' | 'unknown';

export interface AuthUser {
  id: number;
  username: string;
  role: Role;
  name: string;
  email: string;
}

export interface StudentProfile {
  id: number;
  name: string;
  email: string;
  studentId: string;
  university: string;
  department: string;
  departmentCode: string;
  departmentShort: string;
  intake: string;
  semester: number;
  profileImage: string;
  joinDate: string;
  currentGPA: number;
  targetGPA: number;
  completedCredits: number;
  totalCredits: number;
  totalStudyHours: number;
  studyStreak: number;
  longestStreak: number;
  classRank: number;
  classSize: number;
  pushNotifications: boolean;
  emailNotifications: boolean;
  gradeUpdates: boolean;
  language: string;
  progressPercentage: number;
}

/** An enrolment — what the app calls a course. `code` reads/writes the catalogue. */
export interface Course {
  id: number;
  name: string;
  code: string;
  grade: string;
  credits: number;
  semester: string;
  teacher: string;
}

export interface CatalogCourse {
  id: number;
  code: string;
  name: string;
  credits: number;
  department: string;
  teacher: string;
  studentCount: number;
}

export type AssignmentStatus = 'Not Started' | 'In Progress' | 'Completed';
export type Priority = 'high' | 'medium' | 'low';

export interface Assignment {
  id: number;
  title: string;
  course: string;
  dueDate: string;
  status: AssignmentStatus;
  description: string;
  priority: Priority;
}

export type Mood = 'excellent' | 'good' | 'okay' | 'bad';

export interface MoodEntry {
  id: number;
  timestamp: string;
  mood: Mood;
  notes: string | null;
  tags: string[];
}

export interface Resource {
  id: number;
  title: string;
  description: string;
  type: string;
  subject: string;
  url: string;
  isBookmarked: boolean;
  isDownloaded: boolean;
  lastOpenedAt: string | null;
}

export interface Achievement {
  id: number;
  title: string;
  description: string;
  iconPath: string;
  unlockedDate: string;
  category: string;
  points: number;
}

export interface ScheduleItem {
  id: number;
  dayOfWeek: number;
  day: string;
  course: string;
  courseCode: string;
  time: string;
  location: string;
}

export interface Activity {
  id: number;
  action: string;
  course: string;
  timestamp: string;
}

export interface SemesterRecord {
  id: number;
  name: string;
  gpa: number;
  credits: number;
  coursesCount: number;
  order: number;
}

export interface AppNotification {
  id: number;
  title: string;
  body: string;
  category: string;
  isRead: boolean;
  createdAt: string;
}

export interface ChatMessage {
  id: number;
  text: string;
  isUser: boolean;
  timestamp: string;
}

export interface TeacherCourse {
  id: number;
  code: string;
  name: string;
  credits: number;
  department: string;
  teacher: string;
  studentCount: number;
}

/** One row of a teacher's gradebook. `id` is the enrolment id you PATCH. */
export interface RosterEntry {
  id: number;
  studentName: string;
  studentId: string;
  department: string;
  grade: string;
  trimester: string;
}

/** The grades a teacher may post — mirrors Enrollment.GRADE_POINTS. */
export const GRADE_OPTIONS = [
  'A',
  'A-',
  'B+',
  'B',
  'B-',
  'C+',
  'C',
  'C-',
  'D+',
  'D',
  'F',
] as const;

export const ASSIGNMENT_STATUSES: AssignmentStatus[] = [
  'Not Started',
  'In Progress',
  'Completed',
];

export const PRIORITIES: Priority[] = ['high', 'medium', 'low'];
