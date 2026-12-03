// Screen 3.2 (spec 9.4, 9.7): the course list. Filters and sorting go to usp_Course_Search through
// GET /api/courses, because WHERE and ORDER BY live in the procedure; the table only pages the rows
// it got back. Each row opens the dialog of screen 3.1 (Edit), deletes through usp_Course_Delete,
// and changes Status quickly through PATCH /api/courses/:id/status, which keeps the Description that
// the list rows do not carry. A failed action shows the message of the procedure and reloads the list.
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { App as AntApp, Button, Input, Popconfirm, Select, Space, Table, Tooltip, TreeSelect, Typography } from 'antd';
import { api } from '../api.js';
import { useActingAs } from '../ActingAs.jsx';
import { categoryTree } from '../categories.js';
import ErrorAlert from '../components/ErrorAlert.jsx';
import StatusBadge from '../components/StatusBadge.jsx';
import { DELETE_RULE, LEVELS, allowedStatuses } from '../courseRules.js';
import CourseFormModal from './CourseFormModal.jsx';

const STATUSES = ['Draft', 'In Review', 'Needs Fixes', 'Live', 'Unpublished'];

// The order usp_Course_Search uses when sortBy and sortDir are not given (spec 8.4).
const DEFAULT_SORT = { by: 'CreatedAt', dir: 'DESC' };

const NO_ACTOR = 'Choose an instructor in Acting as first.';

// The toast for each action that the dialog of screen 3.1 reports through onSaved.
const SAVED_MESSAGES = {
  created: (id) => `Course ${id} was created as a Draft.`,
  saved: (id) => `Course ${id} was saved.`,
  deleted: (id) => `Course ${id} was deleted.`,
};

// The table pages the rows of usp_Course_Search in the browser (spec 9.4).
const PAGE_SIZE = 10;

// Waits until typing stops, so the keyword box does not call the API on every key.
function useDebounced(value, delay) {
  const [debounced, setDebounced] = useState(value);
  useEffect(() => {
    const timer = setTimeout(() => setDebounced(value), delay);
    return () => clearTimeout(timer);
  }, [value, delay]);
  return debounced;
}

// "2026-09-05T08:00:00" from the API is the stored wall clock (spec 9.2); the date part is enough here.
function day(value) {
  return value ? value.slice(0, 10) : null;
}

const muted = (text) => <Typography.Text type="secondary">{text}</Typography.Text>;

export default function CourseListPage() {
  const { message, notification } = AntApp.useApp();
  const { instructorId } = useActingAs();
  const noActor = instructorId === null;

  const [keywordInput, setKeywordInput] = useState('');
  const keyword = useDebounced(keywordInput.trim(), 300);
  const [categoryId, setCategoryId] = useState(null);
  const [level, setLevel] = useState(null);
  const [status, setStatus] = useState(null);
  const [sort, setSort] = useState(DEFAULT_SORT);
  const [page, setPage] = useState(1);

  const [rows, setRows] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [categories, setCategories] = useState([]);
  // Its own state, so a later successful /courses call does not wipe it (review 3 Dec 2026, U4).
  const [categoryError, setCategoryError] = useState(null);
  const [busyId, setBusyId] = useState(null);
  // The row whose Edit is fetching the full course; apart from busyId, which the row actions use.
  const [editLoadingId, setEditLoadingId] = useState(null);
  const [dialog, setDialog] = useState({ open: false, course: null });

  // Only the answer of the latest request is shown, whatever order the answers arrive in.
  const lastRequest = useRef(0);
  const load = useCallback(async () => {
    const request = ++lastRequest.current;
    setLoading(true);
    try {
      const result = await api('/courses', {
        query: { keyword, categoryId, level, status, sortBy: sort.by, sortDir: sort.dir },
      });
      if (request === lastRequest.current) {
        setRows(result);
        setError(null);
        // After a delete the last page may be gone; stay on the last page that still has rows.
        setPage((current) => Math.min(current, Math.max(1, Math.ceil(result.length / PAGE_SIZE))));
      }
    } catch (err) {
      if (request === lastRequest.current) {
        setRows([]);
        setError(err);
      }
    } finally {
      if (request === lastRequest.current) setLoading(false);
    }
  }, [keyword, categoryId, level, status, sort]);

  useEffect(() => { load(); }, [load]);
  useEffect(() => { setPage(1); }, [keyword, categoryId, level, status]);

  useEffect(() => {
    let active = true;
    api('/lookups/categories')
      .then((result) => { if (active) { setCategories(result); setCategoryError(null); } })
      .catch((err) => { if (active) setCategoryError(err); });
    return () => { active = false; };
  }, []);

  const tree = useMemo(() => categoryTree(categories, { parentsSelectable: true }), [categories]);
  const filtered = keywordInput.trim() !== '' || categoryId !== null || level !== null || status !== null;

  const clearFilters = () => {
    setKeywordInput('');
    setCategoryId(null);
    setLevel(null);
    setStatus(null);
  };

  const showError = (err) => {
    notification.error({
      title: err.message,
      description: err.code === undefined ? undefined : `Code: ${err.code}`,
      duration: 8,
    });
  };

  // Every row action ends with a fresh list, after a success and after a failure alike.
  const runRowAction = async (courseId, action, success) => {
    setBusyId(courseId);
    try {
      await action();
      message.success(success);
    } catch (err) {
      showError(err);
    } finally {
      setBusyId(null);
      load();
    }
  };

  const changeStatus = (row, next) => runRowAction(
    row.CourseID,
    () => api(`/courses/${row.CourseID}/status`, { method: 'PATCH', body: { status: next, actorInstructorId: instructorId } }),
    `Course ${row.CourseID} is now ${next}.`,
  );

  const deleteCourse = (row) => runRowAction(
    row.CourseID,
    () => api(`/courses/${row.CourseID}`, { method: 'DELETE', query: { actorId: instructorId } }),
    `Course ${row.CourseID} was deleted.`,
  );

  // The list rows carry no Description, so the dialog gets the full row first. Only the latest Edit
  // click may open the dialog: an older answer that arrives late is dropped, and so is one that
  // arrives after New course opened the dialog (review of 3 Dec 2026, finding U6).
  const lastEdit = useRef(0);
  const openEdit = async (row) => {
    const request = ++lastEdit.current;
    setEditLoadingId(row.CourseID);
    try {
      const course = await api(`/courses/${row.CourseID}`);
      if (request === lastEdit.current) setDialog({ open: true, course });
    } catch (err) {
      if (request === lastEdit.current) {
        showError(err);
        load();
      }
    } finally {
      if (request === lastEdit.current) setEditLoadingId(null);
    }
  };

  const openNew = () => {
    lastEdit.current += 1;
    setEditLoadingId(null);
    setDialog({ open: true, course: null });
  };

  const onSaved = ({ action, courseId }) => {
    setDialog({ open: false, course: null });
    message.success(SAVED_MESSAGES[action](courseId));
    load();
  };

  // The table shows the order the procedure returned; a header click asks the procedure again.
  const sortOrder = (column) => (sort.by === column ? (sort.dir === 'ASC' ? 'ascend' : 'descend') : null);
  const sortable = (column) => ({ key: column, sorter: true, sortOrder: sortOrder(column) });
  const onTableChange = (pagination, filters, sorter) => {
    setPage(pagination.current);
    const next = sorter.order
      ? { by: sorter.columnKey, dir: sorter.order === 'ascend' ? 'ASC' : 'DESC' }
      : DEFAULT_SORT;
    if (next.by !== sort.by || next.dir !== sort.dir) setSort(next);
  };

  const columns = [
    { title: 'ID', dataIndex: 'CourseID', width: 64 },
    {
      // Like a Udemy course card: title, subtitle, then category and owner in small grey text.
      title: 'Course',
      ...sortable('Title'),
      render: (_, row) => (
        <div style={{ minWidth: 260 }}>
          <Typography.Text strong>{row.Title}</Typography.Text>
          {row.Subtitle && <div><Typography.Text type="secondary" style={{ fontSize: 13 }}>{row.Subtitle}</Typography.Text></div>}
          <div className="course-meta">
            {row.ParentCategoryName ? `${row.ParentCategoryName} › ${row.CategoryName}` : row.CategoryName}
            {' · '}
            {row.OwnerID === null ? 'No owner' : `${row.OwnerName} (#${row.OwnerID})`}
          </div>
        </div>
      ),
    },
    { title: 'Level', ...sortable('Level'), render: (_, row) => row.Level ?? muted('Not set') },
    { title: 'Language', dataIndex: 'Language' },
    {
      title: 'Status',
      ...sortable('Status'),
      render: (_, row) => {
        const moves = allowedStatuses(row.Status).filter((next) => next !== row.Status);
        return (
          <Space size={8} wrap={false}>
            <StatusBadge status={row.Status} />
            {moves.length > 0 && (
              <Tooltip title={noActor ? NO_ACTOR : undefined}>
                <Select
                  size="small"
                  aria-label={`Change status of course ${row.CourseID}`}
                  placeholder="Change"
                  value={null}
                  disabled={noActor || busyId === row.CourseID}
                  options={moves.map((next) => ({ value: next, label: `Move to ${next}` }))}
                  onChange={(next) => changeStatus(row, next)}
                  popupMatchSelectWidth={false}
                  style={{ width: 96 }}
                />
              </Tooltip>
            )}
          </Space>
        );
      },
    },
    { title: 'Created', ...sortable('CreatedAt'), className: 'nowrap', render: (_, row) => day(row.CreatedAt) },
    { title: 'Published', ...sortable('PublishedAt'), className: 'nowrap', render: (_, row) => day(row.PublishedAt) ?? muted('Not yet') },
    {
      title: 'Actions',
      render: (_, row) => (
        <Space size={8} wrap={false}>
          <Button size="small" onClick={() => openEdit(row)} loading={editLoadingId === row.CourseID} disabled={busyId === row.CourseID}>Edit</Button>
          <Popconfirm
            title={`Delete course ${row.CourseID}?`}
            description={<div style={{ maxWidth: 320 }}>{DELETE_RULE}</div>}
            okText="Delete"
            okButtonProps={{ danger: true }}
            onConfirm={() => deleteCourse(row)}
            disabled={noActor}
            // The last column sits at the right edge, so the box opens above and to the left.
            placement="topRight"
          >
            <Tooltip title={noActor ? NO_ACTOR : undefined}>
              <Button size="small" danger disabled={noActor || busyId === row.CourseID}>Delete</Button>
            </Tooltip>
          </Popconfirm>
        </Space>
      ),
    },
  ];

  return (
    <>
      <Space wrap style={{ width: '100%', justifyContent: 'space-between', marginBottom: 8 }}>
        <Typography.Title level={3} style={{ margin: 0 }}>Courses</Typography.Title>
        <Tooltip title={noActor ? NO_ACTOR : undefined}>
          <Button type="primary" disabled={noActor} onClick={openNew}>
            New course
          </Button>
        </Tooltip>
      </Space>
      <Typography.Paragraph type="secondary">
        Search, filter and sort run in the database (usp_Course_Search). Pick a top level category to include all of its subcategories.
      </Typography.Paragraph>

      {/* Filter bar after the Udemy search page (spec 9.7): a fully rounded search box and rounded pickers in one row. */}
      <div className="filter-bar">
        <Input
          aria-label="Search courses"
          className="pill"
          allowClear
          placeholder="Search title or subtitle"
          value={keywordInput}
          onChange={(event) => setKeywordInput(event.target.value)}
          style={{ flex: '2 1 260px' }}
        />
        <TreeSelect
          aria-label="Category"
          className="pill"
          allowClear
          placeholder="Category"
          treeData={tree}
          treeDefaultExpandAll
          treeNodeLabelProp="path"
          // Seven categories need no virtual list; without it antd stops warning about scrollTo.
          virtual={false}
          showSearch={{ treeNodeFilterProp: 'title' }}
          value={categoryId ?? undefined}
          onChange={(value) => setCategoryId(value ?? null)}
          popupMatchSelectWidth={false}
          style={{ flex: '1 1 200px' }}
        />
        <Select
          aria-label="Level"
          className="pill"
          allowClear
          placeholder="Level"
          value={level ?? undefined}
          onChange={(value) => setLevel(value ?? null)}
          options={LEVELS.map((value) => ({ value, label: value }))}
          style={{ flex: '1 1 150px' }}
        />
        <Select
          aria-label="Status"
          className="pill"
          allowClear
          placeholder="Status"
          value={status ?? undefined}
          onChange={(value) => setStatus(value ?? null)}
          options={STATUSES.map((value) => ({ value, label: value }))}
          style={{ flex: '1 1 150px' }}
        />
        <Button type="link" onClick={clearFilters} disabled={!filtered} style={{ fontWeight: 700 }}>
          Clear filters
        </Button>
      </div>

      <ErrorAlert error={categoryError} style={{ marginBottom: 16 }} />
      <ErrorAlert error={error} style={{ marginBottom: 16 }} />
      <Table
        rowKey="CourseID"
        columns={columns}
        dataSource={rows}
        loading={loading}
        onChange={onTableChange}
        // Never back to "no order": a third click turns the order around again.
        sortDirections={['ascend', 'descend', 'ascend']}
        showSorterTooltip={false}
        pagination={{ current: page, pageSize: PAGE_SIZE, hideOnSinglePage: true, showSizeChanger: false }}
        locale={{
          emptyText: filtered
            ? <span>No course matches these filters. <Button type="link" onClick={clearFilters} style={{ padding: 0 }}>Clear filters</Button></span>
            : 'No courses yet. Choose Acting as, then New course.',
        }}
        scroll={{ x: 1000 }}
      />
      <CourseFormModal
        open={dialog.open}
        course={dialog.course}
        onClose={() => setDialog({ open: false, course: null })}
        onSaved={onSaved}
        onError={() => load()}
      />
    </>
  );
}
