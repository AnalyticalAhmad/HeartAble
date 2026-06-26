import React, { useState } from 'react';
import { Megaphone, Send, AlertTriangle, Sparkles, CheckCircle2 } from 'lucide-react';

export default function NotificationsManagement() {
  const [title, setTitle] = useState('');
  const [message, setMessage] = useState('');
  const [loading, setLoading] = useState(false);
  const [successMsg, setSuccessMsg] = useState('');
  const [error, setError] = useState('');

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!title.trim() || !message.trim()) {
      alert('Please fill out all fields.');
      return;
    }

    setLoading(true);
    setSuccessMsg('');
    setError('');

    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch('http://localhost:5001/api/admin/notifications/announcement', {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({ title, message })
      });

      const data = await response.json();
      if (data.success) {
        setSuccessMsg(data.message || 'Announcement broadcasted successfully!');
        setTitle('');
        setMessage('');
      } else {
        throw new Error(data.message || 'Failed to dispatch notification');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fade-in" style={styles.container}>
      <div className="page-header">
        <div>
          <h1 className="page-title">Notifications Management</h1>
          <p className="page-subtitle">Send push notifications or global banner announcements to all users.</p>
        </div>
      </div>

      <div style={styles.grid}>
        {/* Left Column: Form Card */}
        <div className="card" style={styles.formCard}>
          <div style={styles.cardHeader}>
            <Megaphone size={22} color="var(--primary)" />
            <h3 style={styles.cardTitle}>Broadcast New Announcement</h3>
          </div>
          <p style={styles.cardDesc}>
            This announcement will instantly appear in the notification drawer of all registered matrimonial profiles. Use this to notify users of system updates or policy reminders.
          </p>

          {successMsg && (
            <div style={styles.successBanner} className="fade-in">
              <CheckCircle2 size={18} color="var(--success)" />
              <span style={styles.bannerText}>{successMsg}</span>
            </div>
          )}

          {error && (
            <div style={styles.errorBanner} className="fade-in">
              <AlertTriangle size={18} color="var(--danger)" />
              <span style={styles.bannerText}>{error}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} style={styles.form}>
            <div className="form-group">
              <label className="form-label" htmlFor="title">
                Announcement Title
              </label>
              <input
                id="title"
                type="text"
                className="form-control"
                placeholder="E.g., Scheduled Maintenance Downtime"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                required
              />
            </div>

            <div className="form-group">
              <label className="form-label" htmlFor="message">
                Message Content
              </label>
              <textarea
                id="message"
                className="form-control"
                rows={6}
                placeholder="Describe your announcement in detail. Ensure instructions or reminders are clearly formatted."
                value={message}
                onChange={(e) => setMessage(e.target.value)}
                required
              />
            </div>

            <button
              type="submit"
              className="btn btn-primary"
              style={styles.submitBtn}
              disabled={loading}
            >
              <Send size={18} />
              <span>{loading ? 'Dispatching Broadcast...' : 'Broadcast to All Users'}</span>
            </button>
          </form>
        </div>

        {/* Right Column: Reference templates */}
        <div style={styles.tipsCol}>
          <div className="card" style={styles.tipsCard}>
            <h4 style={styles.tipsTitle}>
              <Sparkles size={16} color="var(--secondary)" />
              <span>Standard Templates</span>
            </h4>
            <div style={styles.templateList}>
              <div
                style={styles.templateItem}
                onClick={() => {
                  setTitle('HeartAble Scheduled System Maintenance 🔧');
                  setMessage('Hello users, HeartAble will undergo scheduled server updates on Sunday, June 28 at 02:00 AM UTC. Chat services may be briefly unavailable for 30 minutes. Thank you for your patience!');
                }}
              >
                <div style={styles.itemHeader}>Maintenance Notice</div>
                <p style={styles.itemText}>"HeartAble will undergo scheduled server updates on Sunday..."</p>
              </div>

              <div
                style={styles.templateItem}
                onClick={() => {
                  setTitle('Security Reminder: Protect Your Privacy 🛡️');
                  setMessage('Keep your personal details safe! HeartAble admin officers will never ask for your passwords, bank credentials, or OTP codes over chat. Report any user requesting money immediately.');
                }}
              >
                <div style={styles.itemHeader}>Safety Alert</div>
                <p style={styles.itemText}>"Keep your personal details safe! HeartAble admins will never..."</p>
              </div>

              <div
                style={styles.templateItem}
                onClick={() => {
                  setTitle('New Matchmaking Filter Available ✨');
                  setMessage('We have launched advanced filtering filters! Go to Partner Preferences in your profile screen to customize match suggestions by detailed disability category and independent living choices.');
                }}
              >
                <div style={styles.itemHeader}>New Feature Alert</div>
                <p style={styles.itemText}>"We have launched advanced filtering filters! Customize match..."</p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

const styles = {
  container: {
    maxWidth: '1000px',
  },
  grid: {
    display: 'grid',
    gridTemplateColumns: '1fr 300px',
    gap: '24px',
    alignItems: 'start',
  },
  formCard: {
    padding: '32px',
  },
  cardHeader: {
    display: 'flex',
    alignItems: 'center',
    gap: '10px',
    marginBottom: '10px',
  },
  cardTitle: {
    fontSize: '1.25rem',
    fontWeight: '700',
    color: 'var(--text-main)',
  },
  cardDesc: {
    fontSize: '0.85rem',
    color: 'var(--text-muted)',
    lineHeight: '1.5',
    marginBottom: '24px',
  },
  successBanner: {
    display: 'flex',
    alignItems: 'center',
    gap: '10px',
    padding: '12px 16px',
    backgroundColor: 'rgba(76, 175, 80, 0.08)',
    borderRadius: 'var(--radius-md)',
    border: '1px solid rgba(76, 175, 80, 0.2)',
    marginBottom: '20px',
  },
  errorBanner: {
    display: 'flex',
    alignItems: 'center',
    gap: '10px',
    padding: '12px 16px',
    backgroundColor: 'rgba(244, 67, 54, 0.08)',
    borderRadius: 'var(--radius-md)',
    border: '1px solid rgba(244, 67, 54, 0.2)',
    marginBottom: '20px',
  },
  bannerText: {
    fontSize: '0.85rem',
    fontWeight: '600',
    color: 'var(--text-main)',
  },
  form: {
    display: 'flex',
    flexDirection: 'column',
    gap: '20px',
  },
  submitBtn: {
    padding: '14px',
    marginTop: '8px',
  },
  tipsCol: {
    display: 'flex',
    flexDirection: 'column',
  },
  tipsCard: {
    padding: '20px',
    backgroundColor: 'var(--bg-primary)',
  },
  tipsTitle: {
    display: 'flex',
    alignItems: 'center',
    gap: '8px',
    fontSize: '0.95rem',
    fontWeight: '700',
    color: 'var(--text-main)',
    borderBottom: '1px solid var(--border-color)',
    paddingBottom: '10px',
    marginBottom: '14px',
  },
  templateList: {
    display: 'flex',
    flexDirection: 'column',
    gap: '12px',
  },
  templateItem: {
    backgroundColor: 'var(--bg-secondary)',
    border: '1px solid var(--border-color)',
    borderRadius: 'var(--radius-md)',
    padding: '12px',
    cursor: 'pointer',
    transition: 'all var(--transition-fast)',
  },
  templateItem: {
    backgroundColor: 'var(--bg-secondary)',
    border: '1px solid var(--border-color)',
    borderRadius: 'var(--radius-md)',
    padding: '12px',
    cursor: 'pointer',
    transition: 'all var(--transition-fast)',
    '&:hover': {
      borderColor: 'var(--primary)',
      backgroundColor: 'rgba(233, 30, 99, 0.02)',
    }
  },
  itemHeader: {
    fontSize: '0.8rem',
    fontWeight: '700',
    color: 'var(--primary)',
    marginBottom: '4px',
  },
  itemText: {
    fontSize: '0.75rem',
    color: 'var(--text-muted)',
    lineHeight: '1.3',
    whiteSpace: 'nowrap',
    overflow: 'hidden',
    textOverflow: 'ellipsis',
  },
};
