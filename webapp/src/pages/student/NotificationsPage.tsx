import { Award, Bell, BellOff, CheckCheck, ClipboardList, TrendingUp } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import { PageHead } from '../../components/Shell';
import { Badge, Button, EmptyState, ErrorBanner, Skeleton } from '../../components/ui';
import { timeAgo } from '../../lib/format';
import { useNotifications } from '../../notifications/NotificationsContext';

function categoryLook(category: string): { icon: ReactNode; rail: string; badge: string } {
  const c = category.toLowerCase();
  if (c.includes('grade'))
    return { icon: <TrendingUp size={15} />, rail: 'rail-success', badge: 'badge-success' };
  if (c.includes('assignment') || c.includes('deadline'))
    return { icon: <ClipboardList size={15} />, rail: 'rail-warn', badge: 'badge-warn' };
  if (c.includes('achievement'))
    return { icon: <Award size={15} />, rail: 'rail-gold', badge: 'badge-gold' };
  return { icon: <Bell size={15} />, rail: 'rail-navy', badge: 'badge-neutral' };
}

export function NotificationsPage() {
  const { items, unread, loading, error, reload, markRead, markAllRead } = useNotifications();
  const [busy, setBusy] = useState(false);

  async function onMarkAll() {
    setBusy(true);
    try {
      await markAllRead();
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <PageHead
        title="Notifications"
        subtitle={unread > 0 ? `${unread} unread` : 'You are all caught up.'}
        action={
          items.length > 0 && (
            <Button variant="outline" onClick={onMarkAll} busy={busy} disabled={unread === 0}>
              <CheckCheck size={16} />
              Mark all read
            </Button>
          )
        }
      />

      {error && <ErrorBanner error={error} onRetry={reload} />}

      {loading && items.length === 0 ? (
        <div className="stack">
          <Skeleton height={68} />
          <Skeleton height={68} />
          <Skeleton height={68} />
        </div>
      ) : items.length === 0 ? (
        <div className="card">
          <EmptyState
            icon={<BellOff size={22} />}
            title="No notifications"
            hint="Grades your teachers post and deadlines you set will show up here."
          />
        </div>
      ) : (
        <div className="stack">
          {items.map((n) => {
            const look = categoryLook(n.category);
            return (
              <article
                className={`tile ${n.isRead ? '' : 'clickable'}`}
                key={n.id}
                onClick={n.isRead ? undefined : () => markRead(n.id)}
                style={
                  n.isRead
                    ? { opacity: 0.72 }
                    : { borderColor: 'var(--navy-200)', background: 'var(--surface)' }
                }
              >
                <div className={`rail ${look.rail}`} />
                <div
                  style={{
                    width: 34,
                    height: 34,
                    borderRadius: 9,
                    background: 'var(--navy-050)',
                    color: 'var(--navy-600)',
                    display: 'grid',
                    placeItems: 'center',
                    flex: 'none',
                  }}
                >
                  {look.icon}
                </div>

                <div className="item-body">
                  <div className="row-between wrap" style={{ gap: 8 }}>
                    <div className="row" style={{ gap: 7 }}>
                      <h3 className="h3">{n.title}</h3>
                      {!n.isRead && (
                        <span
                          style={{
                            width: 7,
                            height: 7,
                            borderRadius: '50%',
                            background: 'var(--danger)',
                            flex: 'none',
                          }}
                          aria-label="Unread"
                        />
                      )}
                    </div>
                    <div className="row" style={{ gap: 7 }}>
                      <Badge tone={look.badge}>{n.category}</Badge>
                      <span className="tiny dim">{timeAgo(n.createdAt)}</span>
                    </div>
                  </div>
                  <p className="small muted" style={{ marginTop: 3 }}>
                    {n.body}
                  </p>
                  {!n.isRead && (
                    <div className="tiny dim" style={{ marginTop: 6 }}>
                      Click to mark as read
                    </div>
                  )}
                </div>
              </article>
            );
          })}
        </div>
      )}
    </>
  );
}
