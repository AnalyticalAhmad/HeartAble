import React, { useState, useEffect } from 'react';
import { Send, Trash2, Heart, ShieldAlert } from 'lucide-react';

export default function ProposalManagement() {
  const [proposals, setProposals] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [searchTerm, setSearchTerm] = useState('');
  const [submittingAction, setSubmittingAction] = useState(false);

  useEffect(() => {
    fetchProposals();
  }, []);

  const fetchProposals = async () => {
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch('http://localhost:5001/api/admin/proposals', {
        headers: {
          'Authorization': `Bearer ${token}`,
        },
      });
      const data = await response.json();
      if (data.success) {
        setProposals(data.data);
      } else {
        throw new Error(data.message || 'Failed to fetch proposals');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = async (proposalId) => {
    if (!window.confirm('Are you sure you want to DELETE this proposal? This action is permanent and will remove it from both users\' feeds.')) {
      return;
    }

    setSubmittingAction(true);
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch(`http://localhost:5001/api/admin/proposals/${proposalId}`, {
        method: 'DELETE',
        headers: {
          'Authorization': `Bearer ${token}`,
        },
      });
      const data = await response.json();
      if (data.success) {
        alert('Proposal deleted successfully.');
        fetchProposals();
      } else {
        throw new Error(data.message);
      }
    } catch (err) {
      alert('Delete failed: ' + err.message);
    } finally {
      setSubmittingAction(false);
    }
  };

  // Filter proposals by search
  const filteredProposals = proposals.filter((p) => {
    const senderName = p.senderId?.fullName || '';
    const receiverName = p.receiverId?.fullName || '';
    const msg = p.proposalMessage || '';
    const search = searchTerm.toLowerCase();

    return (
      senderName.toLowerCase().includes(search) ||
      receiverName.toLowerCase().includes(search) ||
      msg.toLowerCase().includes(search)
    );
  });

  return (
    <div className="fade-in">
      <div className="page-header">
        <div>
          <h1 className="page-title">Proposal Management</h1>
          <p className="page-subtitle">Monitor communication activities, check for harassment, or clear spam.</p>
        </div>
      </div>

      {/* Search Filter */}
      <div style={styles.searchBar}>
        <input
          type="text"
          placeholder="Filter proposals by sender, receiver, or message contents..."
          style={styles.searchInput}
          value={searchTerm}
          onChange={(e) => setSearchTerm(e.target.value)}
        />
      </div>

      {loading ? (
        <div style={styles.loading}>Retrieving communication logs...</div>
      ) : error ? (
        <div style={styles.error}>Error: {error}</div>
      ) : filteredProposals.length === 0 ? (
        <div style={styles.emptyState}>
          <Send size={44} color="var(--text-light)" />
          <h3 style={styles.emptyTitle}>No proposals found</h3>
          <p style={styles.emptyText}>Either there are no proposals sent yet, or no proposals match your query.</p>
        </div>
      ) : (
        <div style={styles.listContainer}>
          {filteredProposals.map((item) => (
            <div key={item._id} className="card" style={styles.proposalCard}>
              <div style={styles.cardHeader}>
                <div style={styles.userSection}>
                  <div style={styles.userBox}>
                    <span style={styles.roleLabel}>SENDER</span>
                    <h4 style={styles.userName}>{item.senderId?.fullName || 'Deleted User'}</h4>
                    <span style={styles.userEmail}>{item.senderId?.email || 'N/A'}</span>
                  </div>
                  <div style={styles.connector}>
                    <Heart size={20} color="var(--primary)" fill="rgba(233, 30, 99, 0.1)" />
                  </div>
                  <div style={styles.userBox}>
                    <span style={styles.roleLabel}>RECEIVER</span>
                    <h4 style={styles.userName}>{item.receiverId?.fullName || 'Deleted User'}</h4>
                    <span style={styles.userEmail}>{item.receiverId?.email || 'N/A'}</span>
                  </div>
                </div>

                <div style={styles.metaSection}>
                  <span className={`badge badge-${item.status.toLowerCase()}`} style={{ marginBottom: '8px' }}>
                    {item.status}
                  </span>
                  <div style={styles.dateLabel}>
                    {new Date(item.createdDate).toLocaleDateString(undefined, {
                      month: 'short',
                      day: 'numeric',
                      year: 'numeric',
                      hour: '2-digit',
                      minute: '2-digit'
                    })}
                  </div>
                </div>
              </div>

              <div style={styles.messageBox}>
                <h5 style={styles.messageTitle}>Matrimonial Intro Message:</h5>
                <p style={styles.messageText}>"{item.proposalMessage}"</p>
              </div>

              <div style={styles.cardActions}>
                <button
                  className="btn btn-outline"
                  style={styles.deleteBtn}
                  onClick={() => handleDelete(item._id)}
                  disabled={submittingAction}
                >
                  <Trash2 size={16} />
                  <span>Remove Proposal</span>
                </button>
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
  searchBar: {
    marginBottom: '24px'
  },
  searchInput: {
    width: '100%',
    fontFamily: 'Outfit',
    fontSize: '0.9rem',
    padding: '12px 16px',
    borderRadius: 'var(--radius-md)',
    border: '1.5px solid var(--border-color)',
    outline: 'none',
    backgroundColor: 'var(--bg-secondary)'
  },
  listContainer: {
    display: 'flex',
    flexDirection: 'column',
    gap: '20px'
  },
  proposalCard: {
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
    paddingBottom: '16px',
    marginBottom: '16px'
  },
  userSection: {
    display: 'flex',
    alignItems: 'center',
    gap: '24px',
    flexWrap: 'wrap'
  },
  userBox: {
    minWidth: '160px'
  },
  roleLabel: {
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
  connector: {
    width: '40px',
    height: '40px',
    borderRadius: 'var(--radius-full)',
    backgroundColor: 'var(--bg-primary)',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    border: '1.5px solid var(--border-color)'
  },
  metaSection: {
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
  messageBox: {
    backgroundColor: 'var(--bg-primary)',
    borderRadius: 'var(--radius-md)',
    border: '1.5px solid var(--border-color)',
    padding: '16px',
    marginBottom: '16px'
  },
  messageTitle: {
    fontSize: '0.85rem',
    fontWeight: '700',
    color: 'var(--text-muted)',
    marginBottom: '6px'
  },
  messageText: {
    fontSize: '0.9rem',
    color: 'var(--text-main)',
    fontStyle: 'italic',
    lineHeight: '1.5'
  },
  cardActions: {
    display: 'flex',
    justifyContent: 'flex-end'
  },
  deleteBtn: {
    padding: '8px 16px',
    fontSize: '0.85rem',
    borderColor: 'rgba(244, 67, 54, 0.4)',
    color: 'var(--danger)'
  }
};
