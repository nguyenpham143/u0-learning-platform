// Page frame with a two item menu and the "Acting as instructor" picker (spec 9.3). The page lives
// in the URL hash (#/courses, #/statistics), so a reload keeps it without a router package.
import { useEffect, useState } from 'react';
import { Layout, Menu } from 'antd';
import { ActingAsPicker, ActingAsProvider } from './ActingAs.jsx';
import CourseListPage from './pages/CourseListPage.jsx';
import StatisticsPage from './pages/StatisticsPage.jsx';

const PAGES = {
  courses: { label: 'Courses', element: <CourseListPage /> },
  statistics: { label: 'Statistics', element: <StatisticsPage /> },
};

function pageFromHash() {
  const key = window.location.hash.replace(/^#\/?/, '');
  return key in PAGES ? key : 'courses';
}

export default function App() {
  const [page, setPage] = useState(pageFromHash);

  useEffect(() => {
    const onHashChange = () => setPage(pageFromHash());
    window.addEventListener('hashchange', onHashChange);
    return () => window.removeEventListener('hashchange', onHashChange);
  }, []);

  return (
    <ActingAsProvider>
      <Layout style={{ minHeight: '100vh' }}>
        {/* White bar after Udemy (spec 9.7): name on the left, text menu, the picker on the right.
            On a narrow screen the menu and the picker wrap under the name instead of hiding. */}
        <Layout.Header
          className="app-header"
          style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', columnGap: 24, padding: '0 16px', height: 'auto', minHeight: 72 }}
        >
          <a href="#/courses" className="app-brand" aria-label="HCMUT Learning, go to Courses">
            <span>HCMUT</span> Learning
          </a>
          <Menu
            mode="horizontal"
            disabledOverflow
            selectedKeys={[page]}
            items={Object.entries(PAGES).map(([key, { label }]) => ({ key, label }))}
            onClick={({ key }) => { window.location.hash = `#/${key}`; }}
            style={{ flex: '1 0 auto', borderBottom: 'none', lineHeight: '70px', fontSize: 15 }}
          />
          <div style={{ padding: '16px 0', maxWidth: '100%' }}>
            <ActingAsPicker />
          </div>
        </Layout.Header>
        <Layout.Content style={{ padding: '32px 16px', width: '100%', maxWidth: 1200, margin: '0 auto' }}>
          {PAGES[page].element}
        </Layout.Content>
      </Layout>
    </ActingAsProvider>
  );
}
