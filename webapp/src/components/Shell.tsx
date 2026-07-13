import {
  BookOpen,
  Bell,
  ClipboardList,
  GraduationCap,
  LayoutDashboard,
  Library,
  LogOut,
  Menu,
  MessageSquare,
  Shield,
  TrendingUp,
  User,
  X,
} from 'lucide-react';
import { useEffect, useState, type ReactNode } from 'react';
import { NavLink, useLocation } from 'react-router-dom';
import { useAuth } from '../auth/AuthContext';
import { initials } from '../lib/format';
import { useNotifications } from '../notifications/NotificationsContext';
import { Button } from './ui';

interface NavEntry {
  to: string;
  label: string;
  icon: ReactNode;
  end?: boolean;
}

const STUDENT_NAV: NavEntry[] = [
  { to: '/', label: 'Dashboard', icon: <LayoutDashboard size={18} />, end: true },
  { to: '/courses', label: 'Courses', icon: <BookOpen size={18} /> },
  { to: '/assignments', label: 'Assignments', icon: <ClipboardList size={18} /> },
  { to: '/performance', label: 'Performance', icon: <TrendingUp size={18} /> },
  { to: '/resources', label: 'Resources', icon: <Library size={18} /> },
  { to: '/notifications', label: 'Notifications', icon: <Bell size={18} /> },
  { to: '/assistant', label: 'Assistant', icon: <MessageSquare size={18} /> },
  { to: '/profile', label: 'Profile', icon: <User size={18} /> },
];

const TEACHER_NAV: NavEntry[] = [
  { to: '/teacher', label: 'My courses', icon: <GraduationCap size={18} />, end: true },
];

const ADMIN_NAV: NavEntry[] = [
  { to: '/admin', label: 'Administration', icon: <Shield size={18} />, end: true },
];

/** Only students have notifications, so only they get the badge. */
function NotificationBadge() {
  const { unread } = useNotifications();
  return unread > 0 ? <span className="nav-count">{unread > 99 ? '99+' : unread}</span> : null;
}

export function Shell({ children }: { children: ReactNode }) {
  const { user, signOut } = useAuth();
  const [open, setOpen] = useState(false);
  const location = useLocation();

  // A tap on a nav link should close the drawer, not leave it hanging open.
  useEffect(() => setOpen(false), [location.pathname]);

  const nav =
    user?.role === 'teacher' ? TEACHER_NAV : user?.role === 'admin' ? ADMIN_NAV : STUDENT_NAV;

  const roleLabel =
    user?.role === 'teacher' ? 'Faculty' : user?.role === 'admin' ? 'Administrator' : 'Student';

  return (
    <div className="shell">
      {open && <div className="scrim" onClick={() => setOpen(false)} />}

      <aside className={`sidebar ${open ? 'open' : ''}`}>
        <div className="brand">
          <div className="brand-mark">
            <GraduationCap size={19} />
          </div>
          <div>
            <div className="brand-name">GradeUp</div>
            <div className="tiny dim">{roleLabel}</div>
          </div>
          <button
            className="icon-btn"
            style={{ marginLeft: 'auto' }}
            onClick={() => setOpen(false)}
            aria-label="Close menu"
            hidden={!open}
          >
            <X size={16} />
          </button>
        </div>

        <nav className="stack" style={{ gap: 2 }}>
          {nav.map((entry) => (
            <NavLink
              key={entry.to}
              to={entry.to}
              end={entry.end}
              className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}
            >
              {entry.icon}
              {entry.label}
              {entry.to === '/notifications' && <NotificationBadge />}
            </NavLink>
          ))}
        </nav>

        <div className="sidebar-foot">
          <div className="who">
            <div className="avatar">{initials(user?.name ?? '?')}</div>
            <div style={{ minWidth: 0 }}>
              <div className="small truncate" style={{ fontWeight: 570 }}>
                {user?.name}
              </div>
              <div className="tiny dim truncate">{user?.username}</div>
            </div>
          </div>
          <Button variant="ghost" size="sm" block onClick={signOut}>
            <LogOut size={15} />
            Sign out
          </Button>
        </div>
      </aside>

      <div className="main">
        <header className="topbar">
          <button className="icon-btn" onClick={() => setOpen(true)} aria-label="Open menu">
            <Menu size={18} />
          </button>
          <div className="row" style={{ gap: 8 }}>
            <div className="brand-mark" style={{ width: 28, height: 28, borderRadius: 8 }}>
              <GraduationCap size={16} />
            </div>
            <span className="brand-name" style={{ fontSize: 15 }}>
              GradeUp
            </span>
          </div>
          <div className="spacer" />
          <div className="avatar">{initials(user?.name ?? '?')}</div>
        </header>

        <main className="page">{children}</main>
      </div>
    </div>
  );
}

/** Page heading with an optional right-hand action. */
export function PageHead({
  title,
  subtitle,
  action,
}: {
  title: string;
  subtitle?: string;
  action?: ReactNode;
}) {
  return (
    <div className="page-head">
      <div>
        <h1 className="h1">{title}</h1>
        {subtitle && (
          <p className="muted small" style={{ marginTop: 4 }}>
            {subtitle}
          </p>
        )}
      </div>
      {action}
    </div>
  );
}
