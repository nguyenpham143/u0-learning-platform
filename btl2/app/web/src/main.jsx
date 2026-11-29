import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { App as AntApp, ConfigProvider } from 'antd';
import enUS from 'antd/locale/en_US';
import App from './App.jsx';
import { theme } from './theme.js';
import './app.css';

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <ConfigProvider locale={enUS} theme={theme}>
      <AntApp>
        <App />
      </AntApp>
    </ConfigProvider>
  </StrictMode>,
);
