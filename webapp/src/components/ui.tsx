import { AlertTriangle, Inbox, Loader2, RefreshCw, X } from 'lucide-react';
import type { ButtonHTMLAttributes, ReactNode } from 'react';
import { useEffect } from 'react';

export function Card({
  title,
  icon,
  action,
  children,
  className = '',
  padded = true,
}: {
  title?: ReactNode;
  icon?: ReactNode;
  action?: ReactNode;
  children: ReactNode;
  className?: string;
  padded?: boolean;
}) {
  return (
    <section className={`card ${className}`} style={padded ? undefined : { padding: 0 }}>
      {title && (
        <header className="card-head" style={padded ? undefined : { padding: '18px 18px 0' }}>
          <h2 className="card-title">
            {icon}
            {title}
          </h2>
          {action}
        </header>
      )}
      {children}
    </section>
  );
}

export function Stat({
  icon,
  value,
  label,
  tone = 'navy',
  foot,
}: {
  icon: ReactNode;
  value: ReactNode;
  label: string;
  tone?: 'navy' | 'success' | 'warn' | 'danger' | 'gold' | 'teal' | 'violet';
  foot?: ReactNode;
}) {
  const tones: Record<string, { bg: string; fg: string }> = {
    navy: { bg: 'var(--navy-100)', fg: 'var(--navy-700)' },
    success: { bg: 'var(--success-bg)', fg: 'var(--success)' },
    warn: { bg: 'var(--warn-bg)', fg: 'var(--warn)' },
    danger: { bg: 'var(--danger-bg)', fg: 'var(--danger)' },
    gold: { bg: 'var(--gold-bg)', fg: 'var(--gold)' },
    teal: { bg: 'var(--teal-bg)', fg: 'var(--teal)' },
    violet: { bg: 'var(--violet-bg)', fg: 'var(--violet)' },
  };
  const t = tones[tone];
  return (
    <div className="stat">
      <div className="stat-icon" style={{ background: t.bg, color: t.fg }}>
        {icon}
      </div>
      <div>
        <div className="stat-value">{value}</div>
        <div className="stat-label">{label}</div>
      </div>
      {foot}
    </div>
  );
}

type ButtonProps = ButtonHTMLAttributes<HTMLButtonElement> & {
  variant?: 'primary' | 'outline' | 'ghost' | 'danger';
  size?: 'md' | 'sm';
  busy?: boolean;
  block?: boolean;
};

export function Button({
  variant = 'primary',
  size = 'md',
  busy = false,
  block = false,
  children,
  className = '',
  disabled,
  ...rest
}: ButtonProps) {
  return (
    <button
      className={`btn btn-${variant} ${size === 'sm' ? 'btn-sm' : ''} ${
        block ? 'btn-block' : ''
      } ${className}`}
      disabled={disabled || busy}
      {...rest}
    >
      {busy && <Loader2 size={15} className="spin" />}
      {children}
    </button>
  );
}

export function Badge({
  tone = '',
  children,
}: {
  tone?: string;
  children: ReactNode;
}) {
  return <span className={`badge ${tone}`}>{children}</span>;
}

export function Switch({
  checked,
  onChange,
  label,
}: {
  checked: boolean;
  onChange: (next: boolean) => void;
  label: string;
}) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={checked}
      aria-label={label}
      className={`switch ${checked ? 'on' : ''}`}
      onClick={() => onChange(!checked)}
    />
  );
}

export function ProgressBar({
  value,
  tone = '',
  onNavy = false,
}: {
  value: number;
  tone?: string;
  onNavy?: boolean;
}) {
  return (
    <div className={`bar ${onNavy ? 'on-navy' : ''}`}>
      <div
        className={`bar-fill ${tone}`}
        style={{ width: `${Math.max(0, Math.min(100, value))}%` }}
      />
    </div>
  );
}

export function Spinner({ label }: { label?: string }) {
  return (
    <div className="empty">
      <Loader2 size={22} className="spin" />
      {label && <span className="small">{label}</span>}
    </div>
  );
}

export function Skeleton({ height = 90 }: { height?: number }) {
  return <div className="skeleton" style={{ height }} />;
}

export function EmptyState({
  icon,
  title,
  hint,
  action,
}: {
  icon?: ReactNode;
  title: string;
  hint?: string;
  action?: ReactNode;
}) {
  return (
    <div className="empty">
      <div className="empty-icon">{icon ?? <Inbox size={22} />}</div>
      <div className="h3">{title}</div>
      {hint && <div className="small">{hint}</div>}
      {action && <div style={{ marginTop: 8 }}>{action}</div>}
    </div>
  );
}

/** The offline banner: never let a dead connection look like empty data. */
export function ErrorBanner({ error, onRetry }: { error: Error; onRetry?: () => void }) {
  return (
    <div className="banner">
      <AlertTriangle size={18} style={{ flex: 'none' }} />
      <span style={{ flex: 1 }}>{error.message}</span>
      {onRetry && (
        <Button variant="outline" size="sm" onClick={onRetry}>
          <RefreshCw size={14} />
          Retry
        </Button>
      )}
    </div>
  );
}

export function Modal({
  title,
  onClose,
  children,
  footer,
}: {
  title: string;
  onClose: () => void;
  children: ReactNode;
  footer?: ReactNode;
}) {
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKey);
    document.body.style.overflow = 'hidden';
    return () => {
      window.removeEventListener('keydown', onKey);
      document.body.style.overflow = '';
    };
  }, [onClose]);

  return (
    <div className="overlay" onMouseDown={onClose} role="dialog" aria-modal="true">
      <div className="modal" onMouseDown={(e) => e.stopPropagation()}>
        <header className="modal-head">
          <h2 className="h2">{title}</h2>
          <button className="icon-btn" onClick={onClose} aria-label="Close">
            <X size={17} />
          </button>
        </header>
        {children}
        {footer && <footer className="modal-foot">{footer}</footer>}
      </div>
    </div>
  );
}

export function Field({
  label,
  children,
}: {
  label: string;
  children: ReactNode;
}) {
  return (
    <label className="field">
      <span className="label">{label}</span>
      {children}
    </label>
  );
}
