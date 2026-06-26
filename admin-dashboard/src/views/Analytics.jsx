import React, { useState, useEffect } from 'react';
import { BarChart3, TrendingUp, Heart, ShieldAlert, Award } from 'lucide-react';

export default function Analytics() {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    fetchAnalytics();
  }, []);

  const fetchAnalytics = async () => {
    try {
      const token = localStorage.getItem('adminToken');
      const response = await fetch('http://localhost:5001/api/admin/analytics', {
        headers: {
          'Authorization': `Bearer ${token}`,
        },
      });
      const resData = await response.json();
      if (resData.success) {
        setData(resData.data);
      } else {
        throw new Error(resData.message || 'Failed to fetch analytics');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return <div style={styles.loading}>Generating premium analytics...</div>;
  }

  if (error) {
    return <div style={styles.error}>Error: {error}</div>;
  }

  // Process User Growth Data
  const growthList = data?.userGrowth || [];
  const maxGrowthVal = growthList.length > 0 ? Math.max(...growthList.map((g) => g.count), 5) : 5;

  // Process Verification Data
  const verifications = data?.verification || [];
  const totalVerified = verifications.find(v => v._id === 'Verified')?.count || 0;
  const totalPending = verifications.find(v => v._id === 'Pending')?.count || 0;
  const totalRejected = verifications.find(v => v._id === 'Rejected')?.count || 0;
  const totalVerifSum = totalVerified + totalPending + totalRejected || 1;

  // Process Proposals Data
  const proposals = data?.proposals || [];
  const propPending = proposals.find(p => p._id === 'Pending')?.count || 0;
  const propAccepted = proposals.find(p => p._id === 'Accepted')?.count || 0;
  const propRejected = proposals.find(p => p._id === 'Rejected')?.count || 0;
  const totalPropSum = propPending + propAccepted + propRejected || 1;

  // Format month helpers
  const getMonthName = (mNum) => {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[mNum - 1] || 'N/A';
  };

  return (
    <div className="fade-in">
      <div className="page-header">
        <div>
          <h1 className="page-title">Analytics Center</h1>
          <p className="page-subtitle">Interactive statistics of platform membership growth and matching actions.</p>
        </div>
      </div>

      {/* Main Charts Row */}
      <div style={styles.chartsGrid}>
        {/* SVG Growth Bar Chart */}
        <div className="card" style={styles.chartCard}>
          <div style={styles.cardHeader}>
            <TrendingUp size={20} color="var(--primary)" />
            <h3 style={styles.cardTitle}>Membership Growth (Last 6 Months)</h3>
          </div>
          
          {growthList.length === 0 ? (
            <div style={styles.noChartData}>Not enough growth history recorded yet.</div>
          ) : (
            <div style={styles.svgWrapper}>
              <svg viewBox="0 0 500 240" style={styles.svg}>
                {/* Grid Lines */}
                {[0, 0.25, 0.5, 0.75, 1].map((ratio, idx) => {
                  const y = 20 + ratio * 160;
                  const labelVal = Math.round(maxGrowthVal * (1 - ratio));
                  return (
                    <g key={idx}>
                      <line x1="40" y1={y} x2="480" y2={y} stroke="var(--border-color)" strokeWidth="1" strokeDasharray="4 4" />
                      <text x="15" y={y + 4} fill="var(--text-light)" fontSize="10" textAnchor="middle">{labelVal}</text>
                    </g>
                  );
                })}

                {/* Bars & Labels */}
                {growthList.map((item, idx) => {
                  const x = 70 + idx * 72;
                  const barHeight = (item.count / maxGrowthVal) * 160;
                  const y = 180 - barHeight;
                  const monthStr = getMonthName(item._id.month);

                  return (
                    <g key={idx} style={styles.barGroup}>
                      <rect
                        x={x - 18}
                        y={y}
                        width="36"
                        height={barHeight}
                        fill="url(#gradient-accent)"
                        rx="6"
                        style={styles.svgRect}
                      />
                      {/* Count Indicator on top */}
                      <text x={x} y={y - 8} fill="var(--primary)" fontSize="11" fontWeight="700" textAnchor="middle">
                        {item.count}
                      </text>
                      {/* Month Label below */}
                      <text x={x} y="202" fill="var(--text-muted)" fontSize="12" fontWeight="600" textAnchor="middle">
                        {monthStr}
                      </text>
                      <text x={x} y="216" fill="var(--text-light)" fontSize="9" textAnchor="middle">
                        {item._id.year}
                      </text>
                    </g>
                  );
                })}
                
                {/* Definitions for Gradients */}
                <defs>
                  <linearGradient id="gradient-accent" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="0%" stopColor="#FF8A65" />
                    <stop offset="100%" stopColor="#E91E63" />
                  </linearGradient>
                </defs>
              </svg>
            </div>
          )}
        </div>

        {/* Verification Distributions */}
        <div className="card" style={styles.breakdownCard}>
          <div style={styles.cardHeader}>
            <Award size={20} color="var(--primary)" />
            <h3 style={styles.cardTitle}>Profile Auditing Distributions</h3>
          </div>
          
          <div style={styles.progressSection}>
            <div style={styles.progressRow}>
              <div style={styles.progressLabel}>
                <span style={{ ...styles.colorDot, backgroundColor: 'var(--success)' }}></span>
                <span style={styles.labelText}>Verified Profiles</span>
              </div>
              <span style={styles.labelCount}>{totalVerified} ({Math.round((totalVerified / totalVerifSum) * 100)}%)</span>
            </div>
            <div style={styles.progressBarBg}>
              <div style={{ ...styles.progressBarFill, width: `${(totalVerified / totalVerifSum) * 100}%`, backgroundColor: 'var(--success)' }}></div>
            </div>

            <div style={styles.progressRow}>
              <div style={styles.progressLabel}>
                <span style={{ ...styles.colorDot, backgroundColor: 'var(--warning)' }}></span>
                <span style={styles.labelText}>Pending Profiles</span>
              </div>
              <span style={styles.labelCount}>{totalPending} ({Math.round((totalPending / totalVerifSum) * 100)}%)</span>
            </div>
            <div style={styles.progressBarBg}>
              <div style={{ ...styles.progressBarFill, width: `${(totalPending / totalVerifSum) * 100}%`, backgroundColor: 'var(--warning)' }}></div>
            </div>

            <div style={styles.progressRow}>
              <div style={styles.progressLabel}>
                <span style={{ ...styles.colorDot, backgroundColor: 'var(--danger)' }}></span>
                <span style={styles.labelText}>Rejected Profiles</span>
              </div>
              <span style={styles.labelCount}>{totalRejected} ({Math.round((totalRejected / totalVerifSum) * 100)}%)</span>
            </div>
            <div style={styles.progressBarBg}>
              <div style={{ ...styles.progressBarFill, width: `${(totalRejected / totalVerifSum) * 100}%`, backgroundColor: 'var(--danger)' }}></div>
            </div>
          </div>

          <div style={styles.metricCallout}>
            <div style={styles.calloutItem}>
              <span style={styles.calloutNum}>{totalVerified + totalPending + totalRejected}</span>
              <span style={styles.calloutLabel}>Total Profiles</span>
            </div>
            <div style={styles.calloutItem}>
              <span style={styles.calloutNum}>
                {totalVerifSum > 0 ? Math.round((totalVerified / totalVerifSum) * 100) : 0}%
              </span>
              <span style={styles.calloutLabel}>Approval Rate</span>
            </div>
          </div>
        </div>
      </div>

      {/* Proposals Breakdown Row */}
      <div style={styles.secondaryAnalyticsGrid}>
        <div className="card" style={{ flex: 1 }}>
          <div style={styles.cardHeader}>
            <Heart size={20} color="var(--primary)" fill="rgba(233, 30, 99, 0.1)" />
            <h3 style={styles.cardTitle}>Matrimonial Proposal Success Funnel</h3>
          </div>
          
          <div style={styles.funnelFlex}>
            <div style={styles.funnelCard}>
              <span style={styles.funnelVal}>{propAccepted}</span>
              <span style={styles.funnelLabel}>Accepted Proposals</span>
              <div style={{ ...styles.progressBarBg, marginTop: '8px' }}>
                <div style={{ ...styles.progressBarFill, width: `${(propAccepted / totalPropSum) * 100}%`, backgroundColor: 'var(--success)' }}></div>
              </div>
            </div>

            <div style={styles.funnelCard}>
              <span style={styles.funnelVal}>{propPending}</span>
              <span style={styles.funnelLabel}>Pending Responses</span>
              <div style={{ ...styles.progressBarBg, marginTop: '8px' }}>
                <div style={{ ...styles.progressBarFill, width: `${(propPending / totalPropSum) * 100}%`, backgroundColor: 'var(--warning)' }}></div>
              </div>
            </div>

            <div style={styles.funnelCard}>
              <span style={styles.funnelVal}>{propRejected}</span>
              <span style={styles.funnelLabel}>Rejected Proposals</span>
              <div style={{ ...styles.progressBarBg, marginTop: '8px' }}>
                <div style={{ ...styles.progressBarFill, width: `${(propRejected / totalPropSum) * 100}%`, backgroundColor: 'var(--danger)' }}></div>
              </div>
            </div>
          </div>
        </div>

        <div className="card" style={styles.reportStatsCard}>
          <div style={styles.cardHeader}>
            <ShieldAlert size={20} color="var(--danger)" />
            <h3 style={styles.cardTitle}>Report Safety Resolution Status</h3>
          </div>
          <div style={styles.calloutGrid}>
            <div style={styles.statBox}>
              <h4 style={{ ...styles.statNum, color: 'var(--text-main)' }}>{data?.reports?.total || 0}</h4>
              <span style={styles.statLabel}>Reports Submitted</span>
            </div>
            <div style={styles.statBox}>
              <h4 style={{ ...styles.statNum, color: 'var(--success)' }}>{data?.reports?.resolved || 0}</h4>
              <span style={styles.statLabel}>Reports Resolved</span>
            </div>
            <div style={styles.statBox}>
              <h4 style={{ ...styles.statNum, color: 'var(--warning)' }}>{data?.reports?.pending || 0}</h4>
              <span style={styles.statLabel}>Reports Unresolved</span>
            </div>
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
  chartsGrid: {
    display: 'grid',
    gridTemplateColumns: '1fr 340px',
    gap: '24px',
    marginBottom: '24px',
    alignItems: 'stretch'
  },
  chartCard: {
    padding: '24px',
    display: 'flex',
    flexDirection: 'column',
  },
  cardHeader: {
    display: 'flex',
    alignItems: 'center',
    gap: '10px',
    marginBottom: '20px',
  },
  cardTitle: {
    fontSize: '1.05rem',
    fontWeight: '700',
    color: 'var(--text-main)',
  },
  svgWrapper: {
    position: 'relative',
    width: '100%',
    flex: 1,
  },
  svg: {
    width: '100%',
    height: 'auto',
  },
  noChartData: {
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    height: '180px',
    fontSize: '0.9rem',
    color: 'var(--text-light)',
    border: '1.5px dashed var(--border-color)',
    borderRadius: 'var(--radius-md)'
  },
  breakdownCard: {
    padding: '24px',
    display: 'flex',
    flexDirection: 'column',
    justifyContent: 'space-between'
  },
  progressSection: {
    display: 'flex',
    flexDirection: 'column',
    gap: '12px',
    marginBottom: '20px',
  },
  progressRow: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    fontSize: '0.85rem',
    fontWeight: '600',
  },
  progressLabel: {
    display: 'flex',
    alignItems: 'center',
    gap: '8px'
  },
  colorDot: {
    width: '10px',
    height: '10px',
    borderRadius: 'var(--radius-full)'
  },
  labelText: {
    color: 'var(--text-muted)'
  },
  labelCount: {
    color: 'var(--text-main)'
  },
  progressBarBg: {
    height: '8px',
    backgroundColor: 'var(--bg-tertiary)',
    borderRadius: 'var(--radius-full)',
    overflow: 'hidden',
    width: '100%',
    marginBottom: '8px'
  },
  progressBarFill: {
    height: '100%',
    borderRadius: 'var(--radius-full)',
    transition: 'width var(--transition-normal)'
  },
  metricCallout: {
    display: 'flex',
    borderTop: '1px solid var(--border-color)',
    paddingTop: '16px',
    marginTop: 'auto',
  },
  calloutItem: {
    flex: 1,
    textAlign: 'center',
    borderRight: '1px solid var(--border-color)',
    '&:last-child': {
      borderRight: 'none'
    }
  },
  calloutNum: {
    display: 'block',
    fontSize: '1.5rem',
    fontWeight: '800',
    color: 'var(--primary)',
    lineHeight: '1.2'
  },
  calloutLabel: {
    fontSize: '0.75rem',
    color: 'var(--text-light)',
    fontWeight: '600',
    textTransform: 'uppercase'
  },
  secondaryAnalyticsGrid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))',
    gap: '24px'
  },
  funnelFlex: {
    display: 'grid',
    gridTemplateColumns: 'repeat(3, 1fr)',
    gap: '14px',
    marginTop: '8px'
  },
  funnelCard: {
    backgroundColor: 'var(--bg-primary)',
    border: '1px solid var(--border-color)',
    borderRadius: 'var(--radius-md)',
    padding: '16px',
    textAlign: 'center'
  },
  funnelVal: {
    fontSize: '1.6rem',
    fontWeight: '800',
    color: 'var(--text-main)',
    display: 'block',
    lineHeight: '1.1'
  },
  funnelLabel: {
    fontSize: '0.75rem',
    color: 'var(--text-muted)',
    fontWeight: '600',
    display: 'block',
    marginTop: '4px'
  },
  reportStatsCard: {
    padding: '24px',
    flex: 1
  },
  calloutGrid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(3, 1fr)',
    gap: '12px',
    marginTop: '12px'
  },
  statBox: {
    textAlign: 'center',
    padding: '12px',
    backgroundColor: 'var(--bg-primary)',
    border: '1px solid var(--border-color)',
    borderRadius: 'var(--radius-md)'
  },
  statNum: {
    fontSize: '1.6rem',
    fontWeight: '800',
    lineHeight: '1.2'
  },
  statLabel: {
    display: 'block',
    fontSize: '0.75rem',
    color: 'var(--text-muted)',
    fontWeight: '600',
    marginTop: '4px'
  }
};
