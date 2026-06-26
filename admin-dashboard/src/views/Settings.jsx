import React from 'react';
import { Settings as SettingsIcon, Shield, Database, Sparkles, Mail, Lock } from 'lucide-react';

export default function Settings() {
  const adminUser = JSON.parse(localStorage.getItem('adminUser') || '{}');

  return (
    <div className="fade-in" style={styles.container}>
      <div className="page-header">
        <div>
          <h1 className="page-title">Admin Settings</h1>
          <p className="page-subtitle">Manage super administrator account credentials and monitor configuration setups.</p>
        </div>
      </div>

      <div style={styles.grid}>
        {/* Profile Details Card */}
        <div className="card" style={styles.card}>
          <div style={styles.cardHeader}>
            <Shield size={20} color="var(--primary)" />
            <h3 style={styles.cardTitle}>Super Admin Profile</h3>
          </div>
          <p style={styles.cardDesc}>
            Your profile details and permissions. These are seeded automatically by the backend configuration on startup.
          </p>

          <div style={styles.infoList}>
            <div style={styles.infoRow}>
              <div style={styles.labelGroup}>
                <Sparkles size={16} color="var(--text-light)" />
                <span style={styles.infoLabel}>Full Name:</span>
              </div>
              <span style={styles.infoValue}>{adminUser.fullName || 'HeartAble Admin'}</span>
            </div>

            <div style={styles.infoRow}>
              <div style={styles.labelGroup}>
                <Mail size={16} color="var(--text-light)" />
                <span style={styles.infoLabel}>Admin Email:</span>
              </div>
              <span style={styles.infoValue}>{adminUser.email || 'admin@heartable.com'}</span>
            </div>

            <div style={styles.infoRow}>
              <div style={styles.labelGroup}>
                <Shield size={16} color="var(--text-light)" />
                <span style={styles.infoLabel}>Administrative Role:</span>
              </div>
              <span className="badge badge-approved" style={styles.badgeOver}>
                {adminUser.role || 'Admin'}
              </span>
            </div>

            <div style={styles.infoRow}>
              <div style={styles.labelGroup}>
                <Lock size={16} color="var(--text-light)" />
                <span style={styles.infoLabel}>Auth Level:</span>
              </div>
              <span style={styles.infoValue}>Read/Write Global Databases</span>
            </div>
          </div>
        </div>

        {/* Database Details Card */}
        <div className="card" style={styles.card}>
          <div style={styles.cardHeader}>
            <Database size={20} color="var(--primary)" />
            <h3 style={styles.cardTitle}>System Diagnostics</h3>
          </div>
          <p style={styles.cardDesc}>
            HeartAble backend server connection details. Ensure the database matches your local Mongo service.
          </p>

          <div style={styles.infoList}>
            <div style={styles.infoRow}>
              <span style={styles.infoLabel}>REST API Endpoint:</span>
              <code style={styles.code}>http://localhost:5001/api</code>
            </div>

            <div style={styles.infoRow}>
              <span style={styles.infoLabel}>Database Engine:</span>
              <span style={styles.infoValue}>MongoDB v6.0+ (Mongoose)</span>
            </div>

            <div style={styles.infoRow}>
              <span style={styles.infoLabel}>JWT Secret Key:</span>
              <span style={styles.infoValue}>Loaded (Secure Vault)</span>
            </div>

            <div style={styles.infoRow}>
              <span style={styles.infoLabel}>Local Development Port:</span>
              <span style={styles.infoValue}>5001 (Node.js API Server)</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

const styles = {
  container: {
    maxWidth: '900px',
  },
  grid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(360px, 1fr))',
    gap: '24px',
  },
  card: {
    padding: '28px',
  },
  cardHeader: {
    display: 'flex',
    alignItems: 'center',
    gap: '10px',
    marginBottom: '8px',
  },
  cardTitle: {
    fontSize: '1.1rem',
    fontWeight: '700',
    color: 'var(--text-main)',
  },
  cardDesc: {
    fontSize: '0.85rem',
    color: 'var(--text-muted)',
    lineHeight: '1.4',
    marginBottom: '20px',
  },
  infoList: {
    display: 'flex',
    flexDirection: 'column',
    gap: '16px',
  },
  infoRow: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    fontSize: '0.9rem',
    borderBottom: '1px solid var(--border-color)',
    paddingBottom: '12px',
    '&:last-child': {
      borderBottom: 'none',
      paddingBottom: 0,
    },
  },
  labelGroup: {
    display: 'flex',
    alignItems: 'center',
    gap: '8px',
  },
  infoLabel: {
    fontWeight: '600',
    color: 'var(--text-muted)',
  },
  infoValue: {
    color: 'var(--text-main)',
    fontWeight: '600',
  },
  badgeOver: {
    fontSize: '0.7rem',
    fontWeight: '700',
  },
  code: {
    fontFamily: 'monospace',
    backgroundColor: 'var(--bg-primary)',
    padding: '3px 8px',
    borderRadius: '4px',
    fontSize: '0.8rem',
    color: 'var(--primary)',
    fontWeight: '600',
  },
};
