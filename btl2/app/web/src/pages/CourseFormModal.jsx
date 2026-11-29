// Screen 3.1 (spec 9.3): one dialog for adding and editing a course. The checks here only warn
// early; the procedures of section 2.1 decide, and any error they return is shown inside the dialog
// exactly as SQL Server wrote it. The course routes of the API come with task B25; until then a
// save shows the "No API route" answer of the server in the same place.
//
// Request bodies sent to the API (B25 reads these names):
//   POST /api/courses      { title, subtitle, description, level, language, categoryId, ownerInstructorId }
//   PUT  /api/courses/:id  { title, subtitle, description, level, language, categoryId, status, actorInstructorId }
//   DELETE /api/courses/:id?actorId=
// To edit, the dialog gets a row of GET /api/courses/:id: the COURSE columns plus OwnerInstructorID
// and OwnerFullName of the owner.
import { useEffect, useMemo, useState } from 'react';
import { Alert, Button, Form, Input, Modal, Popconfirm, Select, Space, TreeSelect } from 'antd';
import { api } from '../api.js';
import { instructorLabel, useActingAs } from '../ActingAs.jsx';
import ErrorAlert from '../components/ErrorAlert.jsx';
import StatusBadge from '../components/StatusBadge.jsx';
import { DELETE_RULE, LANGUAGES, LEVELS, SUBTITLE_MAX, TITLE_MAX, allowedStatuses, titleProblem } from '../courseRules.js';

// Top level categories are shown but cannot be picked (candidate C29 of the data dictionary, error 51007).
// A chosen subcategory shows as a breadcrumb, "Development › Web Development", as Udemy writes it.
function categoryTree(rows) {
  const names = new Map(rows.map((row) => [row.CategoryID, row.Name]));
  const children = new Map();
  for (const row of rows) {
    if (row.ParentCategoryID !== null) {
      if (!children.has(row.ParentCategoryID)) children.set(row.ParentCategoryID, []);
      children.get(row.ParentCategoryID).push({
        title: row.Name,
        value: row.CategoryID,
        path: `${names.get(row.ParentCategoryID) ?? row.ParentCategoryID} › ${row.Name}`,
      });
    }
  }
  return rows
    .filter((row) => row.ParentCategoryID === null)
    .map((row) => ({ title: row.Name, value: row.CategoryID, selectable: false, children: children.get(row.CategoryID) ?? [] }));
}

function blankToNull(value) {
  const text = (value ?? '').trim();
  return text === '' ? null : text;
}

// course is null to add a course, or a row of GET /api/courses/:id to edit it.
export default function CourseFormModal({ open, course: courseProp, onClose, onSaved }) {
  // The caller may clear its course as it closes the dialog. Keeping the last one while the
  // dialog fades out stops "Edit course 8" from turning into "New course" on the way out.
  const [course, setCourse] = useState(courseProp);
  if (open && courseProp !== course) setCourse(courseProp);
  const [form] = Form.useForm();
  const { instructor, instructorId } = useActingAs();
  const [categories, setCategories] = useState([]);
  const [categoryError, setCategoryError] = useState(null);
  const [saveError, setSaveError] = useState(null);
  const [saving, setSaving] = useState(false);
  const [deleting, setDeleting] = useState(false);
  const editing = course !== null && course !== undefined;

  useEffect(() => {
    if (!open) return undefined;
    let active = true;
    api('/lookups/categories')
      .then((rows) => { if (active) setCategories(rows); })
      .catch((err) => { if (active) setCategoryError(err); });
    return () => { active = false; };
  }, [open]);

  useEffect(() => {
    if (!open) return;
    setSaveError(null);
    form.resetFields();
    form.setFieldsValue(editing
      ? {
          title: course.Title, subtitle: course.Subtitle ?? '', description: course.Description ?? '',
          level: course.Level ?? undefined, language: course.Language, categoryId: course.CategoryID, status: course.Status,
        }
      : { language: 'English' });
  }, [open, course, editing, form]);

  const tree = useMemo(() => categoryTree(categories), [categories]);
  const statusOptions = editing
    ? (allowedStatuses(course.Status).length > 0 ? allowedStatuses(course.Status) : [course.Status])
      .map((status) => ({ value: status, label: status, disabled: allowedStatuses(course.Status).length === 0 }))
    : [];
  const inReview = editing && course.Status === 'In Review';
  const noActor = instructorId === null;

  const save = async () => {
    let values;
    try {
      values = await form.validateFields();
    } catch {
      return; // The fields show their own messages.
    }
    const body = {
      title: values.title.trim(),
      subtitle: blankToNull(values.subtitle),
      description: blankToNull(values.description),
      level: values.level ?? null,
      language: values.language,
      categoryId: values.categoryId,
    };
    setSaving(true);
    setSaveError(null);
    try {
      const result = editing
        ? await api(`/courses/${course.CourseID}`, { method: 'PUT', body: { ...body, status: values.status, actorInstructorId: instructorId } })
        : await api('/courses', { method: 'POST', body: { ...body, ownerInstructorId: instructorId } });
      onSaved?.(result);
    } catch (err) {
      setSaveError(err);
    } finally {
      setSaving(false);
    }
  };

  const remove = async () => {
    setDeleting(true);
    setSaveError(null);
    try {
      await api(`/courses/${course.CourseID}`, { method: 'DELETE', query: { actorId: instructorId } });
      onSaved?.({ deleted: course.CourseID });
    } catch (err) {
      setSaveError(err);
    } finally {
      setDeleting(false);
    }
  };

  const footer = (
    <Space wrap style={{ width: '100%', justifyContent: 'space-between' }}>
      <span>
        {editing && (
          <Popconfirm
            title={`Delete course ${course.CourseID}?`}
            description={<div style={{ maxWidth: 320 }}>{DELETE_RULE}</div>}
            okText="Delete"
            okButtonProps={{ danger: true }}
            onConfirm={remove}
            disabled={noActor}
          >
            <Button danger disabled={noActor} loading={deleting}>Delete</Button>
          </Popconfirm>
        )}
      </span>
      <Space>
        <Button onClick={onClose}>Cancel</Button>
        <Button type="primary" onClick={save} loading={saving} disabled={noActor}>
          {editing ? 'Save changes' : 'Create course'}
        </Button>
      </Space>
    </Space>
  );

  return (
    <Modal
      open={open}
      title={editing
        ? <Space size={12} wrap>{`Edit course ${course.CourseID}`}<StatusBadge status={course.Status} /></Space>
        : 'New course'}
      onCancel={onClose}
      footer={footer}
      width={720}
      // The form stays mounted while hidden, so the reset on open never runs on a form that
      // is not connected yet (antd warns about that); the reset clears the previous course.
      forceRender
    >
      {noActor && (
        <Alert
          type="info"
          showIcon
          title="Choose an instructor in Acting as at the top first. Saving and deleting stay locked until then."
          style={{ marginBottom: 16 }}
        />
      )}
      {inReview && (
        <Alert
          type="warning"
          showIcon
          title="This course is in review. The procedure refuses edits until an administrator decides (error 51021)."
          style={{ marginBottom: 16 }}
        />
      )}
      <ErrorAlert error={categoryError} style={{ marginBottom: 16 }} />
      {/* Three sections: the text a learner reads first, then the basic info, then who owns the
          course and where it stands. */}
      <Form form={form} layout="vertical" requiredMark="optional" disabled={saving || deleting}>
        <div className="form-section">Course details</div>
        <Form.Item
          label="Title"
          name="title"
          required
          rules={[{ validator: (_, value) => (titleProblem(value) ? Promise.reject(new Error(titleProblem(value))) : Promise.resolve()) }]}
        >
          {/* The counter turns red past the limit but does not cut the text, so the procedure can still see it. */}
          <Input count={{ show: true, max: TITLE_MAX }} placeholder="Insert the course title, at least 5 characters" />
        </Form.Item>
        <Form.Item
          label="Subtitle"
          name="subtitle"
          rules={[{ max: SUBTITLE_MAX, message: `Course subtitle must be at most ${SUBTITLE_MAX} characters.` }]}
        >
          <Input count={{ show: true, max: SUBTITLE_MAX }} placeholder="One line that says what the learner gets" />
        </Form.Item>
        <Form.Item label="Description" name="description">
          <Input.TextArea autoSize={{ minRows: 3, maxRows: 8 }} placeholder="What the course covers and who it is for" />
        </Form.Item>
        <div className="form-section">Basic info</div>
        <Space wrap size={16} style={{ display: 'flex' }} styles={{ item: { flex: '1 1 240px' } }}>
          <Form.Item label="Language" name="language" rules={[{ required: true, message: 'Course language is required.' }]}>
            <Select showSearch={{ optionFilterProp: 'label' }} options={LANGUAGES.map((language) => ({ value: language, label: language }))} />
          </Form.Item>
          <Form.Item label="Level" name="level">
            <Select allowClear placeholder="Not set" options={LEVELS.map((level) => ({ value: level, label: level }))} />
          </Form.Item>
        </Space>
        <Form.Item
          label="Category"
          name="categoryId"
          rules={[{ required: true, message: 'Choose a subcategory.' }]}
          extra="Only subcategories can be chosen."
        >
          <TreeSelect
            treeData={tree}
            treeDefaultExpandAll
            treeNodeLabelProp="path"
            placeholder="Choose a subcategory"
            showSearch={{ treeNodeFilterProp: 'title' }}
          />
        </Form.Item>
        <div className="form-section">{editing ? 'Ownership and status' : 'Ownership'}</div>
        {editing ? (
          <>
            {/* required only drops the "(optional)" tag: Owner is fixed, and usp_Course_Update always takes a Status. */}
            {course.OwnerFullName && (
              <Form.Item label="Owner" required>
                <Input readOnly value={`${course.OwnerFullName} (#${course.OwnerInstructorID})`} />
              </Form.Item>
            )}
            <Form.Item label="Status" name="status" required extra="Only the moves allowed from the current status are listed.">
              <Select options={statusOptions} />
            </Form.Item>
          </>
        ) : (
          <Form.Item label="Owner" required extra="The instructor chosen in Acting as becomes the owner.">
            <Input readOnly value={noActor ? '' : instructorLabel(instructor)} placeholder="Choose Acting as first" />
          </Form.Item>
        )}
      </Form>
      <ErrorAlert error={saveError} />
    </Modal>
  );
}
