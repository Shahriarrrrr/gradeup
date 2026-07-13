/**
 * Charts drawn as plain SVG. No chart library: the palette, the type scale and
 * the tick logic are the same ones the rest of the app uses, which is the whole
 * point — a library would bring its own defaults to fight with.
 */

interface Point {
  label: string;
  value: number;
}

/** GPA over trimesters. Fixed 0–4 scale, so the shape means something. */
export function GpaTrend({
  points,
  target,
  height = 190,
}: {
  points: Point[];
  target?: number;
  height?: number;
}) {
  if (points.length === 0) return null;

  const w = 640;
  const h = height;
  const pad = { top: 14, right: 14, bottom: 26, left: 30 };
  const innerW = w - pad.left - pad.right;
  const innerH = h - pad.top - pad.bottom;

  const max = 4;
  const min = 2; // GPAs live in the top half; showing 0–4 wastes the canvas
  const x = (i: number) =>
    pad.left + (points.length === 1 ? innerW / 2 : (i / (points.length - 1)) * innerW);
  const y = (v: number) =>
    pad.top + innerH - ((Math.max(min, Math.min(max, v)) - min) / (max - min)) * innerH;

  const line = points.map((p, i) => `${i === 0 ? 'M' : 'L'} ${x(i)} ${y(p.value)}`).join(' ');
  const area = `${line} L ${x(points.length - 1)} ${pad.top + innerH} L ${x(0)} ${
    pad.top + innerH
  } Z`;

  const ticks = [2, 2.5, 3, 3.5, 4];

  return (
    <svg
      viewBox={`0 0 ${w} ${h}`}
      style={{ width: '100%', height: 'auto', display: 'block' }}
      role="img"
      aria-label="GPA by trimester"
    >
      <defs>
        <linearGradient id="gpaFill" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="var(--navy-700)" stopOpacity="0.16" />
          <stop offset="100%" stopColor="var(--navy-700)" stopOpacity="0" />
        </linearGradient>
      </defs>

      {ticks.map((t) => (
        <g key={t}>
          <line
            x1={pad.left}
            x2={w - pad.right}
            y1={y(t)}
            y2={y(t)}
            stroke="var(--line)"
            strokeWidth="1"
          />
          <text x={4} y={y(t) + 3.5} fontSize="10" fill="var(--ink-3)">
            {t.toFixed(1)}
          </text>
        </g>
      ))}

      {target !== undefined && target >= min && target <= max && (
        <>
          <line
            x1={pad.left}
            x2={w - pad.right}
            y1={y(target)}
            y2={y(target)}
            stroke="var(--gold)"
            strokeWidth="1.5"
            strokeDasharray="5 4"
          />
          <text
            x={w - pad.right}
            y={y(target) - 5}
            fontSize="10"
            fontWeight="600"
            fill="var(--gold)"
            textAnchor="end"
          >
            target {target.toFixed(2)}
          </text>
        </>
      )}

      <path d={area} fill="url(#gpaFill)" />
      <path
        d={line}
        fill="none"
        stroke="var(--navy-700)"
        strokeWidth="2.5"
        strokeLinecap="round"
        strokeLinejoin="round"
      />

      {points.map((p, i) => (
        <g key={p.label}>
          <circle cx={x(i)} cy={y(p.value)} r="4" fill="#fff" stroke="var(--navy-700)" strokeWidth="2.5" />
          <text
            x={x(i)}
            y={h - 8}
            fontSize="10"
            fill="var(--ink-3)"
            textAnchor="middle"
          >
            {p.label}
          </text>
          <title>{`${p.label}: ${p.value.toFixed(2)}`}</title>
        </g>
      ))}
    </svg>
  );
}

/** Credits completed, as a ring. */
export function ProgressRing({
  value,
  size = 132,
  stroke = 12,
  caption,
  sub,
}: {
  value: number;
  size?: number;
  stroke?: number;
  caption: string;
  sub?: string;
}) {
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  const pct = Math.max(0, Math.min(100, value));
  const dash = (pct / 100) * c;

  return (
    <div style={{ display: 'grid', placeItems: 'center', gap: 6 }}>
      <div style={{ position: 'relative', width: size, height: size }}>
        <svg width={size} height={size} style={{ transform: 'rotate(-90deg)' }}>
          <circle
            cx={size / 2}
            cy={size / 2}
            r={r}
            fill="none"
            stroke="var(--navy-100)"
            strokeWidth={stroke}
          />
          <circle
            cx={size / 2}
            cy={size / 2}
            r={r}
            fill="none"
            stroke="var(--navy-700)"
            strokeWidth={stroke}
            strokeDasharray={`${dash} ${c - dash}`}
            strokeLinecap="round"
            style={{ transition: 'stroke-dasharray 0.6s ease' }}
          />
        </svg>
        <div
          style={{
            position: 'absolute',
            inset: 0,
            display: 'grid',
            placeItems: 'center',
            textAlign: 'center',
          }}
        >
          <div>
            <div className="stat-value">{Math.round(pct)}%</div>
            {sub && <div className="tiny dim">{sub}</div>}
          </div>
        </div>
      </div>
      <div className="small muted">{caption}</div>
    </div>
  );
}

/** Grade distribution. Bars are coloured by what the grade means, not by index. */
export function GradeBars({ data }: { data: { grade: string; count: number }[] }) {
  const max = Math.max(1, ...data.map((d) => d.count));
  const colour = (grade: string) => {
    const l = grade[0];
    if (l === 'A') return 'var(--success)';
    if (l === 'B') return 'var(--navy-500)';
    if (l === 'C') return 'var(--warn)';
    return 'var(--danger)';
  };

  return (
    <div style={{ display: 'flex', alignItems: 'flex-end', gap: 10, height: 150 }}>
      {data.map((d) => (
        <div
          key={d.grade}
          style={{
            flex: 1,
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            gap: 6,
            height: '100%',
            justifyContent: 'flex-end',
          }}
          title={`${d.count} course${d.count === 1 ? '' : 's'} at ${d.grade}`}
        >
          <div className="tiny mono muted">{d.count || ''}</div>
          <div
            style={{
              width: '100%',
              maxWidth: 40,
              height: `${(d.count / max) * 100}%`,
              minHeight: d.count ? 6 : 2,
              background: d.count ? colour(d.grade) : 'var(--line)',
              borderRadius: '6px 6px 3px 3px',
              transition: 'height 0.5s ease',
            }}
          />
          <div className="tiny" style={{ fontWeight: 600, color: 'var(--ink-2)' }}>
            {d.grade}
          </div>
        </div>
      ))}
    </div>
  );
}

/** Seven-day mood strip. */
export function MoodStrip({
  entries,
}: {
  entries: { mood: string; emoji: string; date: string }[];
}) {
  const tone: Record<string, string> = {
    excellent: 'var(--success)',
    good: 'var(--navy-500)',
    okay: 'var(--warn)',
    bad: 'var(--danger)',
  };
  return (
    <div style={{ display: 'flex', gap: 6 }}>
      {entries.map((e, i) => (
        <div
          key={i}
          title={`${e.date} — ${e.mood}`}
          style={{
            flex: 1,
            display: 'grid',
            placeItems: 'center',
            gap: 4,
          }}
        >
          <div style={{ fontSize: 18 }}>{e.emoji}</div>
          <div
            style={{
              height: 4,
              width: '100%',
              borderRadius: 2,
              background: tone[e.mood] ?? 'var(--line)',
            }}
          />
        </div>
      ))}
    </div>
  );
}
