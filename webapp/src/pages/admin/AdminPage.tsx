import { Database, ExternalLink, Shield, Users } from 'lucide-react';
import { PageHead } from '../../components/Shell';
import { Button, Card } from '../../components/ui';
import { useAuth } from '../../auth/AuthContext';

/**
 * Administration lives in the Django admin, not here — this app has no
 * admin-only API surface to render, and inventing one would just be a worse
 * version of a panel that already exists.
 */
export function AdminPage() {
  const { user } = useAuth();

  return (
    <>
      <PageHead
        title={`Signed in as ${user?.name ?? 'administrator'}`}
        subtitle="Records are managed in the Django admin."
      />

      <div className="split">
        <Card title="Django admin" icon={<Shield size={17} />}>
          <p className="muted small">
            Departments, faculty, the course catalogue, enrolments, and every student record are
            managed there. Your session here is separate — the admin asks you to sign in again.
          </p>
          <a href="/admin/" target="_blank" rel="noopener noreferrer" style={{ textDecoration: 'none' }}>
            <Button style={{ marginTop: 14 }}>
              <ExternalLink size={16} />
              Open the admin panel
            </Button>
          </a>

          <div className="note" style={{ marginTop: 16 }}>
            Faculty accounts are deliberately <strong>not</strong> Django staff — they work in the
            app only. Managing records is your job, not theirs.
          </div>
        </Card>

        <div className="stack" style={{ gap: 16 }}>
          <Card title="What lives where" icon={<Database size={17} />}>
            <div className="list">
              {[
                ['Departments & catalogue', 'Django admin'],
                ['Faculty and their courses', 'Django admin'],
                ['Student records & enrolments', 'Django admin'],
                ['Posting grades', 'The faculty view in this app'],
                ['Grades, deadlines, resources', 'The student view in this app'],
              ].map(([what, where]) => (
                <div className="item" key={what}>
                  <div className="item-body">
                    <div className="item-title">{what}</div>
                  </div>
                  <span className="small dim">{where}</span>
                </div>
              ))}
            </div>
          </Card>

          <Card title="Demo accounts" icon={<Users size={17} />}>
            <p className="small muted">
              Every seeded student, teacher and admin account is listed in{' '}
              <code>CREDENTIALS.md</code> at the repository root, along with how a student ID
              decodes.
            </p>
          </Card>
        </div>
      </div>
    </>
  );
}
