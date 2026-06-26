import React, { useState } from 'react';
import { Heart, Mail, Lock, ShieldAlert, ArrowRight } from 'lucide-react';

export default function Login({ onLoginSuccess }) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      const response = await fetch('http://localhost:5001/api/auth/login', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          loginKey: email,
          password: password,
        }),
      });

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.message || 'Login failed');
      }

      if (data.success) {
        if (data.data.role !== 'Admin') {
          throw new Error('Access denied: You are not authorized as an administrator.');
        }

        // Save token and user details in localStorage
        localStorage.setItem('adminToken', data.data.token);
        localStorage.setItem('adminUser', JSON.stringify(data.data));
        
        onLoginSuccess(data.data);
      } else {
        throw new Error(data.message || 'Invalid credentials');
      }
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={styles.container}>
      <div style={styles.card} className="fade-in">
        <div style={styles.header}>
          <div style={styles.logoContainer}>
            <Heart size={32} color="#FFFFFF" fill="#FFFFFF" />
          </div>
          <h1 style={styles.title}>HeartAble ❤️</h1>
          <p style={styles.subtitle}>Administrative Dashboard</p>
        </div>

        {error && (
          <div style={styles.errorContainer}>
            <ShieldAlert size={20} color="#F44336" />
            <span style={styles.errorText}>{error}</span>
          </div>
        )}

        <form onSubmit={handleSubmit} style={styles.form}>
          <div className="form-group">
            <label className="form-label" htmlFor="email">
              Admin Email
            </label>
            <div style={styles.inputWrapper}>
              <Mail size={18} style={styles.inputIcon} />
              <input
                id="email"
                type="email"
                className="form-control"
                style={styles.input}
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
                placeholder=""
              />
            </div>
          </div>

          <div className="form-group">
            <label className="form-label" htmlFor="password">
              Password
            </label>
            <div style={styles.inputWrapper}>
              <Lock size={18} style={styles.inputIcon} />
              <input
                id="password"
                type="password"
                className="form-control"
                style={styles.input}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
                placeholder=""
              />
            </div>
          </div>

          <button
            type="submit"
            className="btn btn-primary"
            style={styles.submitBtn}
            disabled={loading}
          >
            {loading ? 'Verifying Account...' : 'Access Dashboard'}
            {!loading && <ArrowRight size={18} />}
          </button>
        </form>

        <div style={styles.footer}>
          <p style={styles.footerText}>Secure Admin Gateway • HeartAble</p>
        </div>
      </div>
    </div>
  );
}

const styles = {
  container: {
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    minHeight: '100vh',
    background: 'var(--bg-primary)',
    padding: '20px',
  },
  card: {
    background: 'var(--bg-secondary)',
    border: '1px solid var(--border-color)',
    borderRadius: 'var(--radius-lg)',
    boxShadow: 'var(--shadow-lg)',
    width: '100%',
    maxWidth: '440px',
    padding: '40px',
    textAlign: 'center',
  },
  header: {
    marginBottom: '32px',
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'center',
  },
  logoContainer: {
    width: '60px',
    height: '60px',
    borderRadius: 'var(--radius-full)',
    background: 'var(--gradient-primary)',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    boxShadow: 'var(--gradient-glow)',
    marginBottom: '16px',
  },
  title: {
    fontSize: '2rem',
    fontWeight: '800',
    color: 'var(--text-main)',
    letterSpacing: '-0.03em',
  },
  subtitle: {
    fontSize: '0.95rem',
    color: 'var(--text-muted)',
    fontWeight: '500',
    marginTop: '4px',
  },
  errorContainer: {
    display: 'flex',
    alignItems: 'center',
    gap: '10px',
    padding: '12px 16px',
    backgroundColor: 'rgba(244, 67, 54, 0.08)',
    borderRadius: 'var(--radius-md)',
    border: '1px solid rgba(244, 67, 54, 0.2)',
    marginBottom: '24px',
    textAlign: 'left',
  },
  errorText: {
    fontSize: '0.85rem',
    color: 'var(--danger)',
    fontWeight: '600',
  },
  form: {
    textAlign: 'left',
  },
  inputWrapper: {
    position: 'relative',
    display: 'flex',
    alignItems: 'center',
  },
  inputIcon: {
    position: 'absolute',
    left: '16px',
    color: 'var(--text-light)',
    pointerEvents: 'none',
  },
  input: {
    width: '100%',
    paddingLeft: '48px',
  },
  submitBtn: {
    width: '100%',
    padding: '14px',
    marginTop: '12px',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    gap: '10px',
  },
  footer: {
    marginTop: '32px',
    borderTop: '1px solid var(--border-color)',
    paddingTop: '20px',
  },
  footerText: {
    fontSize: '0.8rem',
    color: 'var(--text-light)',
    fontWeight: '500',
  },
};
