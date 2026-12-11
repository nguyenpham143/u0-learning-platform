// Screen 3.3 (spec 9.5, 9.7, task B28): course statistics from usp_Course_Statistics and learner
// progress from the two functions of section 2.4, through the routes of task B32. Dates are built
// with dayjs format('YYYY-MM-DD') and sent as plain strings, so the chosen day never shifts with
// the time zone. A function cannot raise an error, so the page turns its special values (-1, -2,
// "Invalid input: ") into sentences.
import { useEffect, useMemo, useRef, useState } from 'react';
import { Alert, Button, DatePicker, InputNumber, Select, Space, Table, TreeSelect, Typography } from 'antd';
import dayjs from 'dayjs';
import { api } from '../api.js';
import { categoryTree } from '../categories.js';
import ErrorAlert from '../components/ErrorAlert.jsx';
import StatusBadge from '../components/StatusBadge.jsx';
import { COLORS } from '../theme.js';

const RATINGS = [1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5];

const day = (value) => (value ? value.format('YYYY-MM-DD') : null);

const muted = (text) => <Typography.Text type="secondary">{text}</Typography.Text>;

// Only the answer of the latest request is kept, whatever order the answers arrive in. A new
// request drops the old error and, unless keepData is set, the old data, so nothing is shown next
// to inputs it was not computed for (review of 3 Dec 2026, finding U5). The course table keeps its
// rows under the loading spinner, because they do not depend on any other input on screen.
function useLatest(load, deps, { keepData = false } = {}) {
  const [state, setState] = useState({ data: null, loading: false, error: null });
  const last = useRef(0);
  useEffect(() => {
    const request = ++last.current;
    const run = load();
    if (!run) {
      setState({ data: null, loading: false, error: null });
      return;
    }
    setState((current) => ({ data: keepData ? current.data : null, loading: true, error: null }));
    run
      .then((data) => { if (request === last.current) setState({ data, loading: false, error: null }); })
      .catch((error) => { if (request === last.current) setState({ data: null, loading: false, error }); });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps);
  return state;
}

function CourseStatistics() {
  const [categories, setCategories] = useState([]);
  const [categoryError, setCategoryError] = useState(null);
  const [categoryId, setCategoryId] = useState(null);
  const [range, setRange] = useState(null);
  const [minEnrollments, setMinEnrollments] = useState(null);
  const [minAvgRating, setMinAvgRating] = useState(null);

  useEffect(() => {
    // A failed lookup is shown, not turned into an empty list, so the user knows to reload instead
    // of reading "No data" as a fact (review by role E, 5 Dec 2026). Same pattern as CourseListPage.
    let active = true;
    api('/lookups/categories')
      .then((rows) => { if (active) { setCategories(rows); setCategoryError(null); } })
      .catch((err) => { if (active) setCategoryError(err); });
    return () => { active = false; };
  }, []);
  const tree = useMemo(() => categoryTree(categories, { parentsSelectable: true }), [categories]);

  const from = day(range?.[0]);
  const to = day(range?.[1]);
  // A start date after the end date is not sent; the procedure would answer 52011 anyway.
  const reversed = from !== null && to !== null && from > to;

  const { data, loading, error } = useLatest(
    () => (reversed ? null : api('/statistics/courses', { query: { categoryId, from, to, minEnrollments, minAvgRating } })),
    [categoryId, from, to, minEnrollments, minAvgRating, reversed],
    { keepData: true },
  );

  const filtered = categoryId !== null || range !== null || minEnrollments !== null || minAvgRating !== null;
  const clear = () => {
    setCategoryId(null);
    setRange(null);
    setMinEnrollments(null);
    setMinAvgRating(null);
  };

  const columns = [
    {
      title: 'Course',
      render: (_, row) => (
        <div style={{ minWidth: 220 }}>
          <Typography.Text strong>{row.Title}</Typography.Text>
          <div className="course-meta">{`#${row.CourseID} · ${row.CategoryName}`}</div>
        </div>
      ),
    },
    { title: 'Status', render: (_, row) => <StatusBadge status={row.Status} /> },
    { title: 'Enrollments', dataIndex: 'EnrollmentCount', align: 'right' },
    { title: 'Completed', dataIndex: 'CompletedCount', align: 'right' },
    { title: 'Completion rate', align: 'right', render: (_, row) => `${row.CompletionRate.toFixed(1)}%` },
    { title: 'Reviews', dataIndex: 'ReviewCount', align: 'right' },
    {
      // Average of visible reviews, with the star colour of Udemy course cards (spec 9.7).
      title: 'Average rating',
      className: 'nowrap',
      render: (_, row) => (row.AverageRating === null
        ? muted('No ratings')
        : <span><span style={{ color: COLORS.star }} aria-hidden="true">★ </span><strong>{row.AverageRating.toFixed(1)}</strong></span>),
    },
  ];

  return (
    <section style={{ marginBottom: 40 }}>
      <Typography.Title level={4}>Course statistics</Typography.Title>
      <Typography.Paragraph type="secondary">
        Live and unpublished courses with their enrollments in the chosen period, from usp_Course_Statistics. Sorted by average rating, then by enrollments.
      </Typography.Paragraph>
      <div className="filter-bar">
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
        <DatePicker.RangePicker
          aria-label="Enrollment period"
          className="pill"
          allowEmpty={[true, true]}
          // antd would swap a reversed range without a word; keeping it lets the page say why it
          // does not search (spec 9.5: the page blocks a start date after the end date).
          order={false}
          placeholder={['Enrolled from', 'Enrolled to']}
          value={range}
          onChange={(value) => setRange(value && (value[0] || value[1]) ? value : null)}
          style={{ flex: '2 1 280px' }}
        />
        <InputNumber
          aria-label="Min enrollments"
          className="pill"
          min={0}
          precision={0}
          placeholder="Min enrollments"
          value={minEnrollments}
          onChange={(value) => setMinEnrollments(value ?? null)}
          style={{ flex: '1 1 150px' }}
        />
        <Select
          aria-label="Min rating"
          className="pill"
          allowClear
          placeholder="Min rating"
          value={minAvgRating ?? undefined}
          onChange={(value) => setMinAvgRating(value ?? null)}
          options={RATINGS.map((value) => ({ value, label: `${value.toFixed(1)} and up` }))}
          style={{ flex: '1 1 140px' }}
        />
        <Button type="link" onClick={clear} disabled={!filtered} style={{ fontWeight: 700 }}>Clear filters</Button>
      </div>
      {reversed && (
        <Alert type="error" showIcon title="The start date is after the end date. Pick the dates again." style={{ marginBottom: 16 }} />
      )}
      <ErrorAlert error={categoryError} style={{ marginBottom: 16 }} />
      <ErrorAlert error={error} style={{ marginBottom: 16 }} />
      <Table
        rowKey="CourseID"
        columns={columns}
        dataSource={data ?? []}
        loading={loading}
        pagination={false}
        locale={{ emptyText: reversed ? 'Fix the enrollment period to see the statistics.' : 'No course has enrollments that match these filters.' }}
        scroll={{ x: 900 }}
      />
    </section>
  );
}

// fn_LearningStreakDays answers -1 for an unknown learner and -2 for a missing date (spec 8.5).
function streakSentence(value, asOf) {
  if (value === -1) return { type: 'error', text: 'This learner does not exist.' };
  if (value === -2) return { type: 'warning', text: 'Choose an As of date to count the streak.' };
  // A count only makes sense next to the date it was counted for.
  if (!asOf) return null;
  if (value === 0) return { type: 'info', text: `No streak: no lesson was completed on ${asOf} or the day before.` };
  return { type: 'success', text: `${value} ${value === 1 ? 'day' : 'days'} in a row with at least one completed lesson, up to ${asOf}.` };
}

// fn_EnrollmentCompletionCheck starts with one of three prefixes; each gets the colour of spec 9.5.
const CHECK_TYPES = [
  ['Eligible: ', 'success', 'Eligible'],
  ['Not eligible: ', 'warning', 'Not eligible'],
  ['Invalid input: ', 'error', 'Invalid input'],
];

function checkAlert(value) {
  const [prefix, type, title] = CHECK_TYPES.find(([start]) => value.startsWith(start)) ?? ['', 'info', 'Result'];
  // A Not eligible answer lists each missing module, ended by "; ". One line per module reads better.
  const lines = value.slice(prefix.length).split('; ').map((line) => line.trim()).filter(Boolean);
  return (
    <Alert
      type={type}
      showIcon
      title={title}
      description={lines.map((line) => <div key={line}>{line}</div>)}
    />
  );
}

function LearnerProgress() {
  const [learners, setLearners] = useState([]);
  const [learnerError, setLearnerError] = useState(null);
  const [learnerId, setLearnerId] = useState(null);
  const [asOf, setAsOf] = useState(() => dayjs());
  const [enrollmentId, setEnrollmentId] = useState(null);

  useEffect(() => {
    let active = true;
    api('/lookups/learners')
      .then((rows) => { if (active) { setLearners(rows); setLearnerError(null); } })
      .catch((err) => { if (active) setLearnerError(err); });
    return () => { active = false; };
  }, []);

  const asOfText = day(asOf);
  const streak = useLatest(
    () => (learnerId === null ? null : api(`/learners/${learnerId}/streak`, { query: { asOf: asOfText } })),
    [learnerId, asOfText],
  );
  const enrollments = useLatest(
    () => (learnerId === null ? null : api(`/lookups/learners/${learnerId}/enrollments`)),
    [learnerId],
  );
  const check = useLatest(
    () => (enrollmentId === null ? null : api(`/enrollments/${enrollmentId}/completion-check`)),
    [enrollmentId],
  );

  // A new learner starts with no enrollment chosen, so an old result never shows under a new name.
  const chooseLearner = (id) => {
    setLearnerId(id ?? null);
    setEnrollmentId(null);
  };

  const sentence = streak.data ? streakSentence(streak.data.Value, asOfText) : null;

  return (
    <section>
      <Typography.Title level={4}>Learner progress</Typography.Title>
      <Typography.Paragraph type="secondary">
        The learning streak comes from fn_LearningStreakDays and the completion check from fn_EnrollmentCompletionCheck.
      </Typography.Paragraph>
      <div className="filter-bar">
        <Select
          aria-label="Learner"
          className="pill"
          allowClear
          showSearch={{ optionFilterProp: 'label' }}
          placeholder="Choose a learner"
          value={learnerId ?? undefined}
          onChange={chooseLearner}
          options={learners.map((row) => ({ value: row.UserID, label: `${row.FullName} (#${row.UserID})` }))}
          style={{ flex: '2 1 260px' }}
        />
        <DatePicker
          aria-label="As of"
          className="pill"
          prefix={<span style={{ color: COLORS.muted }}>As of</span>}
          value={asOf}
          onChange={(value) => setAsOf(value ?? null)}
          style={{ flex: '1 1 200px' }}
        />
      </div>
      <ErrorAlert error={learnerError} style={{ marginBottom: 16 }} />
      {learnerId === null && muted('Choose a learner to see the streak and the completion check.')}
      {learnerId !== null && (
        <Space orientation="vertical" size={16} style={{ width: '100%' }}>
          <ErrorAlert error={streak.error} />
          {sentence && (
            <Alert
              type={sentence.type}
              showIcon
              title={<span><strong>Learning streak: </strong>{sentence.text}</span>}
            />
          )}
          <div className="filter-bar" style={{ marginBottom: 0 }}>
            <Select
              aria-label="Enrollment"
              className="pill"
              allowClear
              placeholder="Choose an enrollment to check"
              loading={enrollments.loading}
              value={enrollmentId ?? undefined}
              onChange={(id) => setEnrollmentId(id ?? null)}
              options={(enrollments.data ?? []).map((row) => ({
                value: row.EnrollmentID,
                label: `#${row.EnrollmentID} ${row.CourseTitle} (${row.Status})`,
              }))}
              notFoundContent="This learner has no enrollments."
              style={{ flex: '1 1 360px' }}
            />
          </div>
          <ErrorAlert error={enrollments.error ?? check.error} />
          {check.data && checkAlert(check.data.Value)}
        </Space>
      )}
    </section>
  );
}

export default function StatisticsPage() {
  return (
    <>
      <Typography.Title level={3} style={{ marginTop: 0 }}>Statistics</Typography.Title>
      <CourseStatistics />
      <LearnerProgress />
    </>
  );
}
