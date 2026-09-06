import React, { useState, useEffect } from 'react';
import {
  Search,
  Eye,
  ShieldAlert,
  ShieldCheck,
  Trash2,
  Filter,
  UserCheck,
  UserX,
  X,
  Calendar,
  MapPin,
  Briefcase,
  GraduationCap,
  Accessibility
} from 'lucide-react';

export default function UserManagement() {
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [blockFilter, setBlockFilter] = useState('');
  const [selectedUser, setSelectedUser] = useState(null);
  const [fullDetails, setFullDetails] = useState(null);
  const [loadingDetails, setLoadingDetails] = useState(false);

  const calculateAge = (dobString) => {
    if (!dobString) return '25';
    try {
      let date;
      if (dobString.includes('/')) {
        const parts = dobString.split('/');
        if (parts.length === 3) date = new Date(parts[2], parts[1] - 1, parts[0]);
      } else {
        date = new Date(dobString);
      }
      if (!date || isNaN(date.getTime())) return '25';
      const ageDifMs = Date.now() - date.getTime();
      return Math.abs(new Date(ageDifMs).getUTCFullYear() - 1970);
    } catch { return '25'; }
  };
  const [submittingAction, setSubmittingAction] = useState(false);

  useEffect(() => {
    fetchUsers();
  }, [statusFilter, blockFilter]);

  const fetchUsers = async (searchVal = searchTerm) => {
    setLoading(true);
    try {
      const token = localStorage.getItem('adminToken');
      let url = 'http://localhost:5001/api/admin/users?';
      if (statusFilter) url += `status=${statusFilter}&`;
      if (blockFilter) url += `accountStatus=${blockFilter}&`;
      if (searchVal) url += `search=${encodeURIComponent(searchVal)}&`;

      const response = await fetch(url, {
        headers: {
          'Authorization': `Bearer ${token}`,
        },
      });
      const data = await response.json();
      if (data.success) {
        setUsers(data.data);
      } else {
        throw new Error(data.message || 'Failed to fetch users');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleSearchSubmit = (e) => {
    e.preventDefault();
    fetchUsers(searchTerm);
  };

  const handleViewDetails = async (userItem) => {
    if (selectedUser && selectedUser._id === userItem.user._id) {
      setSelectedUser(null);
      return;
    }

    setSelectedUser(userItem.user);
    setFullDetails(null);
    setLoadingDetails(true);

    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch(`http://localhost:5001/api/admin/users/${userItem.user._id}`, {
        headers: {
          'Authorization': `Bearer ${token}`,
        },
      });
      const data = await response.json();
      if (data.success) {
        setFullDetails(data.data);
      } else {
        throw new Error(data.message || 'Failed to fetch user profile details');
      }
    } catch (err) {
      alert('Error fetching profile: ' + err.message);
    } finally {
      setLoadingDetails(false);
    }
  };

  const handleBlockToggle = async (userObj) => {
    const isBlocking = userObj.accountStatus === 'Active';
    const actionText = isBlocking ? 'BLOCK' : 'UNBLOCK';
    if (!window.confirm(`Are you sure you want to ${actionText} user ${userObj.fullName}?`)) {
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
        alert(`User account ${isBlocking ? 'blocked' : 'unblocked'} successfully!`);
        
        // Refresh details modal if open
        if (selectedUser && selectedUser._id === userObj._id) {
          setSelectedUser(data.data);
        }
        fetchUsers();
      } else {
        throw new Error(data.message);
      }
    } catch (err) {
      alert('Action failed: ' + err.message);
    } finally {
      setSubmittingAction(false);
    }
  };

  const handleDeleteUser = async (userId, userName) => {
    if (!window.confirm(`🔴 CRITICAL ACTION 🔴\nAre you sure you want to PERMANENTLY DELETE user "${userName}"?\nThis deletes their profile, messages, matches, and cannot be undone.`)) {
      return;
    }

    setSubmittingAction(true);
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch(`http://localhost:5001/api/admin/users/${userId}`, {
        method: 'DELETE',
        headers: {
          'Authorization': `Bearer ${token}`
        }
      });
      const data = await response.json();
      if (data.success) {
        alert('User has been completely deleted.');
        setSelectedUser(null);
        fetchUsers();
      } else {
        throw new Error(data.message);
      }
    } catch (err) {
      alert('Deletion failed: ' + err.message);
    } finally {
      setSubmittingAction(false);
    }
  };

  return (
    <div className="fade-in">
      <div className="page-header">
        <div>
          <h1 className="page-title">User Management</h1>
          <p className="page-subtitle">Search, audit, block, or delete user directories.</p>
        </div>
      </div>

      {/* Filter and Search Bar */}
      <div style={styles.filterBar}>
        <form onSubmit={handleSearchSubmit} style={styles.searchForm}>
          <div style={styles.searchContainer}>
            <Search size={18} style={styles.searchIcon} />
            <input
              type="text"
              placeholder="Search by name, email, or mobile..."
              style={styles.searchInput}
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          <button type="submit" className="btn btn-primary" style={styles.searchBtn}>Search</button>
        </form>

        <div style={styles.filtersContainer}>
          <div style={styles.filterWrapper}>
            <Filter size={14} color="var(--text-light)" />
            <select
              style={styles.filterSelect}
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
            >
              <option value="">Verification: All</option>
              <option value="Pending">Pending Review</option>
              <option value="Verified">Verified Accounts</option>
              <option value="Rejected">Rejected Accounts</option>
            </select>
          </div>

          <div style={styles.filterWrapper}>
            <ShieldAlert size={14} color="var(--text-light)" />
            <select
              style={styles.filterSelect}
              value={blockFilter}
              onChange={(e) => setBlockFilter(e.target.value)}
            >
              <option value="">Status: All</option>
              <option value="Active">Active Accounts</option>
              <option value="Blocked">Blocked Accounts</option>
            </select>
          </div>
        </div>
      </div>

      {loading ? (
        <div style={styles.loading}>Retrieving user directory...</div>
      ) : error ? (
        <div style={styles.error}>Error: {error}</div>
      ) : users.length === 0 ? (
        <div style={styles.emptyState}>
          <Search size={40} color="var(--text-light)" />
          <h3 style={styles.emptyTitle}>No matching users found</h3>
          <p style={styles.emptyText}>Adjust your filters or try a different search keyword.</p>
        </div>
      ) : (
        <div className="table-container">
          <table className="custom-table">
            <thead>
              <tr>
                <th>User Details</th>
                <th>Verification</th>
                <th>Acc. Status</th>
                <th>Joined Date</th>
                <th>Operations</th>
              </tr>
            </thead>
            <tbody>
              {users.map((item) => (
                <tr key={item.user._id}>
                  <td>
                    <div style={styles.userInfoCell}>
                      <div style={styles.avatarCell}>
                        {item.profile?.profilePicture ? (
                          <img
                            src={`http://localhost:5001${item.profile.profilePicture}`}
                            alt={item.user.fullName}
                            style={styles.avatarImg}
                            onError={(e) => {
                              e.target.onerror = null;
                              e.target.src = 'https://via.placeholder.com/150';
                            }}
                          />
                        ) : (
                          <span>{item.user.fullName.charAt(0).toUpperCase()}</span>
                        )}
                      </div>
                      <div>
                        <div style={styles.userName}>{item.user.fullName}</div>
                        <div style={styles.userEmail}>{item.user.email} • {item.user.mobileNumber}</div>
                      </div>
                    </div>
                  </td>
                  <td>
                    <span className={`badge badge-${item.user.verificationStatus.toLowerCase()}`}>
                      {item.user.verificationStatus}
                    </span>
                  </td>
                  <td>
                    <span className={`badge badge-${item.user.accountStatus.toLowerCase()}`}>
                      {item.user.accountStatus}
                    </span>
                  </td>
                  <td>
                    <div style={styles.dateSnippet}>
                      {new Date(item.user.createdDate).toLocaleDateString(undefined, {
                        month: 'short',
                        day: 'numeric',
                        year: 'numeric'
                      })}
                    </div>
                  </td>
                  <td>
                    <div style={styles.operationsGroup}>
                      <button
                        className="btn btn-secondary"
                        onClick={() => handleViewDetails(item)}
                        style={styles.opBtn}
                        title="View Full Profile"
                      >
                        <Eye size={15} />
                      </button>
                      <button
                        className="btn btn-outline"
                        onClick={() => handleBlockToggle(item.user)}
                        style={{
                          ...styles.opBtn,
                          color: item.user.accountStatus === 'Blocked' ? 'var(--success)' : 'var(--warning)',
                          borderColor: item.user.accountStatus === 'Blocked' ? 'var(--success)' : 'var(--warning)'
                        }}
                        title={item.user.accountStatus === 'Blocked' ? 'Unblock Account' : 'Block Account'}
                      >
                        {item.user.accountStatus === 'Blocked' ? <ShieldCheck size={15} /> : <ShieldAlert size={15} />}
                      </button>
                      <button
                        className="btn btn-danger"
                        onClick={() => handleDeleteUser(item.user._id, item.user.fullName)}
                        style={styles.opBtn}
                        title="Delete User Permanently"
                      >
                        <Trash2 size={15} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* View User Details Modal */}
      {selectedUser && (
        <div 
          className="modal-overlay" 
          onClick={(e) => {
            if (e.target === e.currentTarget) setSelectedUser(null);
          }}
        >
          <div className="modal-card" style={styles.modalCardExtended}>
            <button className="modal-close" onClick={() => setSelectedUser(null)}>
              <X size={18} />
            </button>

            {loadingDetails ? (
              <div style={styles.modalLoading}>Fetching database files...</div>
            ) : (
              <div>
                <div style={styles.modalHeader}>
                  <div style={styles.modalAvatar}>
                    {fullDetails?.profile?.profilePicture ? (
                      <img
                        src={`http://localhost:5001${fullDetails.profile.profilePicture}`}
                        alt={selectedUser.fullName}
                        style={styles.modalAvatarImg}
                        onError={(e) => {
                          e.target.onerror = null;
                          e.target.style.display = 'none';
                        }}
                      />
                    ) : (
                      <span>{selectedUser.fullName.charAt(0).toUpperCase()}</span>
                    )}
                  </div>
                  <div>
                    <h2 style={styles.modalName}>{selectedUser.fullName}</h2>
                    <p style={styles.modalEmail}>{selectedUser.email} • {selectedUser.mobileNumber}</p>
                    <div style={styles.modalBadgeRow}>
                      <span className={`badge badge-${selectedUser.verificationStatus.toLowerCase()}`} style={{ marginRight: '8px' }}>
                        Verification: {selectedUser.verificationStatus}
                      </span>
                      <span className={`badge badge-${selectedUser.accountStatus.toLowerCase()}`}>
                        Account: {selectedUser.accountStatus}
                      </span>
                    </div>
                  </div>
                </div>

                <div style={styles.modalBodyGrid}>
                  {/* Left Col */}
                  <div style={styles.modalCol}>
                    <div style={styles.sectionCard}>
                      <h3 style={styles.sectionHeader}>
                        <Calendar size={18} color="var(--primary)" />
                        <span>Profile Particulars</span>
                      </h3>
                      <div style={styles.detailsList}>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Age / Gender:</span> <span>{calculateAge(fullDetails?.profile?.dateOfBirth)} Years / {fullDetails?.profile?.gender}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Marital Status:</span> <span>{fullDetails?.profile?.maritalStatus}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Location:</span> <span>{fullDetails?.profile?.city}, {fullDetails?.profile?.country}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Religion / Sect:</span> <span>{fullDetails?.profile?.religion} {fullDetails?.profile?.sect ? `(${fullDetails.profile.sect})` : ''}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Education:</span> <span>{fullDetails?.profile?.education || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Profession:</span> <span>{fullDetails?.profile?.profession || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Employment Status:</span> <span>{fullDetails?.profile?.occupation || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Languages:</span> <span>{fullDetails?.profile?.languagesSpoken && fullDetails.profile.languagesSpoken.length > 0 ? fullDetails.profile.languagesSpoken.join(', ') : 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Height:</span> <span>{fullDetails?.profile?.height || 'Not specified'}</span></div>
                      </div>
                    </div>

                    <div style={styles.sectionCard}>
                      <h3 style={styles.sectionHeader}>
                        <Calendar size={18} color="var(--primary)" />
                        <span>Partner Preferences</span>
                      </h3>
                      <div style={styles.detailsList}>
                        <div style={styles.detailRow}>
                          <span style={styles.detailLabel}>Age Range:</span>
                          <span>{fullDetails?.preferences?.preferredAgeRange?.min || 18} - {fullDetails?.preferences?.preferredAgeRange?.max || 70} Years</span>
                        </div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Religion Pref:</span> <span>{fullDetails?.preferences?.religionPreference || 'Any'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Disability Pref:</span> <span>{fullDetails?.preferences?.disabilityPreference?.join(', ') || 'Any'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Marital Pref:</span> <span>{fullDetails?.preferences?.maritalStatusPreference || 'Any'}</span></div>
                      </div>
                    </div>
                  </div>

                  {/* Right Col */}
                  <div style={styles.modalCol}>
                    <div style={styles.sectionCard}>
                      <h3 style={styles.sectionHeader}>
                        <Accessibility size={18} color="var(--primary)" />
                        <span>Disability Information</span>
                      </h3>
                      <div style={styles.detailsList}>
                        <div style={styles.detailRow}>
                          <span style={styles.detailLabel}>Categories:</span>
                          <span style={styles.tagWrapper}>
                            {fullDetails?.disability?.disabilityCategory?.map((cat, idx) => (
                              <span key={idx} style={styles.disabilityTag}>{cat}</span>
                            )) || 'None'}
                          </span>
                        </div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Wheelchair:</span> <span>{fullDetails?.disability?.wheelchairUser ? 'Yes' : 'No'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Independent Living:</span> <span>{fullDetails?.disability?.independentLiving ? 'Yes' : 'No'}</span></div>
                        <div style={styles.detailRowBlock}>
                          <div style={styles.detailLabel}>Description:</div>
                          <div style={styles.detailBlockText}>{fullDetails?.disability?.disabilityDescription || 'None'}</div>
                        </div>
                      </div>
                    </div>

                    <div style={styles.sectionCard}>
                      <h3 style={styles.sectionHeader}>
                        <Accessibility size={18} color="var(--primary)" />
                        <span>Lifestyle Info</span>
                      </h3>
                      <div style={styles.detailsList}>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Family Values:</span> <span>{fullDetails?.profile?.familyValues || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Hobbies:</span> <span>{fullDetails?.profile?.interests || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Food Preferences:</span> <span>{fullDetails?.profile?.foodPreference || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Smoking:</span> <span>{fullDetails?.profile?.smoking || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Religious Pref:</span> <span>{fullDetails?.profile?.religiousPreference || 'Not specified'}</span></div>
                      </div>
                    </div>

                    {fullDetails?.profile?.aboutMe && (
                      <div style={styles.sectionCard}>
                        <h4 style={styles.cardHeaderSmall}>About Me</h4>
                        <p style={styles.storyText}>{fullDetails.profile.aboutMe}</p>
                      </div>
                    )}

                    {fullDetails?.profile?.myStory && (
                      <div style={styles.sectionCard}>
                        <h4 style={styles.cardHeaderSmall}>My Story</h4>
                        <p style={styles.storyText}>{fullDetails.profile.myStory}</p>
                      </div>
                    )}
                  </div>
                </div>

                {/* Modal Controls */}
                <div style={styles.modalFooter}>
                  <div style={styles.modalFooterRow}>
                    <button
                      className="btn btn-danger"
                      onClick={() => handleDeleteUser(selectedUser._id, selectedUser.fullName)}
                      disabled={submittingAction}
                      style={{ marginRight: 'auto' }}
                    >
                      <Trash2 size={16} />
                      <span>Delete Account</span>
                    </button>

                    <button
                      className="btn btn-secondary"
                      onClick={() => handleBlockToggle(selectedUser)}
                      disabled={submittingAction}
                    >
                      {selectedUser.accountStatus === 'Blocked' ? (
                        <>
                          <ShieldCheck size={16} />
                          <span>Unblock Account</span>
                        </>
                      ) : (
                        <>
                          <ShieldAlert size={16} />
                          <span>Block Account</span>
                        </>
                      )}
                    </button>
                    <button
                      className="btn btn-primary"
                      onClick={() => setSelectedUser(null)}
                    >
                      Close Details
                    </button>
                  </div>
                </div>
              </div>
            )}
          </div>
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
    color: 'var(--text-muted)'
  },
  filterBar: {
    display: 'flex',
    flexWrap: 'wrap',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: '16px',
    marginBottom: '24px'
  },
  searchForm: {
    display: 'flex',
    alignItems: 'center',
    gap: '12px',
    flex: 1,
    minWidth: '320px',
    maxWidth: '540px'
  },
  searchContainer: {
    position: 'relative',
    display: 'flex',
    alignItems: 'center',
    flex: 1
  },
  searchIcon: {
    position: 'absolute',
    left: '14px',
    color: 'var(--text-light)',
    pointerEvents: 'none'
  },
  searchInput: {
    width: '100%',
    fontFamily: 'Outfit',
    fontSize: '0.9rem',
    padding: '10px 14px 10px 42px',
    borderRadius: 'var(--radius-md)',
    border: '1.5px solid var(--border-color)',
    outline: 'none',
    backgroundColor: 'var(--bg-secondary)'
  },
  searchBtn: {
    padding: '10px 20px'
  },
  filtersContainer: {
    display: 'flex',
    gap: '14px'
  },
  filterWrapper: {
    display: 'flex',
    alignItems: 'center',
    gap: '8px',
    backgroundColor: 'var(--bg-secondary)',
    border: '1.5px solid var(--border-color)',
    borderRadius: 'var(--radius-md)',
    padding: '4px 12px'
  },
  filterSelect: {
    border: 'none',
    outline: 'none',
    backgroundColor: 'transparent',
    fontSize: '0.85rem',
    fontWeight: '600',
    color: 'var(--text-muted)',
    cursor: 'pointer'
  },
  userInfoCell: {
    display: 'flex',
    alignItems: 'center',
    gap: '12px'
  },
  avatarCell: {
    width: '40px',
    height: '40px',
    borderRadius: 'var(--radius-full)',
    backgroundColor: 'var(--bg-tertiary)',
    color: 'var(--primary)',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    fontWeight: '700',
    fontSize: '1.1rem',
    overflow: 'hidden'
  },
  avatarImg: {
    width: '100%',
    height: '100%',
    objectFit: 'cover'
  },
  userName: {
    fontWeight: '700',
    color: 'var(--text-main)',
    fontSize: '0.95rem'
  },
  userEmail: {
    fontSize: '0.8rem',
    color: 'var(--text-light)',
    marginTop: '1px'
  },
  dateSnippet: {
    fontSize: '0.85rem',
    color: 'var(--text-muted)',
    fontWeight: '500'
  },
  operationsGroup: {
    display: 'flex',
    gap: '8px'
  },
  opBtn: {
    padding: '8px',
    borderRadius: 'var(--radius-sm)'
  },
  modalCardExtended: {
    maxWidth: '850px',
    width: '95%'
  },
  modalLoading: {
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    height: '40vh',
    fontSize: '1.1rem',
    fontWeight: '600',
    color: 'var(--text-muted)'
  },
  modalHeader: {
    display: 'flex',
    alignItems: 'center',
    gap: '20px',
    borderBottom: '1px solid var(--border-color)',
    paddingBottom: '24px',
    marginBottom: '24px'
  },
  modalAvatar: {
    width: '70px',
    height: '70px',
    borderRadius: 'var(--radius-full)',
    backgroundColor: 'var(--bg-tertiary)',
    color: 'var(--primary)',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    fontWeight: '800',
    fontSize: '1.8rem',
    overflow: 'hidden',
    boxShadow: '0 4px 12px rgba(0,0,0,0.05)'
  },
  modalAvatarImg: {
    width: '100%',
    height: '100%',
    objectFit: 'cover'
  },
  modalName: {
    fontSize: '1.5rem',
    fontWeight: '800',
    color: 'var(--text-main)'
  },
  modalEmail: {
    fontSize: '0.9rem',
    color: 'var(--text-muted)',
    fontWeight: '500',
    marginTop: '2px'
  },
  modalBadgeRow: {
    marginTop: '6px'
  },
  modalBodyGrid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(360px, 1fr))',
    gap: '24px',
    marginBottom: '24px'
  },
  modalCol: {
    display: 'flex',
    flexDirection: 'column',
    gap: '20px'
  },
  sectionCard: {
    backgroundColor: 'var(--bg-primary)',
    borderRadius: 'var(--radius-md)',
    border: '1px solid var(--border-color)',
    padding: '20px'
  },
  sectionHeader: {
    display: 'flex',
    alignItems: 'center',
    gap: '10px',
    fontSize: '1.05rem',
    fontWeight: '700',
    color: 'var(--text-main)',
    borderBottom: '1px solid var(--border-color)',
    paddingBottom: '12px',
    marginBottom: '14px'
  },
  detailsList: {
    display: 'flex',
    flexDirection: 'column',
    gap: '10px'
  },
  detailRow: {
    display: 'flex',
    justifyContent: 'space-between',
    fontSize: '0.9rem',
    lineHeight: '1.4'
  },
  detailLabel: {
    color: 'var(--text-muted)',
    fontWeight: '600'
  },
  tagWrapper: {
    display: 'flex',
    flexWrap: 'wrap',
    gap: '6px',
    justifyContent: 'flex-end'
  },
  disabilityTag: {
    fontSize: '0.75rem',
    fontWeight: '600',
    backgroundColor: 'rgba(233, 30, 99, 0.06)',
    color: 'var(--primary)',
    padding: '3px 8px',
    borderRadius: 'var(--radius-sm)',
    border: '1px solid rgba(233, 30, 99, 0.12)'
  },
  detailRowBlock: {
    display: 'flex',
    flexDirection: 'column',
    gap: '6px',
    marginTop: '4px',
    fontSize: '0.9rem'
  },
  detailBlockText: {
    backgroundColor: 'var(--bg-secondary)',
    borderRadius: 'var(--radius-sm)',
    border: '1px solid var(--border-color)',
    padding: '10px 14px',
    fontSize: '0.85rem',
    color: 'var(--text-muted)',
    lineHeight: '1.4'
  },
  modalFooter: {
    borderTop: '1px solid var(--border-color)',
    paddingTop: '24px',
    marginTop: '8px'
  },
  modalFooterRow: {
    display: 'flex',
    justifyContent: 'flex-end',
    gap: '16px'
  }
};
