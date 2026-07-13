import {
  Bookmark,
  Clock,
  Download,
  ExternalLink,
  FileText,
  Library,
  Search,
  Video,
} from 'lucide-react';
import { useEffect, useState, type ReactNode } from 'react';
import { api } from '../../api/client';
import type { Resource } from '../../api/types';
import { PageHead } from '../../components/Shell';
import { Badge, EmptyState, ErrorBanner, Skeleton } from '../../components/ui';
import { useAsync } from '../../hooks/useAsync';
import { timeAgo } from '../../lib/format';

type Tab = 'all' | 'bookmarked' | 'downloaded' | 'recent';

const TABS: { key: Tab; label: string; icon: ReactNode }[] = [
  { key: 'all', label: 'All', icon: <Library size={14} /> },
  { key: 'bookmarked', label: 'Bookmarked', icon: <Bookmark size={14} /> },
  { key: 'downloaded', label: 'Downloaded', icon: <Download size={14} /> },
  { key: 'recent', label: 'Recent', icon: <Clock size={14} /> },
];

function typeIcon(type: string) {
  const t = type.toLowerCase();
  if (t.includes('video')) return <Video size={16} />;
  if (t.includes('link') || t.includes('web')) return <ExternalLink size={16} />;
  return <FileText size={16} />;
}

export function ResourcesPage() {
  const [tab, setTab] = useState<Tab>('all');
  const [subject, setSubject] = useState('All');
  const [search, setSearch] = useState('');
  const [debounced, setDebounced] = useState('');

  // Search is server-side; debounce so a keystroke isn't a request.
  useEffect(() => {
    const id = setTimeout(() => setDebounced(search), 250);
    return () => clearTimeout(id);
  }, [search]);

  // The subject tiles must count the whole library, not the filtered view —
  // otherwise picking a subject would zero out every other count.
  const all = useAsync(() => api.getResources(), []);

  const list = useAsync(
    () =>
      api.getResources({
        subject,
        search: debounced,
        bookmarked: tab === 'bookmarked',
        downloaded: tab === 'downloaded',
        recent: tab === 'recent',
      }),
    [tab, subject, debounced],
  );

  const library = all.data ?? [];
  const subjects = ['All', ...Array.from(new Set(library.map((r) => r.subject))).sort()];
  const items = list.data ?? [];

  /** Apply the server's updated row in place — both views must agree. */
  function apply(updated: Resource) {
    list.set((list.data ?? []).map((r) => (r.id === updated.id ? updated : r)));
    all.set((all.data ?? []).map((r) => (r.id === updated.id ? updated : r)));
  }

  async function toggleBookmark(r: Resource) {
    apply(await api.toggleBookmark(r.id));
  }

  async function toggleDownload(r: Resource) {
    apply(await api.toggleDownload(r.id));
  }

  async function open(r: Resource) {
    // Stamp "opened" first so the Recent tab and the activity feed both see it,
    // then hand off to the browser.
    try {
      apply(await api.openResource(r.id));
    } finally {
      if (r.url && r.url !== '#') window.open(r.url, '_blank', 'noopener,noreferrer');
    }
  }

  return (
    <>
      <PageHead title="Resources" subtitle="Notes, slides, videos and past papers." />

      {(list.error ?? all.error) && (
        <ErrorBanner error={(list.error ?? all.error)!} onRetry={list.reload} />
      )}

      <div className="row wrap" style={{ gap: 8, marginBottom: 14 }}>
        {TABS.map((t) => (
          <button
            key={t.key}
            className={`chip ${tab === t.key ? 'on' : ''}`}
            onClick={() => setTab(t.key)}
          >
            <span className="row" style={{ gap: 6 }}>
              {t.icon}
              {t.label}
            </span>
          </button>
        ))}
      </div>

      <div className="row wrap" style={{ gap: 10, marginBottom: 16 }}>
        <div className="search">
          <Search size={16} />
          <input
            className="input"
            placeholder="Search titles, subjects, types…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
          />
        </div>
        <select
          className="select"
          style={{ width: 190 }}
          value={subject}
          onChange={(e) => setSubject(e.target.value)}
          aria-label="Filter by subject"
        >
          {subjects.map((s) => (
            <option key={s} value={s}>
              {s === 'All' ? 'All subjects' : s}
              {s !== 'All' && ` (${library.filter((r) => r.subject === s).length})`}
            </option>
          ))}
        </select>
      </div>

      {list.loading && !list.data ? (
        <div className="grid cols-2">
          <Skeleton height={110} />
          <Skeleton height={110} />
          <Skeleton height={110} />
          <Skeleton height={110} />
        </div>
      ) : items.length === 0 ? (
        <div className="card">
          <EmptyState
            icon={<Library size={22} />}
            title={
              tab === 'bookmarked'
                ? 'No bookmarks yet'
                : tab === 'downloaded'
                  ? 'Nothing downloaded'
                  : tab === 'recent'
                    ? 'Nothing opened yet'
                    : 'No resources found'
            }
            hint={
              debounced
                ? `Nothing matches "${debounced}".`
                : tab === 'all'
                  ? 'The library is empty.'
                  : 'Open or save a resource and it shows up here.'
            }
          />
        </div>
      ) : (
        <div className="grid cols-2">
          {items.map((r) => (
            <article className="tile" key={r.id}>
              <div
                style={{
                  width: 38,
                  height: 38,
                  borderRadius: 10,
                  background: 'var(--navy-050)',
                  color: 'var(--navy-600)',
                  display: 'grid',
                  placeItems: 'center',
                  flex: 'none',
                }}
              >
                {typeIcon(r.type)}
              </div>

              <div className="item-body">
                <div className="row wrap" style={{ gap: 6 }}>
                  <Badge tone="badge-neutral">{r.subject}</Badge>
                  <Badge tone="badge-teal">{r.type}</Badge>
                </div>
                <h3 className="h3" style={{ marginTop: 6 }}>
                  {r.title}
                </h3>
                {r.description && (
                  <p className="small muted" style={{ marginTop: 3 }}>
                    {r.description}
                  </p>
                )}
                {r.lastOpenedAt && (
                  <div className="tiny dim row" style={{ gap: 4, marginTop: 6 }}>
                    <Clock size={11} />
                    Opened {timeAgo(r.lastOpenedAt)}
                  </div>
                )}

                <div className="row" style={{ gap: 7, marginTop: 11 }}>
                  <button className="btn btn-primary btn-sm" onClick={() => open(r)}>
                    <ExternalLink size={14} />
                    Open
                  </button>
                  <div className="spacer" />
                  <button
                    className={`icon-btn ${r.isBookmarked ? 'on' : ''}`}
                    style={{ width: 32, height: 32 }}
                    onClick={() => toggleBookmark(r)}
                    aria-label={r.isBookmarked ? 'Remove bookmark' : 'Bookmark'}
                    title={r.isBookmarked ? 'Bookmarked' : 'Bookmark'}
                  >
                    <Bookmark size={15} fill={r.isBookmarked ? 'currentColor' : 'none'} />
                  </button>
                  <button
                    className={`icon-btn ${r.isDownloaded ? 'on' : ''}`}
                    style={{ width: 32, height: 32 }}
                    onClick={() => toggleDownload(r)}
                    aria-label={r.isDownloaded ? 'Mark as not downloaded' : 'Mark as downloaded'}
                    title={r.isDownloaded ? 'Downloaded' : 'Mark downloaded'}
                  >
                    <Download size={15} />
                  </button>
                </div>
              </div>
            </article>
          ))}
        </div>
      )}
    </>
  );
}
