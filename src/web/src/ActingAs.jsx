// The "Acting as instructor" picker of the top bar (spec 9.3). The app has no sign in, so every
// insert, update, delete and status change sends this instructor to the procedures, which check
// the rights (51012, 51013, 51034). Screens 3.1 and 3.2 read it through useActingAs().
import { createContext, useContext, useEffect, useMemo, useState } from 'react';
import { Select } from 'antd';
import { api } from './api.js';

const ActingAsContext = createContext(null);

// Kept in the browser only so a reload keeps the choice; the app works the same without it.
const STORAGE_KEY = 'hcmut-learning.actingInstructorId';

function readStored() {
  try {
    const value = Number(window.localStorage.getItem(STORAGE_KEY));
    return Number.isInteger(value) && value > 0 ? value : null;
  } catch {
    return null;
  }
}

function writeStored(id) {
  try {
    if (id === null) window.localStorage.removeItem(STORAGE_KEY);
    else window.localStorage.setItem(STORAGE_KEY, String(id));
  } catch {
    // Private windows may block storage; the choice then lasts until the page reloads.
  }
}

export function ActingAsProvider({ children }) {
  const [instructors, setInstructors] = useState([]);
  const [instructorId, setInstructorIdState] = useState(readStored);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    let active = true;
    api('/lookups/instructors')
      .then((rows) => {
        if (!active) return;
        setInstructors(rows);
        // A stored instructor that is no longer in the database is dropped.
        setInstructorIdState((id) => (rows.some((row) => row.UserID === id) ? id : null));
      })
      .catch((err) => { if (active) setError(err); })
      .finally(() => { if (active) setLoading(false); });
    return () => { active = false; };
  }, []);

  const value = useMemo(() => {
    const setInstructorId = (id) => {
      const next = id ?? null;
      setInstructorIdState(next);
      writeStored(next);
    };
    const instructor = instructors.find((row) => row.UserID === instructorId) ?? null;
    return { instructors, instructorId, instructor, setInstructorId, loading, error };
  }, [instructors, instructorId, loading, error]);

  return <ActingAsContext.Provider value={value}>{children}</ActingAsContext.Provider>;
}

export function useActingAs() {
  const value = useContext(ActingAsContext);
  if (!value) throw new Error('useActingAs must be used inside ActingAsProvider.');
  return value;
}

export function instructorLabel(row) {
  return row ? `${row.FullName} (#${row.UserID})` : '';
}

export function ActingAsPicker() {
  const { instructors, instructorId, setInstructorId, loading, error } = useActingAs();
  return (
    // The "Acting as" prefix keeps the meaning of the box visible after an instructor is chosen.
    <Select
      aria-label="Acting as instructor"
      prefix={<span style={{ color: '#595c73' }}>Acting as</span>}
      placeholder={error ? 'Instructors could not be loaded' : 'Choose an instructor'}
      status={error ? 'error' : undefined}
      title={error ? error.message : undefined}
      loading={loading}
      allowClear
      showSearch={{ optionFilterProp: 'label' }}
      value={instructorId ?? undefined}
      onChange={(id) => setInstructorId(id)}
      options={instructors.map((row) => ({ value: row.UserID, label: instructorLabel(row) }))}
      style={{ width: 320, maxWidth: '100%' }}
    />
  );
}
