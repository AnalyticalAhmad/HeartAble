import React, { useState, useEffect } from 'react';
import { Flag, Trash2, CheckCircle2, ShieldAlert, ShieldCheck } from 'lucide-react';

export default function ReportsManagement() {
  const [reports, setReports] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [submittingAction, setSubmittingAction] = useState(false);

  useEffect(() => {
    fetchReports();
  }, []);

  const fetchReports = async () => {
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch('http://localhost:5001/api/admin/reports', {
        headers: {
          'Authorization': `Bearer ${token}`,
        },
      });
      const data = await response.json();
      if (data.success) {
        setReports(data.data);
      } else {
        throw new Error(data.message || 'Failed to fetch reports');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleResolve = async (reportId) => {
    setSubmittingAction(true);
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch(`http://localhost:5001/api/admin/reports/${reportId}/resolve`, {
        method: 'PUT',
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json'
        }
      });
      const data = await response.json();
      if (data.success) {
        alert('Report resolved successfully.');
        fetchReports();
      } else {
        throw new Error(data.message);
      }
    } catch (err) {
      alert('Resolve failed: ' + err.message);
    } finally {
      setSubmittingAction(false);
    }
  };

  const handleDelete = async (reportId) => {
    if (!window.confirm('Are you sure you want to DISMISS (delete) this report?')) {
      return;
    }

    setSubmittingAction(true);
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch(`http://localhost:5001/api/admin/reports/${reportId}`, {
        method: 'DELETE',
        headers: {
          'Authorization': `Bearer ${token}`,
        }
      });
      const data = await response.json();
      if (data.success) {
        alert('Report dismissed successfully.');
        fetchReports();
      } else {
        throw new Error(data.message);
      }
    } catch (err) {
      alert('Dismiss failed: ' + err.message);
    } finally {
      setSubmittingAction(false);
    }
  };

  const handleBlockUser = async (userObj) => {
    const isBlocking = userObj.accountStatus === 'Active';
    const actionText = isBlocking ? 'BLOCK' : 'UNBLOCK';
    if (!window.confirm(`Are you sure you want to ${actionText} reported user "${userObj.fullName}"?`)) {
      return;
    }

    setSubmittingAction(true);
    try {
      const token = localStorage.getItem('adminToken');
      const endpoint = isBlocking ? 'block' : 'unblock';
      const response = await fetch(`http://localhost:5001/api/admin/users/${userObj._id}/${endpoint}`, {
        method: 'PUT',
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json'
        }
      });
      const data = await response.json();
      if (data.success) {
        alert(`Reported user has been ${isBlocking ? 'blocked' : 'unblocked'}.`);
        fetchReports();
      } else {
        throw new Error(data.message);
      }
    } catch (err) {
      alert('Action failed: ' + err.message);
    } finally {
      setSubmittingAction(false);
    }
  };

  return (
    <div className="fade-in">
      <div className="page-header">
        <div>
          <h1 className="page-title">Reports Management</h1>
          <p className="page-subtitle">Investigate safety reports, harassment complaints, or fake profile listings.</p>
        </div>
      </div>

      {loading ? (
        <div style={styles.loading}>Retrieving user reports...</div>
      ) : error ? (
        <div style={styles.error}>Error: {error}</div>
      ) : reports.length === 0 ? (
        <div style={styles.emptyState}>
          <Flag size={44} color="var(--text-light)" />
          <h3 style={styles.emptyTitle}>Clear record!</h3>
          <p style={styles.emptyText}>No reports have been filed by users, or all reports have been resolved.</p>
        </div>
      ) : (
        <div style={styles.listContainer}>
          {reports.map((item) => (
            <div key={item._id} className="card" style={styles.reportCard}>
              <div style={styles.cardHeader}>
                <div style={styles.partyRow}>
                  <div style={styles.reportedUserBox}>
                    <span style={styles.partyLabel}>REPORTED ACCOUNT</span>
                    <h4 style={styles.userName}>{item.reportedUserId?.fullName || 'Deleted User'}</h4>
                    <span style={styles.userEmail}>{item.reportedUserId?.email || 'N/A'}</span>
                    {item.reportedUserId && (
                      <span className={`badge badge-${item.reportedUserId.accountStatus.toLowerCase()}`} style={{ marginTop: '6px' }}>
                        Acc: {item.reportedUserId.accountStatus}
                      </span>
                    )}
                  </div>
                  <div style={styles.separatorArrow}>➔</div>
                  <div style={styles.reporterBox}>
                    <span style={styles.partyLabel}>REPORTED BY</span>
                    <h4 style={styles.userName}>{item.reportedByUserId?.fullName || 'Deleted User'}</h4>
                    <span style={styles.userEmail}>{item.reportedByUserId?.email || 'N/A'}</span>
                  </div>
                </div>

                <div style={styles.metaBox}>
                  <span className={`badge badge-${item.status.toLowerCase()}`} style={{ marginBottom: '8px' }}>
                    Report Status: {item.status}
                  </span>
                  <div style={styles.dateLabel}>
                    {new Date(item.createdDate).toLocaleDateString(undefined, {
                      month: 'short',
                      day: 'numeric',
                      year: 'numeric'
                    })}
                  </div>
                </div>
              </div>

              <div style={styles.reasonBox}>
                <h5 style={styles.reasonTitle}>Reason for Report:</h5>
                <p style={styles.reasonText}>"{item.reason}"</p>
                {item.description && (
                  <>
                    <h5 style={{ ...styles.reasonTitle, marginTop: '10px' }}>Evidence / Context:</h5>
                    <p style={styles.descText}>{item.description}</p>
                  </>
                )}
              </div>

              <div style={styles.actionsRow}>
                {item.reportedUserId && (
                  <button
                    className="btn btn-outline"
                    onClick={() => handleBlockUser(item.reportedUserId)}
                    disabled={submittingAction}
                    style={{
                      color: item.reportedUserId.accountStatus === 'Blocked' ? 'var(--success)' : 'var(--danger)',
                      borderColor: item.reportedUserId.accountStatus === 'Blocked' ? 'var(--success)' : 'var(--danger)'
                    }}
                  >
                    {item.reportedUserId.accountStatus === 'Blocked' ? (
                      <>
                        <ShieldCheck size={16} />
                        <span>Unblock Offender</span>
                      </>
                    ) : (
                      <>
                        <ShieldAlert size={16} />
                        <span>Block Offender</span>
                      </>
                    )}
                  </button>
                )}

                <div style={styles.rightActions}>
                  <button
                    className="btn btn-secondary"
                    onClick={() => handleDelete(item._id)}
                    disabled={submittingAction}
                  >
                    <Trash2 size={16} />
                    <span>Dismiss Report</span>
                  </button>

                  {item.status === 'Pending' && (
                    <button
                      className="btn btn-primary"
                      onClick={() => handleResolve(item._id)}
                      disabled={submittingAction}
                    >
                      <CheckCircle2 size={16} />
                      <span>Resolve Report</span>
                    </button>
                  )}
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

const styles = {
  loading: {
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    height: '40vh',
    fontSize: '1.1rem',
    fontWeight: '600',
    color: 'var(--text-muted)'
  },
  error: {
    padding: '20px',
    backgroundColor: 'rgba(244, 67, 54, 0.08)',
    color: 'var(--danger)',
    borderRadius: 'var(--radius-md)',
    fontWeight: '600'
  },
  emptyState: {
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'center',
    justifyContent: 'center',
    padding: '60px 20px',
    backgroundColor: 'var(--bg-secondary)',
    border: '1px solid var(--border-color)',
    borderRadius: 'var(--radius-md)',
    textAlign: 'center'
  },
  emptyTitle: {
    fontSize: '1.15rem',
    fontWeight: '700',
    color: 'var(--text-main)',
    marginTop: '16px',
    marginBottom: '6px'
  },
  emptyText: {
    fontSize: '0.85rem',
    color: 'var(--text-light)'
  },
  listContainer: {
    display: 'flex',
    flexDirection: 'column',
    gap: '20px'
  },
  reportCard: {
    padding: '24px',
    backgroundColor: 'var(--bg-secondary)'
  },
  cardHeader: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    flexWrap: 'wrap',
    gap: '20px',
    borderBottom: '1px solid var(--border-color)',
    paddingBottom: '18px',
    marginBottom: '18px'
  },
  partyRow: {
    display: 'flex',
    alignItems: 'center',
    gap: '24px',
    flexWrap: 'wrap'
  },
  reportedUserBox: {
    minWidth: '180px'
  },
  reporterBox: {
    minWidth: '180px'
  },
  partyLabel: {
    display: 'inline-block',
    fontSize: '0.65rem',
    fontWeight: '800',
    color: 'var(--text-light)',
    letterSpacing: '0.08em',
    marginBottom: '4px'
  },
  userName: {
    fontSize: '1rem',
    fontWeight: '700',
    color: 'var(--text-main)'
  },
  userEmail: {
    fontSize: '0.8rem',
    color: 'var(--text-muted)'
  },
  separatorArrow: {
    fontSize: '1.2rem',
    color: 'var(--text-light)',
    fontWeight: '600'
  },
  metaBox: {
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'flex-end',
    minWidth: '120px'
  },
  dateLabel: {
    fontSize: '0.8rem',
    color: 'var(--text-light)',
    fontWeight: '500'
  },
  reasonBox: {
    backgroundColor: 'rgba(244, 67, 54, 0.02)',
    border: '1.5px solid var(--border-color)',
    borderRadius: 'var(--radius-md)',
    padding: '18px',
    marginBottom: '18px'
  },
  reasonTitle: {
    fontSize: '0.85rem',
    fontWeight: '700',
    color: 'var(--text-muted)',
    marginBottom: '4px'
  },
  reasonText: {
    fontSize: '0.9rem',
    color: 'var(--text-main)',
    fontWeight: '600'
  },
  descText: {
    fontSize: '0.85rem',
    color: 'var(--text-muted)',
    lineHeight: '1.4'
  },
  actionsRow: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    flexWrap: 'wrap',
    gap: '14px'
  },
  rightActions: {
    display: 'flex',
    gap: '12px'
  }
};
