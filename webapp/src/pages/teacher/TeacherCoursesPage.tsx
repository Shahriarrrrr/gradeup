import { ChevronRight, GraduationCap, Users } from 'lucide-react';
import { Link } from 'react-router-dom';
import { api } from '../../api/client';
import { PageHead } from '../../components/Shell';
import { Badge, EmptyState, ErrorBanner, Skeleton, Stat } from '../../components/ui';
import { useAuth } from '../../auth/AuthContext';
import { useAsync } from '../../hooks/useAsync';

export function TeacherCoursesPage() {
  const { user } = useAuth();
  const courses = useAsync(() => api.getTeacherCourses(), []);
  const list = courses.data ?? [];
  const students = list.reduce((sum, c) => sum + c.studentCount, 0);

  return (
    <>
      <PageHead
        title={`Welcome, ${user?.name ?? ''}`}
        subtitle="The courses you teach. Open one to post grades."
      />

      {courses.error && <ErrorBanner error={courses.error} onRetry={courses.reload} />}

      <div className="grid cols-3" style={{ marginBottom: 18 }}>
        <Stat icon={<GraduationCap size={17} />} value={list.length} label="Courses taught" />
        <Stat icon={<Users size={17} />} value={students} label="Students enrolled" tone="teal" />
        <Stat
          icon={<GraduationCap size={17} />}
          value={list.reduce((sum, c) => sum + c.credits, 0)}
          label="Total credits"
          tone="gold"
        />
      </div>

      {courses.loading && !courses.data ? (
        <div className="grid cols-2">
          <Skeleton height={100} />
          <Skeleton height={100} />
        </div>
      ) : list.length === 0 ? (
        <div className="card">
          <EmptyState
            icon={<GraduationCap size={22} />}
            title="No courses assigned"
            hint="An administrator assigns courses to faculty in the Django admin."
          />
        </div>
      ) : (
        <div className="grid cols-2">
          {list.map((c) => (
            <Link key={c.id} to={`/teacher/courses/${c.id}`} style={{ textDecoration: 'none' }}>
              <article className="tile clickable">
                <div className="rail rail-navy" />
                <div className="item-body">
                  <div className="row wrap" style={{ gap: 7 }}>
                    <span
                      className="mono small"
                      style={{ fontWeight: 650, color: 'var(--navy-600)' }}
                    >
                      {c.code}
                    </span>
                    <Badge tone="badge-neutral">{c.department}</Badge>
                    <Badge tone="badge-neutral">{c.credits} cr</Badge>
                  </div>
                  <h3 className="h3" style={{ marginTop: 4 }}>
                    {c.name}
                  </h3>
                  <div className="item-sub row" style={{ gap: 5, marginTop: 3 }}>
                    <Users size={12} />
                    {c.studentCount} enrolled
                  </div>
                </div>
                <ChevronRight size={18} style={{ color: 'var(--ink-3)', alignSelf: 'center' }} />
              </article>
            </Link>
          ))}
        </div>
      )}
    </>
  );
}
