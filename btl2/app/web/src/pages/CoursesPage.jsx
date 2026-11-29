// Screen 3.2 placeholder with the entry to screen 3.1 (spec 9.3, 9.4). The "New course" button
// opens the course dialog of task B26; the course list of task B27 replaces the category table,
// which stays for now to show that the web app, the API and SQL Server are connected (B13 step 4).
import { useEffect, useState } from 'react';
import { App as AntApp, Button, Space, Table, Tooltip, Typography } from 'antd';
import { api } from '../api.js';
import { useActingAs } from '../ActingAs.jsx';
import ErrorAlert from '../components/ErrorAlert.jsx';
import CourseFormModal from './CourseFormModal.jsx';

export default function CoursesPage() {
  const { message } = AntApp.useApp();
  const { instructorId } = useActingAs();
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [dialog, setDialog] = useState({ open: false, course: null });

  useEffect(() => {
    let active = true;
    api('/lookups/categories')
      .then((rows) => { if (active) setCategories(rows); })
      .catch((err) => { if (active) setError(err); })
      .finally(() => { if (active) setLoading(false); });
    return () => { active = false; };
  }, []);  const nameById = new Map(categories.map((c) => [c.CategoryID, c.Name]));
  const columns = [
    { title: 'ID', dataIndex: 'CategoryID', width: 80 },
    { title: 'Category', dataIndex: 'Name' },
    {
      title: 'Parent category',
      dataIndex: 'ParentCategoryID',
      render: (parentId) => (parentId === null ? 'Top level' : nameById.get(parentId) ?? parentId),
    },
  ];

  const onSaved = (result) => {
    setDialog({ open: false, course: null });
    if (result?.deleted) message.success(`Course ${result.deleted} was deleted.`);
    else if (result?.NewCourseID) message.success(`Course ${result.NewCourseID} was created.`);
    else message.success('The course was saved.');
  };

  return (
    <>
      <Space wrap style={{ width: '100%', justifyContent: 'space-between', marginBottom: 8 }}>
        <Typography.Title level={3} style={{ margin: 0 }}>Courses</Typography.Title>
        <Tooltip title={instructorId === null ? 'Choose an instructor in Acting as first.' : undefined}>
          <Button type="primary" disabled={instructorId === null} onClick={() => setDialog({ open: true, course: null })}>
            New course
          </Button>
        </Tooltip>
      </Space>
      <Typography.Paragraph type="secondary">
        Categories read from the U0Learning database. The course list of screen 3.2 replaces this table later.
      </Typography.Paragraph>
      <ErrorAlert error={error} style={{ marginBottom: 16 }} />
      <Table
        rowKey="CategoryID"
        columns={columns}
        dataSource={categories}
        loading={loading}
        pagination={false}
        locale={{ emptyText: 'No categories in the database yet.' }}
        scroll={{ x: true }}
      />
      <CourseFormModal
        open={dialog.open}
        course={dialog.course}
        onClose={() => setDialog({ open: false, course: null })}
        onSaved={onSaved}
      />
    </>
  );
}
