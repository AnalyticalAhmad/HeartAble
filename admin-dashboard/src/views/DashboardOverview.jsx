import React, { useState, useEffect } from 'react';
import {
  Users,
  UserCheck,
  UserX,
  Clock,
  HeartHandshake,
  ShieldCheck,
  AlertTriangle,
  ArrowUpRight,
  Sparkles
} from 'lucide-react';

export default function DashboardOverview({ setActiveTab }) {
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    fetchStats();
  }, []);

  const fetchStats = async () => {
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch('http://localhost:5001/api/admin/stats', {
        headers: {
          'Authorization': `Bearer ${token}`,
        },
      });
      const data = await response.json();
      if (data.success) {
        setStats(data.data);
      } else {
        throw new Error(data.message || 'Failed to fetch stats');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return <div style={styles.loading}>Gathering analytics data...</div>;
  }

  if (error) {
    return <div style={styles.error}>Error: {error}</div>;
  }

  const statCards = [
    {
      title: 'Total Users',
      value: stats?.totalUsers || 0,
      icon: Users,
      color: '#E91E63',
      bg: 'rgba(233, 30, 99, 0.08)',
      link: 'users'
    },
    {
      title: 'Pending Profiles',
      value: stats?.pendingProfiles || 0,
      icon: Clock,
      color: '#FF9800',
      bg: 'rgba(255, 152, 0, 0.08)',
      link: 'verification',
      urgent: true
    },
    {
      title: 'Approved Profiles',
      value: stats?.approvedProfiles || 0,
      icon: UserCheck,
      color: '#4CAF50',
      bg: 'rgba(76, 175, 80, 0.08)',
      link: 'users'
    },
    {
      title: 'Rejected Profiles',
      value: stats?.rejectedProfiles || 0,
      icon: UserX,
      color: '#F44336',
      bg: 'rgba(244, 67, 54, 0.08)',
      link: 'users'
    },
    {
      title: 'Total Proposals',
      value: stats?.totalProposals || 0,
      icon: HeartHandshake,
      color: '#E91E63',
      bg: 'rgba(233, 30, 99, 0.08)',
      link: 'proposals'
    },
    {
      title: 'Active Accounts',
      value: stats?.activeUsers || 0,
      icon: ShieldCheck,
      color: '#2196F3',
      bg: 'rgba(33, 150, 243, 0.08)',
      link: 'users'
    },
    {
      title: 'Total Reports',
      value: stats?.totalReports || 0,
      icon: AlertTriangle,
      color: '#F44336',
      bg: 'rgba(244, 67, 54, 0.08)',
      link: 'reports'
    }
  ];

  return (
    <div className="fade-in">
      <div className="page-header">
        <div>
          <h1 className="page-title">Dashboard Overview</h1>
          <p className="page-subtitle">Welcome back, Super Admin. Monitor and review platform activity.</p>
        </div>
        <button className="btn btn-primary" onClick={() => setActiveTab('verification')}>
          <UserCheck size={18} />
          <span>Verify Profiles ({stats?.pendingProfiles || 0})</span>
        </button>
      </div>

      {/* Greeting Banner */}
      <div style={styles.welcomeBanner}>
        <div style={styles.welcomeInfo}>
          <Sparkles size={24} color="#FF8A65" style={{ marginBottom: '8px' }} />
          <h2 style={styles.welcomeTitle}>matrimonial platform control center</h2>
          <p style={styles.welcomeText}>
            Ensure a safe, verified matrimonial experience for users with disability conditions. 
            Review pending profiles promptly to allow matching and proposals.
          </p>
        </div>
      </div>

      {/* Stats Grid */}
      <div className="grid-container">
        {statCards.map((card, idx) => {
          const Icon = card.icon;
          return (
            <div
              key={idx}
              className="card"
              style={{
                ...styles.statCard,
                ...(card.urgent && card.value > 0 ? styles.statCardUrgent : {})
              }}
              onClick={() => setActiveTab(card.link)}
            >
              <div style={styles.statCardHeader}>
                <span style={styles.statLabel}>{card.title}</span>
                <div style={{ ...styles.statIconWrapper, backgroundColor: card.bg }}>
                  <Icon size={22} color={card.color} />
                </div>
              </div>
              <div style={styles.statValueRow}>
                <h2 style={styles.statValue}>{card.value}</h2>
                <div style={styles.statActionLink}>
                  <span style={styles.actionText}>Manage</span>
                  <ArrowUpRight size={14} color="var(--text-light)" />
                </div>
              </div>
              {card.urgent && card.value > 0 && (
                <div style={styles.urgentAlertBadge}>
                  <span>Verification Required</span>
                </div>
              )}
            </div>
          );
        })}
      </div>

      {/* Quick Action Panel */}
      <div style={styles.actionPanel}>
        <h3 style={styles.panelTitle}>Administrative Workflows</h3>
        <div style={styles.actionButtons}>
          <div style={styles.actionCard} onClick={() => setActiveTab('verification')}>
            <h4 style={styles.actionCardTitle}>Profile Approvals</h4>
            <p style={styles.actionCardDesc}>Verify submitted documents, images, and disability credentials.</p>
          </div>
          <div style={styles.actionCard} onClick={() => setActiveTab('reports')}>
            <h4 style={styles.actionCardTitle}>Report Handling</h4>
            <p style={styles.actionCardDesc}>Investigate reported accounts and ban users violate safety policies.</p>
          </div>
          <div style={styles.actionCard} onClick={() => setActiveTab('notifications')}>
            <h4 style={styles.actionCardTitle}>Send System Alert</h4>
            <p style={styles.actionCardDesc}>Broadcast platform notifications, alerts, and maintenance updates.</p>
          </div>
        </div>
      </div>
    </div>
  );
}

const styles = {
  loading: {
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    height: '60vh',
    fontSize: '1.2rem',
    fontWeight: '600',
    color: 'var(--text-muted)',
  },
  error: {
    padding: '24px',
    backgroundColor: 'rgba(244, 67, 54, 0.08)',
    color: 'var(--danger)',
    borderRadius: 'var(--radius-md)',
    fontWeight: '600',
    margin: '40px 0',
  },
  welcomeBanner: {
    background: 'var(--gradient-primary)',
    color: '#FFFFFF',
    borderRadius: 'var(--radius-lg)',
    padding: '32px',
    marginBottom: '32px',
    boxShadow: 'var(--gradient-glow)',
  },
  welcomeInfo: {
    maxWidth: '640px',
  },
  welcomeTitle: {
    color: '#FFFFFF',
    fontSize: '1.5rem',
    fontWeight: '800',
    textTransform: 'uppercase',
    letterSpacing: '0.04em',
    marginBottom: '8px',
  },
  welcomeText: {
    color: 'rgba(255, 255, 255, 0.9)',
    fontSize: '0.95rem',
    lineHeight: '1.5',
  },
  statCard: {
    cursor: 'pointer',
    position: 'relative',
    overflow: 'hidden',
  },
  statCardUrgent: {
    borderColor: 'rgba(255, 152, 0, 0.5)',
    boxShadow: '0 0 12px rgba(255, 152, 0, 0.1)',
  },
  statCardHeader: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    marginBottom: '16px',
  },
  statLabel: {
    fontSize: '0.9rem',
    fontWeight: '600',
    color: 'var(--text-muted)',
  },
  statIconWrapper: {
    width: '40px',
    height: '40px',
    borderRadius: '10px',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
  },
  statValueRow: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'baseline',
  },
  statValue: {
    fontSize: '2.2rem',
    fontWeight: '800',
    color: 'var(--text-main)',
    lineHeight: '1',
  },
  statActionLink: {
    display: 'flex',
    alignItems: 'center',
    gap: '4px',
  },
  actionText: {
    fontSize: '0.8rem',
    color: 'var(--text-light)',
    fontWeight: '600',
  },
  urgentAlertBadge: {
    position: 'absolute',
    bottom: 0,
    left: 0,
    right: 0,
    backgroundColor: 'rgba(255, 152, 0, 0.12)',
    padding: '4px 12px',
    fontSize: '0.7rem',
    color: 'var(--warning)',
    fontWeight: '700',
    textTransform: 'uppercase',
    textAlign: 'center',
    letterSpacing: '0.04em',
    borderTop: '1px solid rgba(255, 152, 0, 0.15)',
  },
  actionPanel: {
    marginTop: '16px',
  },
  panelTitle: {
    fontSize: '1.2rem',
    fontWeight: '700',
    color: 'var(--text-main)',
    marginBottom: '20px',
  },
  actionButtons: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
    gap: '20px',
  },
  actionCard: {
    background: 'var(--bg-secondary)',
    border: '1px solid var(--border-color)',
    borderRadius: 'var(--radius-md)',
    padding: '24px',
    cursor: 'pointer',
    transition: 'all var(--transition-fast)',
  },
  actionCardTitle: {
    fontSize: '1rem',
    fontWeight: '700',
    color: 'var(--text-main)',
    marginBottom: '6px',
  },
  actionCardDesc: {
    fontSize: '0.85rem',
    color: 'var(--text-muted)',
    lineHeight: '1.4',
  },
};
