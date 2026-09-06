import React, { useState, useEffect } from 'react';
import {
  UserCheck,
  UserX,
  Eye,
  MapPin,
  Briefcase,
  GraduationCap,
  Calendar,
  Heart,
  Accessibility,
  X,
  AlertCircle
} from 'lucide-react';

export default function ProfileVerification() {
  const [profiles, setProfiles] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [selectedProfile, setSelectedProfile] = useState(null);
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
  const [rejectReason, setRejectReason] = useState('');
  const [showRejectForm, setShowRejectForm] = useState(false);
  const [submittingAction, setSubmittingAction] = useState(false);

  useEffect(() => {
    fetchPendingProfiles();
  }, []);

  const fetchPendingProfiles = async () => {
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch('http://localhost:5001/api/admin/users?status=Pending', {
        headers: {
          'Authorization': `Bearer ${token}`,
        },
      });
      const data = await response.json();
      if (data.success) {
        setProfiles(data.data);
      } else {
        throw new Error(data.message || 'Failed to fetch profiles');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleReviewProfile = async (profileItem) => {
    if (selectedProfile && selectedProfile.user._id === profileItem.user._id) {
      setSelectedProfile(null);
      return;
    }

    setSelectedProfile(profileItem);
    setFullDetails(null);
    setLoadingDetails(true);
    setShowRejectForm(false);
    setRejectReason('');

    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch(`http://localhost:5001/api/admin/users/${profileItem.user._id}`, {
        headers: {
          'Authorization': `Bearer ${token}`,
        },
      });
      const data = await response.json();
      if (data.success) {
        setFullDetails(data.data);
      } else {
        throw new Error(data.message || 'Failed to load details');
      }
    } catch (err) {
      alert('Error fetching user full details: ' + err.message);
    } finally {
      setLoadingDetails(false);
    }
  };

  const handleApprove = async (userId) => {
    if (!window.confirm('Are you sure you want to APPROVE this profile? This will publish the profile immediately.')) {
      return;
    }

    setSubmittingAction(true);
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch(`http://localhost:5001/api/admin/users/${userId}/verify`, {
        method: 'PUT',
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json'
        }
      });
      const data = await response.json();
      if (data.success) {
        alert('Profile approved successfully!');
        setSelectedProfile(null);
        fetchPendingProfiles();
      } else {
        throw new Error(data.message);
      }
    } catch (err) {
      alert('Approval failed: ' + err.message);
    } finally {
      setSubmittingAction(false);
    }
  };

  const handleRejectSubmit = async (e) => {
    e.preventDefault();
    if (!rejectReason.trim()) {
      alert('Please enter a rejection reason.');
      return;
    }

    setSubmittingAction(true);
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch(`http://localhost:5001/api/admin/users/${selectedProfile.user._id}/reject`, {
        method: 'PUT',
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({ reason: rejectReason })
      });
      const data = await response.json();
      if (data.success) {
        alert('Profile rejected successfully.');
        setSelectedProfile(null);
        fetchPendingProfiles();
      } else {
        throw new Error(data.message);
      }
    } catch (err) {
      alert('Rejection failed: ' + err.message);
    } finally {
      setSubmittingAction(false);
    }
  };

  return (
    <div className="fade-in">
      <div className="page-header">
        <div>
          <h1 className="page-title">Profile Verification</h1>
          <p className="page-subtitle">Verify user details and disability disclosures before publication.</p>
        </div>
      </div>

      {loading ? (
        <div style={styles.loading}>Loading pending applications...</div>
      ) : error ? (
        <div style={styles.error}>Error: {error}</div>
      ) : profiles.length === 0 ? (
        <div style={styles.emptyState}>
          <UserCheck size={48} color="var(--text-light)" />
          <h3 style={styles.emptyTitle}>All caught up!</h3>
          <p style={styles.emptyText}>No pending user profiles require verification at this time.</p>
        </div>
      ) : (
        <div className="table-container">
          <table className="custom-table">
            <thead>
              <tr>
                <th>Applicant Name</th>
                <th>Details</th>
                <th>City / Country</th>
                <th>Disability Category</th>
                <th>Submission Date</th>
                <th>Action</th>
              </tr>
            </thead>
            <tbody>
              {profiles.map((item) => (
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
                        <div style={styles.userEmail}>{item.user.email}</div>
                      </div>
                    </div>
                  </td>
                  <td>
                    <div style={styles.detailSnippet}>
                      {item.profile ? `${item.profile.age} yrs • ${item.profile.gender} • ${item.profile.maritalStatus}` : 'Profile Incomplete'}
                    </div>
                  </td>
                  <td>
                    <div style={styles.locationSnippet}>
                      <MapPin size={14} style={{ marginRight: '4px' }} />
                      {item.profile ? `${item.profile.city}, ${item.profile.country}` : 'N/A'}
                    </div>
                  </td>
                  <td>
                    <div style={styles.disabilityTags}>
                      {item.disability?.disabilityCategory && item.disability.disabilityCategory.length > 0 ? (
                        item.disability.disabilityCategory.map((cat, idx) => (
                          <span key={idx} style={styles.disabilityTag}>{cat}</span>
                        ))
                      ) : (
                        <span style={styles.noDisabilityTag}>Not specified</span>
                      )}
                    </div>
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
                    <button
                      className="btn btn-secondary"
                      onClick={() => handleReviewProfile(item)}
                      style={styles.actionBtn}
                    >
                      <Eye size={16} />
                      <span>Review</span>
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* Review Details Modal */}
      {selectedProfile && (
        <div 
          className="modal-overlay" 
          onClick={(e) => {
            if (e.target === e.currentTarget) setSelectedProfile(null);
          }}
        >
          <div className="modal-card" style={styles.modalCardExtended}>
            <button className="modal-close" onClick={() => setSelectedProfile(null)}>
              <X size={18} />
            </button>

            {loadingDetails ? (
              <div style={styles.modalLoading}>Retrieving full profile files...</div>
            ) : (
              <div>
                <div style={styles.modalHeader}>
                  <div style={styles.modalAvatar}>
                    {fullDetails?.profile?.profilePicture ? (
                      <img
                        src={`http://localhost:5001${fullDetails.profile.profilePicture}`}
                        alt={selectedProfile.user.fullName}
                        style={styles.modalAvatarImg}
                        onError={(e) => {
                          e.target.onerror = null;
                          e.target.style.display = 'none';
                        }}
                      />
                    ) : (
                      <span>{selectedProfile.user.fullName.charAt(0).toUpperCase()}</span>
                    )}
                  </div>
                  <div>
                    <h2 style={styles.modalName}>{selectedProfile.user.fullName}</h2>
                    <p style={styles.modalEmail}>{selectedProfile.user.email} • {selectedProfile.user.mobileNumber}</p>
                    <div style={styles.modalBadgeRow}>
                      <span className="badge badge-pending">Verification: Pending</span>
                    </div>
                  </div>
                </div>

                <div style={styles.modalBodyGrid}>
                  {/* Left Column: Personal and Story */}
                  <div style={styles.modalCol}>
                    <div style={styles.sectionCard}>
                      <h3 style={styles.sectionHeader}>
                        <Calendar size={18} color="var(--primary)" />
                        <span>Personal Information</span>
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
                        <Heart size={18} color="var(--primary)" fill="var(--primary)" />
                        <span>Partner Preferences</span>
                      </h3>
                      <div style={styles.detailsList}>
                        <div style={styles.detailRow}>
                          <span style={styles.detailLabel}>Age Preference:</span>
                          <span>{fullDetails?.preferences?.preferredAgeRange?.min || 18} - {fullDetails?.preferences?.preferredAgeRange?.max || 70} Years</span>
                        </div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Preferred Location:</span> <span>{fullDetails?.preferences?.preferredCity || 'Any'}, {fullDetails?.preferences?.preferredCountry || 'Any'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Religion Preference:</span> <span>{fullDetails?.preferences?.religionPreference || 'Any'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Marital Preference:</span> <span>{fullDetails?.preferences?.maritalStatusPreference || 'Any'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Education Preference:</span> <span>{fullDetails?.preferences?.educationPreference || 'Any'}</span></div>
                        <div style={styles.detailRow}>
                          <span style={styles.detailLabel}>Disability Preferences:</span>
                          <span>{fullDetails?.preferences?.disabilityPreference && fullDetails.preferences.disabilityPreference.length > 0 ? fullDetails.preferences.disabilityPreference.join(', ') : 'Any'}</span>
                        </div>
                        {fullDetails?.preferences?.importantQualities && (
                          <div style={styles.detailRowBlock}>
                            <div style={styles.detailLabel}>Important Qualities:</div>
                            <div style={styles.detailBlockText}>{fullDetails.preferences.importantQualities}</div>
                          </div>
                        )}
                      </div>
                    </div>
                  </div>

                  {/* Right Column: About, Story, Lifestyle & Disability */}
                  <div style={styles.modalCol}>
                    <div style={styles.sectionCard}>
                      <h3 style={styles.sectionHeader}>
                        <Accessibility size={18} color="var(--primary)" />
                        <span>Disability Information</span>
                      </h3>
                      <div style={styles.detailsList}>
                        <div style={styles.detailRow}>
                          <span style={styles.detailLabel}>Category:</span>
                          <span style={styles.tagWrapper}>
                            {fullDetails?.disability?.disabilityCategory?.map((cat, idx) => (
                              <span key={idx} style={styles.disabilityTag}>{cat}</span>
                            )) || 'None'}
                          </span>
                        </div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Wheelchair User:</span> <span>{fullDetails?.disability?.wheelchairUser ? 'Yes' : 'No'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Independent Living:</span> <span>{fullDetails?.disability?.independentLiving ? 'Yes' : 'No'}</span></div>
                        
                        <div style={styles.detailRowBlock}>
                          <div style={styles.detailLabel}>Disability Description:</div>
                          <div style={styles.detailBlockText}>{fullDetails?.disability?.disabilityDescription || 'None'}</div>
                        </div>

                        {fullDetails?.disability?.additionalNotes && (
                          <div style={styles.detailRowBlock}>
                            <div style={styles.detailLabel}>Additional Support Notes:</div>
                            <div style={styles.detailBlockText}>{fullDetails.disability.additionalNotes}</div>
                          </div>
                        )}
                      </div>
                    </div>

                    <div style={styles.sectionCard}>
                      <h3 style={styles.sectionHeader}>
                        <Eye size={18} color="var(--primary)" />
                        <span>Lifestyle & Details</span>
                      </h3>
                      <div style={styles.detailsList}>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Family Values:</span> <span>{fullDetails?.profile?.familyValues || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Interests/Hobbies:</span> <span>{fullDetails?.profile?.interests || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Food Preference:</span> <span>{fullDetails?.profile?.foodPreference || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Smoking Preference:</span> <span>{fullDetails?.profile?.smoking || 'Not specified'}</span></div>
                        <div style={styles.detailRow}><span style={styles.detailLabel}>Religious Preference:</span> <span>{fullDetails?.profile?.religiousPreference || 'Not specified'}</span></div>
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

                {/* Modal Footer Controls */}
                <div style={styles.modalFooter}>
                  {!showRejectForm ? (
                    <div style={styles.modalFooterRow}>
                      <button
                        className="btn btn-secondary"
                        onClick={() => setSelectedProfile(null)}
                        style={{ marginRight: 'auto' }}
                      >
                        Close Details
                      </button>
                      <button
                        className="btn btn-outline"
                        style={styles.rejectBtn}
                        onClick={() => setShowRejectForm(true)}
                        disabled={submittingAction}
                      >
                        <UserX size={18} />
                        <span>Reject Profile</span>
                      </button>
                      <button
                        className="btn btn-primary"
                        style={styles.approveBtn}
                        onClick={() => handleApprove(selectedProfile.user._id)}
                        disabled={submittingAction}
                      >
                        <UserCheck size={18} />
                        <span>Approve Profile</span>
                      </button>
                    </div>
                  ) : (
                    <form onSubmit={handleRejectSubmit} style={styles.rejectForm} className="fade-in">
                      <div style={styles.rejectFormHeader}>
                        <AlertCircle size={20} color="var(--danger)" />
                        <h4 style={{ color: 'var(--danger)', fontWeight: '700' }}>Rejection Reason</h4>
                      </div>
                      <p style={styles.rejectFormSub}>
                        Specify the reason this profile is rejected. This will be sent as a notification to the user to correct the issue and resubmit.
                      </p>
                      <textarea
                        className="form-control"
                        rows={3}
                        value={rejectReason}
                        onChange={(e) => setRejectReason(e.target.value)}
                        placeholder="E.g., Your profile picture must show a clear image of yourself. Please update it and submit again."
                        required
                        style={{ width: '100%', marginBottom: '16px' }}
                      />
                      <div style={styles.rejectFormControls}>
                        <button
                          type="button"
                          className="btn btn-secondary"
                          onClick={() => setShowRejectForm(false)}
                          disabled={submittingAction}
                        >
                          Cancel
                        </button>
                        <button
                          type="submit"
                          className="btn btn-danger"
                          disabled={submittingAction}
                        >
                          {submittingAction ? 'Submitting...' : 'Confirm Rejection'}
                        </button>
                      </div>
                    </form>
                  )}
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
    height: '50vh',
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
    padding: '80px 20px',
    backgroundColor: 'var(--bg-secondary)',
    border: '1px solid var(--border-color)',
    borderRadius: 'var(--radius-md)',
    textAlign: 'center'
  },
  emptyTitle: {
    fontSize: '1.25rem',
    fontWeight: '700',
    color: 'var(--text-main)',
    marginTop: '16px',
    marginBottom: '6px'
  },
  emptyText: {
    fontSize: '0.9rem',
    color: 'var(--text-muted)',
    maxWidth: '320px'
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
  detailSnippet: {
    fontSize: '0.9rem',
    color: 'var(--text-muted)',
    fontWeight: '500'
  },
  locationSnippet: {
    display: 'flex',
    alignItems: 'center',
    fontSize: '0.9rem',
    color: 'var(--text-muted)'
  },
  disabilityTags: {
    display: 'flex',
    flexWrap: 'wrap',
    gap: '6px'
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
  noDisabilityTag: {
    fontSize: '0.8rem',
    color: 'var(--text-light)'
  },
  dateSnippet: {
    fontSize: '0.85rem',
    color: 'var(--text-muted)',
    fontWeight: '500'
  },
  actionBtn: {
    padding: '8px 14px',
    fontSize: '0.85rem'
  },
  modalCardExtended: {
    maxWidth: '900px',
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
    gridTemplateColumns: 'repeat(auto-fit, minmax(380px, 1fr))',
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
  cardHeaderSmall: {
    fontSize: '0.95rem',
    fontWeight: '700',
    color: 'var(--text-main)',
    marginBottom: '10px'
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
  storyText: {
    fontSize: '0.85rem',
    color: 'var(--text-muted)',
    lineHeight: '1.5',
    backgroundColor: 'var(--bg-secondary)',
    padding: '12px',
    borderRadius: 'var(--radius-sm)',
    border: '1px solid var(--border-color)'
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
  },
  rejectBtn: {
    padding: '12px 24px'
  },
  approveBtn: {
    padding: '12px 28px',
    flex: 1,
    maxWidth: '280px'
  },
  rejectForm: {
    backgroundColor: 'rgba(244, 67, 54, 0.03)',
    border: '1.5px dashed rgba(244, 67, 54, 0.2)',
    borderRadius: 'var(--radius-md)',
    padding: '20px',
    textAlign: 'left'
  },
  rejectFormHeader: {
    display: 'flex',
    alignItems: 'center',
    gap: '8px',
    marginBottom: '8px'
  },
  rejectFormSub: {
    fontSize: '0.85rem',
    color: 'var(--text-muted)',
    marginBottom: '12px',
    lineHeight: '1.4'
  },
  rejectFormControls: {
    display: 'flex',
    justifyContent: 'flex-end',
    gap: '12px'
  }
};
