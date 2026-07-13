import { GraduationCap, Loader2 } from 'lucide-react';
import { Navigate, Route, Routes } from 'react-router-dom';
import { useAuth } from './auth/AuthContext';
import { Shell } from './components/Shell';
import { NotificationsProvider } from './notifications/NotificationsContext';
import { AdminPage } from './pages/admin/AdminPage';
import { LoginPage } from './pages/LoginPage';
import { AssignmentsPage } from './pages/student/AssignmentsPage';
import { AssistantPage } from './pages/student/AssistantPage';
import { CoursesPage } from './pages/student/CoursesPage';
import { DashboardPage } from './pages/student/DashboardPage';
import { NotificationsPage } from './pages/student/NotificationsPage';
import { PerformancePage } from './pages/student/PerformancePage';
import { ProfilePage } from './pages/student/ProfilePage';
import { ResourcesPage } from './pages/student/ResourcesPage';
import { RosterPage } from './pages/teacher/RosterPage';
import { TeacherCoursesPage } from './pages/teacher/TeacherCoursesPage';

function Splash() {
  return (
    <div style={{ display: 'grid', placeItems: 'center', minHeight: '100vh', gap: 14 }}>
      <div className="brand-mark" style={{ width: 46, height: 46, borderRadius: 13 }}>
        <GraduationCap size={24} />
      </div>
      <Loader2 size={19} className="spin" style={{ color: 'var(--ink-3)' }} />
    </div>
  );
}

/**
 * Routes are chosen by role, not merely hidden. A teacher has no student routes
 * at all, so a stray URL lands them back on their own home rather than on a
 * screen that would 403 against the API.
 */
export function App() {
  const { user, restoring } = useAuth();

  if (restoring) return <Splash />;
  if (!user) {
    return (
      <Routes>
        <Route path="*" element={<LoginPage />} />
      </Routes>
    );
  }

  if (user.role === 'teacher') {
    return (
      <Shell>
        <Routes>
          <Route path="/teacher" element={<TeacherCoursesPage />} />
          <Route path="/teacher/courses/:id" element={<RosterPage />} />
          <Route path="*" element={<Navigate to="/teacher" replace />} />
        </Routes>
      </Shell>
    );
  }

  if (user.role === 'admin') {
    return (
      <Shell>
        <Routes>
          <Route path="/admin" element={<AdminPage />} />
          <Route path="*" element={<Navigate to="/admin" replace />} />
        </Routes>
      </Shell>
    );
  }

  // Students — the notifications context feeds both the sidebar badge and the page.
  return (
    <NotificationsProvider>
      <Shell>
        <Routes>
          <Route path="/" element={<DashboardPage />} />
          <Route path="/courses" element={<CoursesPage />} />
          <Route path="/assignments" element={<AssignmentsPage />} />
          <Route path="/performance" element={<PerformancePage />} />
          <Route path="/resources" element={<ResourcesPage />} />
          <Route path="/notifications" element={<NotificationsPage />} />
          <Route path="/assistant" element={<AssistantPage />} />
          <Route path="/profile" element={<ProfilePage />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </Shell>
    </NotificationsProvider>
  );
}
