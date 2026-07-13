import '@fontsource-variable/inter';
import './styles.css';

import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import { App } from './App';
import { AuthProvider, useAuth } from './auth/AuthContext';

/**
 * Keying the app on the token throws away every cached page and context when the
 * session changes, so one user's data can never be left on screen for the next.
 */
function KeyedApp() {
  const { token } = useAuth();
  return <App key={token ?? 'anonymous'} />;
}

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <BrowserRouter>
      <AuthProvider>
        <KeyedApp />
      </AuthProvider>
    </BrowserRouter>
  </StrictMode>,
);
