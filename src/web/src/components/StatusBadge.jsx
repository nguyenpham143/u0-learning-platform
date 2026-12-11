// Course status as a flat badge (spec 9.7), shown in the edit dialog of screen 3.1 and ready for
// the course list of screen 3.2. Colours come from STATUS_BADGE in src/theme.js.
import { STATUS_BADGE } from '../theme.js';

export default function StatusBadge({ status }) {
  if (!status) return null;
  const look = STATUS_BADGE[status] ?? STATUS_BADGE.Draft;
  return (
    <span
      className="status-badge"
      style={{ background: look.background, color: look.color, borderColor: look.border ?? look.background }}
    >
      {status}
    </span>
  );
}
