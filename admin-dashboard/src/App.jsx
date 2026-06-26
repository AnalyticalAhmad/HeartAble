import React, { useState, useEffect } from 'react';
import Login from './views/Login';
import Sidebar from './components/Sidebar';
import DashboardOverview from './views/DashboardOverview';
import ProfileVerification from './views/ProfileVerification';
import UserManagement from './views/UserManagement';
import ProposalManagement from './views/ProposalManagement';
import ReportsManagement from './views/ReportsManagement';
import NotificationsManagement from './views/NotificationsManagement';
import Analytics from './views/Analytics';
import Settings from './views/Settings';

export default function App() {
  const [adminUser, setAdminUser] = useState(null);
  const [activeTab, setActiveTab] = useState('overview');
  const [initializing, setInitializing] = useState(true);

  useEffect(() => {
    // Check if admin is already logged in
    const token = localStorage.getItem('adminToken');
    const userStr = localStorage.getItem('adminUser');
    
    if (token && userStr) {
      try {
        const user = JSON.parse(userStr);
        if (user.role === 'Admin') {
          setAdminUser(user);
        } else {
          // Non-admin user, clear storage
          localStorage.removeItem('adminToken');
          localStorage.removeItem('adminUser');
        }
      } catch (err) {
        localStorage.removeItem('adminToken');
        localStorage.removeItem('adminUser');
      }
    }
    setInitializing(false);
  }, []);

  const handleLoginSuccess = (userData) => {
    setAdminUser(userData);
    setActiveTab('overview');
  };

  const handleLogout = () => {
    if (window.confirm('Are you sure you want to sign out of the Admin Dashboard?')) {
      localStorage.removeItem('adminToken');
      localStorage.removeItem('adminUser');
      setAdminUser(null);
    }
  };

  if (initializing) {
    return (
      <div style={styles.loadingContainer}>
        <div style={styles.spinner}></div>
        <p style={styles.loadingText}>Initializing admin gateway...</p>
      </div>
    );
  }

  // Gateway check: force login if not authenticated
  if (!adminUser) {
    return <Login onLoginSuccess={handleLoginSuccess} />;
  }

  return (
    <div className="dashboard-layout">
      {/* Sidebar Component */}
      <Sidebar
        activeTab={activeTab}
        setActiveTab={setActiveTab}
        onLogout={handleLogout}
        adminName={adminUser.fullName}
      />

      {/* Main Administrative Views Wrapper */}
      <main className="main-content">
        {activeTab === 'overview' && (
          <DashboardOverview setActiveTab={setActiveTab} />
        )}
        {activeTab === 'verification' && (
          <ProfileVerification />
        )}
        {activeTab === 'users' && (
          <UserManagement />
        )}
        {activeTab === 'proposals' && (
          <ProposalManagement />
        )}
        {activeTab === 'reports' && (
          <ReportsManagement />
        )}
        {activeTab === 'notifications' && (
          <NotificationsManagement />
        )}
        {activeTab === 'analytics' && (
          <Analytics />
        )}
        {activeTab === 'settings' && (
          <Settings />
        )}
      </main>
    </div>
  );
}

const styles = {
  loadingContainer: {
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'center',
    justifyContent: 'center',
    minHeight: '100vh',
    background: 'var(--bg-primary)',
    color: 'var(--text-main)',
  },
  spinner: {
    width: '40px',
    height: '40px',
    border: '3px solid var(--border-color)',
    borderTop: '3px solid var(--primary)',
    borderRadius: 'var(--radius-full)',
    animation: 'pulse 1.5s infinite ease-in-out',
    marginBottom: '16px',
  },
  loadingText: {
    fontSize: '0.95rem',
    fontWeight: '600',
    color: 'var(--text-muted)',
  },
};
