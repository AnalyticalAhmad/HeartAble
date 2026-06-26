import React from 'react';
import {
  Heart,
  LayoutDashboard,
  UserCheck,
  Users,
  Send,
  Flag,
  Megaphone,
  BarChart3,
  Settings,
  LogOut,
  ChevronRight
} from 'lucide-react';

export default function Sidebar({ activeTab, setActiveTab, onLogout, adminName }) {
  const menuItems = [
    { id: 'overview', name: 'Dashboard Overview', icon: LayoutDashboard },
    { id: 'verification', name: 'Profile Verification', icon: UserCheck, highlight: true },
    { id: 'users', name: 'User Management', icon: Users },
    { id: 'proposals', name: 'Proposal Management', icon: Send },
    { id: 'reports', name: 'Reports Management', icon: Flag },
    { id: 'notifications', name: 'Notifications', icon: Megaphone },
    { id: 'analytics', name: 'Analytics Data', icon: BarChart3 },
    { id: 'settings', name: 'Admin Settings', icon: Settings },
  ];

  return (
    <aside style={styles.sidebar}>
      {/* Brand Header */}
      <div style={styles.brandHeader}>
        <div style={styles.logoBadge}>
          <Heart size={20} color="#FFFFFF" fill="#FFFFFF" />
        </div>
        <div style={styles.brandTextWrapper}>
          <h2 style={styles.brandName}>HeartAble ❤️</h2>
          <span style={styles.brandTagline}>Matrimonial Admin</span>
        </div>
      </div>

      {/* Admin Profile Segment */}
      <div style={styles.profileBox}>
        <div style={styles.avatar}>
          {adminName ? adminName.charAt(0).toUpperCase() : 'A'}
        </div>
        <div style={styles.profileInfo}>
          <h4 style={styles.profileName}>{adminName || 'HeartAble Admin'}</h4>
          <span style={styles.profileRole}>Super Administrator</span>
        </div>
      </div>

      {/* Navigation Items */}
      <nav style={styles.nav}>
        <span style={styles.navHeader}>Management Modules</span>
        <ul style={styles.list}>
          {menuItems.map((item) => {
            const Icon = item.icon;
            const isActive = activeTab === item.id;
            return (
              <li key={item.id} style={styles.listItem}>
                <button
                  style={{
                    ...styles.navButton,
                    ...(isActive ? styles.navButtonActive : {}),
                    ...(item.highlight && !isActive ? styles.navButtonHighlight : {})
                  }}
                  onClick={() => setActiveTab(item.id)}
                >
                  <div style={styles.btnContent}>
                    <Icon
                      size={20}
                      style={{
                        marginRight: '12px',
                        color: isActive ? '#FFFFFF' : item.highlight ? 'var(--primary)' : 'var(--text-muted)'
                      }}
                    />
                    <span>{item.name}</span>
                  </div>
                  {isActive && <ChevronRight size={16} color="#FFFFFF" />}
                </button>
              </li>
            );
          })}
        </ul>
      </nav>

      {/* Logout Action */}
      <div style={styles.footer}>
        <button onClick={onLogout} style={styles.logoutButton}>
          <LogOut size={20} style={{ marginRight: '12px' }} />
          <span>Exit Dashboard</span>
        </button>
      </div>
    </aside>
  );
}

const styles = {
  sidebar: {
    width: '280px',
    backgroundColor: 'var(--bg-secondary)',
    borderRight: '1px solid var(--border-color)',
    display: 'flex',
    flexDirection: 'column',
    height: '100vh',
    position: 'sticky',
    top: 0,
    padding: '24px 16px',
    zIndex: 100,
  },
  brandHeader: {
    display: 'flex',
    alignItems: 'center',
    gap: '12px',
    marginBottom: '32px',
    padding: '0 8px',
  },
  logoBadge: {
    width: '38px',
    height: '38px',
    borderRadius: '10px',
    background: 'var(--gradient-primary)',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    boxShadow: 'var(--gradient-glow)',
  },
  brandTextWrapper: {
    display: 'flex',
    flexDirection: 'column',
  },
  brandName: {
    fontSize: '1.25rem',
    fontWeight: '800',
    color: 'var(--text-main)',
    letterSpacing: '-0.02em',
    lineHeight: '1.2',
  },
  brandTagline: {
    fontSize: '0.75rem',
    color: 'var(--text-muted)',
    fontWeight: '600',
  },
  profileBox: {
    display: 'flex',
    alignItems: 'center',
    gap: '12px',
    padding: '16px',
    backgroundColor: 'var(--bg-primary)',
    borderRadius: 'var(--radius-md)',
    border: '1px solid var(--border-color)',
    marginBottom: '28px',
  },
  avatar: {
    width: '42px',
    height: '42px',
    borderRadius: 'var(--radius-full)',
    background: 'var(--gradient-primary)',
    color: '#FFFFFF',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    fontWeight: '700',
    fontSize: '1.2rem',
    boxShadow: '0 4px 12px rgba(233, 30, 99, 0.2)',
  },
  profileInfo: {
    display: 'flex',
    flexDirection: 'column',
  },
  profileName: {
    fontSize: '0.9rem',
    fontWeight: '700',
    color: 'var(--text-main)',
    lineHeight: '1.3',
  },
  profileRole: {
    fontSize: '0.75rem',
    color: 'var(--text-light)',
    fontWeight: '600',
  },
  nav: {
    flex: 1,
  },
  navHeader: {
    fontSize: '0.75rem',
    fontWeight: '700',
    color: 'var(--text-light)',
    textTransform: 'uppercase',
    letterSpacing: '0.08em',
    paddingLeft: '12px',
    marginBottom: '12px',
    display: 'inline-block',
  },
  list: {
    listStyle: 'none',
    display: 'flex',
    flexDirection: 'column',
    gap: '6px',
  },
  listItem: {
    width: '100%',
  },
  navButton: {
    width: '100%',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'space-between',
    padding: '12px 14px',
    borderRadius: 'var(--radius-md)',
    border: 'none',
    backgroundColor: 'transparent',
    color: 'var(--text-muted)',
    fontSize: '0.95rem',
    fontWeight: '600',
    cursor: 'pointer',
    textAlign: 'left',
    transition: 'all var(--transition-fast)',
  },
  navButtonHighlight: {
    backgroundColor: 'rgba(233, 30, 99, 0.04)',
    border: '1px dashed rgba(233, 30, 99, 0.2)',
    color: 'var(--primary)',
  },
  navButtonActive: {
    background: 'var(--gradient-primary)',
    color: '#FFFFFF',
    boxShadow: 'var(--gradient-glow)',
  },
  btnContent: {
    display: 'flex',
    alignItems: 'center',
  },
  footer: {
    marginTop: 'auto',
    borderTop: '1px solid var(--border-color)',
    paddingTop: '16px',
  },
  logoutButton: {
    width: '100%',
    display: 'flex',
    alignItems: 'center',
    padding: '12px 14px',
    borderRadius: 'var(--radius-md)',
    border: 'none',
    backgroundColor: 'rgba(244, 67, 54, 0.05)',
    color: 'var(--danger)',
    fontSize: '0.95rem',
    fontWeight: '600',
    cursor: 'pointer',
    textAlign: 'left',
    transition: 'all var(--transition-fast)',
  },
};
