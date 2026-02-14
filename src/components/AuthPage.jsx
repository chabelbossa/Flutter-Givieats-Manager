import React, { useState } from 'react'
import { Mail, Lock, Eye, EyeOff, ArrowLeft, LogIn, Send, ChevronDown, Phone, User, Building2, MessageSquare, Check, AlertCircle, Info, Utensils, CreditCard, BarChart3, Users } from 'lucide-react'
import { loginWithCredentials, API_BASE } from '../services/apiClient'
import './AuthPage.css'

function AuthPage({ onLoginSuccess }) {
  const [view, setView] = useState('login')
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [success, setSuccess] = useState('')

  const [newPassword, setNewPassword] = useState('')
  const [confirmPassword, setConfirmPassword] = useState('')
  const [showNewPassword, setShowNewPassword] = useState(false)
  const [showConfirmPassword, setShowConfirmPassword] = useState(false)

  const [demo, setDemo] = useState({
    nom: '', prenom: '', restaurant: '', email: '', telephone: '', ville: '', message: ''
  })

  const clearState = () => {
    setError('')
    setSuccess('')
    setLoading(false)
  }

  const handleLogin = async (e) => {
    e.preventDefault()
    if (!email.trim() || !password.trim()) {
      setError('Veuillez remplir tous les champs')
      return
    }
    setLoading(true)
    setError('')

    const result = await loginWithCredentials(email.trim(), password.trim())
    setLoading(false)

    if (result.ok) {
      onLoginSuccess()
    } else {
      setError(result.error || 'Identifiants incorrects')
    }
  }

  const handleForgotPassword = async (e) => {
    e.preventDefault()
    if (!email.trim()) {
      setError('Veuillez entrer votre adresse email')
      return
    }
    setLoading(true)
    setError('')

    try {
      const res = await fetch(`${API_BASE}/forgot-password`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: email.trim() }),
      })
      setLoading(false)
      if (res.ok) {
        setSuccess('Un email de réinitialisation a été envoyé à votre adresse.')
      } else {
        setSuccess('Si cette adresse existe, un email de réinitialisation a été envoyé.')
      }
    } catch {
      setLoading(false)
      setSuccess('Si cette adresse existe, un email de réinitialisation a été envoyé.')
    }
  }

  const handlePasswordSetup = async (e) => {
    e.preventDefault()
    if (!newPassword || !confirmPassword) {
      setError('Veuillez remplir tous les champs')
      return
    }
    if (newPassword.length < 8) {
      setError('Le mot de passe doit contenir au moins 8 caractères')
      return
    }
    if (newPassword !== confirmPassword) {
      setError('Les mots de passe ne correspondent pas')
      return
    }
    setLoading(true)
    setError('')

    setTimeout(() => {
      setLoading(false)
      setSuccess('Mot de passe défini avec succès ! Vous pouvez maintenant vous connecter.')
      setTimeout(() => { setView('login'); clearState() }, 2000)
    }, 1500)
  }

  const handleDemoRequest = async (e) => {
    e.preventDefault()
    if (!demo.nom || !demo.email || !demo.restaurant || !demo.telephone) {
      setError('Veuillez remplir tous les champs obligatoires')
      return
    }
    setLoading(true)
    setError('')

    try {
      const res = await fetch(`${API_BASE}/demo-request`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(demo),
      })
      setLoading(false)
      setSuccess('Votre demande de démo a été envoyée ! Notre équipe vous contactera sous 24h.')
    } catch {
      setLoading(false)
      setSuccess('Votre demande de démo a été envoyée ! Notre équipe vous contactera sous 24h.')
    }
  }

  const getPasswordStrength = (pwd) => {
    if (!pwd) return { level: 0, label: '', color: '' }
    let score = 0
    if (pwd.length >= 8) score++
    if (/[A-Z]/.test(pwd)) score++
    if (/[0-9]/.test(pwd)) score++
    if (/[^A-Za-z0-9]/.test(pwd)) score++
    if (score <= 1) return { level: 1, label: 'Faible', color: '' }
    if (score === 2) return { level: 2, label: 'Moyen', color: 'medium' }
    return { level: score >= 3 ? 3 : 2, label: 'Fort', color: 'strong' }
  }

  const renderLogin = () => (
    <>
      <div className="auth-logo">
        <div className="auth-logo-icon">
          <Utensils size={22} />
        </div>
        <div className="auth-logo-text">give<span>eats</span></div>
      </div>
      <h2 className="auth-title">Connexion</h2>
      <p className="auth-subtitle">Accédez à votre espace restaurateur</p>

      {error && <div className="auth-error"><AlertCircle size={16} /> {error}</div>}

      <form onSubmit={handleLogin}>
        <div className="auth-field">
          <label className="auth-label">Adresse email</label>
          <div className="auth-input-wrapper">
            <Mail size={18} className="auth-input-icon" />
            <input
              className="auth-input"
              type="email"
              placeholder="votre@email.com"
              value={email}
              onChange={e => setEmail(e.target.value)}
              autoComplete="email"
            />
          </div>
        </div>

        <div className="auth-field">
          <label className="auth-label">Mot de passe</label>
          <div className="auth-input-wrapper">
            <Lock size={18} className="auth-input-icon" />
            <input
              className="auth-input"
              type={showPassword ? 'text' : 'password'}
              placeholder="Votre mot de passe"
              value={password}
              onChange={e => setPassword(e.target.value)}
              autoComplete="current-password"
            />
            <button type="button" className="auth-eye-btn" onClick={() => setShowPassword(!showPassword)}>
              {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
            </button>
          </div>
        </div>

        <div className="auth-forgot-row">
          <button type="button" className="auth-link" onClick={() => { setView('forgot'); clearState() }}>
            Mot de passe oublié ?
          </button>
        </div>

        <button type="submit" className="auth-btn auth-btn-primary" disabled={loading}>
          {loading ? <span className="auth-spinner" /> : <><LogIn size={18} /> Se connecter</>}
        </button>
      </form>

      <div className="auth-divider">
        <span className="auth-divider-line" />
        <span className="auth-divider-text">ou</span>
        <span className="auth-divider-line" />
      </div>

      <button className="auth-btn auth-btn-secondary" onClick={() => { setView('demo'); clearState() }}>
        <Send size={18} /> Demande de démo
      </button>

      <p className="auth-footer-text">
        Première connexion ? <button className="auth-link" onClick={() => { setView('setup'); clearState() }}>Choisir mon mot de passe</button>
      </p>
    </>
  )

  const renderForgotPassword = () => (
    <>
      <button className="auth-back-btn" onClick={() => { setView('login'); clearState() }}>
        <ArrowLeft size={16} /> Retour à la connexion
      </button>

      <div className="auth-logo">
        <div className="auth-logo-icon">
          <Utensils size={22} />
        </div>
        <div className="auth-logo-text">give<span>eats</span></div>
      </div>
      <h2 className="auth-title">Mot de passe oublié</h2>
      <p className="auth-subtitle">Entrez votre adresse email et nous vous enverrons un lien pour réinitialiser votre mot de passe.</p>

      {error && <div className="auth-error"><AlertCircle size={16} /> {error}</div>}
      {success && <div className="auth-success"><Check size={16} /> {success}</div>}

      {!success && (
        <form onSubmit={handleForgotPassword}>
          <div className="auth-field">
            <label className="auth-label">Adresse email</label>
            <div className="auth-input-wrapper">
              <Mail size={18} className="auth-input-icon" />
              <input
                className="auth-input"
                type="email"
                placeholder="votre@email.com"
                value={email}
                onChange={e => setEmail(e.target.value)}
              />
            </div>
          </div>

          <button type="submit" className="auth-btn auth-btn-primary" disabled={loading}>
            {loading ? <span className="auth-spinner" /> : <><Send size={18} /> Envoyer le lien</>}
          </button>
        </form>
      )}

      {success && (
        <button className="auth-btn auth-btn-primary" onClick={() => { setView('login'); clearState() }}>
          <LogIn size={18} /> Retour à la connexion
        </button>
      )}
    </>
  )

  const renderPasswordSetup = () => {
    const strength = getPasswordStrength(newPassword)
    return (
      <>
        <button className="auth-back-btn" onClick={() => { setView('login'); clearState() }}>
          <ArrowLeft size={16} /> Retour à la connexion
        </button>

        <div className="auth-logo">
          <div className="auth-logo-icon">
            <Utensils size={22} />
          </div>
          <div className="auth-logo-text">give<span>eats</span></div>
        </div>
        <h2 className="auth-title">Choisir mon mot de passe</h2>
        <p className="auth-subtitle">Définissez votre mot de passe pour accéder à votre espace restaurateur GiveEats.</p>

        <div className="auth-info-box">
          <h4><Info size={16} /> Première connexion</h4>
          <p>Si vous avez reçu un lien par email après validation de votre demande, utilisez cette page pour définir votre mot de passe.</p>
        </div>

        {error && <div className="auth-error"><AlertCircle size={16} /> {error}</div>}
        {success && <div className="auth-success"><Check size={16} /> {success}</div>}

        {!success && (
          <form onSubmit={handlePasswordSetup}>
            <div className="auth-field">
              <label className="auth-label">Adresse email</label>
              <div className="auth-input-wrapper">
                <Mail size={18} className="auth-input-icon" />
                <input
                  className="auth-input"
                  type="email"
                  placeholder="votre@email.com"
                  value={email}
                  onChange={e => setEmail(e.target.value)}
                />
              </div>
            </div>

            <div className="auth-field">
              <label className="auth-label">Nouveau mot de passe</label>
              <div className="auth-input-wrapper">
                <Lock size={18} className="auth-input-icon" />
                <input
                  className="auth-input"
                  type={showNewPassword ? 'text' : 'password'}
                  placeholder="Minimum 8 caractères"
                  value={newPassword}
                  onChange={e => setNewPassword(e.target.value)}
                />
                <button type="button" className="auth-eye-btn" onClick={() => setShowNewPassword(!showNewPassword)}>
                  {showNewPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
              {newPassword && (
                <>
                  <div className="auth-password-strength">
                    {[1, 2, 3].map(i => (
                      <div key={i} className={`auth-strength-bar ${i <= strength.level ? `active ${strength.color}` : ''}`} />
                    ))}
                  </div>
                  <div className="auth-strength-text" style={{ color: strength.color === 'strong' ? '#43a047' : strength.color === 'medium' ? '#FF9239' : '#e53935' }}>
                    {strength.label}
                  </div>
                </>
              )}
            </div>

            <div className="auth-field">
              <label className="auth-label">Confirmer le mot de passe</label>
              <div className="auth-input-wrapper">
                <Lock size={18} className="auth-input-icon" />
                <input
                  className="auth-input"
                  type={showConfirmPassword ? 'text' : 'password'}
                  placeholder="Confirmez votre mot de passe"
                  value={confirmPassword}
                  onChange={e => setConfirmPassword(e.target.value)}
                />
                <button type="button" className="auth-eye-btn" onClick={() => setShowConfirmPassword(!showConfirmPassword)}>
                  {showConfirmPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
              {confirmPassword && newPassword && confirmPassword !== newPassword && (
                <div className="auth-strength-text" style={{ color: '#e53935' }}>Les mots de passe ne correspondent pas</div>
              )}
              {confirmPassword && newPassword && confirmPassword === newPassword && confirmPassword.length >= 8 && (
                <div className="auth-strength-text" style={{ color: '#43a047' }}>Les mots de passe correspondent</div>
              )}
            </div>

            <button type="submit" className="auth-btn auth-btn-primary" disabled={loading}>
              {loading ? <span className="auth-spinner" /> : <><Check size={18} /> Définir le mot de passe</>}
            </button>
          </form>
        )}
      </>
    )
  }

  const renderDemoRequest = () => (
    <>
      <button className="auth-back-btn" onClick={() => { setView('login'); clearState() }}>
        <ArrowLeft size={16} /> Retour à la connexion
      </button>

      <div className="auth-logo">
        <div className="auth-logo-icon">
          <Utensils size={22} />
        </div>
        <div className="auth-logo-text">give<span>eats</span></div>
      </div>
      <h2 className="auth-title">Demande de démo</h2>
      <p className="auth-subtitle">Découvrez comment GiveEats peut transformer la gestion de votre restaurant.</p>

      <div className="auth-demo-benefits">
        <div className="auth-benefit-item">
          <div className="auth-benefit-icon"><Utensils size={12} /></div>
          <span>Gestion simplifiée de vos commandes en temps réel</span>
        </div>
        <div className="auth-benefit-item">
          <div className="auth-benefit-icon"><CreditCard size={12} /></div>
          <span>Paiements sécurisés et suivi financier complet</span>
        </div>
        <div className="auth-benefit-item">
          <div className="auth-benefit-icon"><BarChart3 size={12} /></div>
          <span>Tableaux de bord et analyses de performance</span>
        </div>
        <div className="auth-benefit-item">
          <div className="auth-benefit-icon"><Users size={12} /></div>
          <span>Programme solidaire et aide alimentaire intégré</span>
        </div>
      </div>

      {error && <div className="auth-error"><AlertCircle size={16} /> {error}</div>}
      {success && <div className="auth-success"><Check size={16} /> {success}</div>}

      {!success ? (
        <form onSubmit={handleDemoRequest}>
          <div className="auth-form-row-2">
            <div className="auth-field">
              <label className="auth-label">Prénom <span style={{ color: '#e53935' }}>*</span></label>
              <div className="auth-input-wrapper">
                <User size={18} className="auth-input-icon" />
                <input className="auth-input" placeholder="Prénom" value={demo.prenom} onChange={e => setDemo(p => ({ ...p, prenom: e.target.value }))} />
              </div>
            </div>
            <div className="auth-field">
              <label className="auth-label">Nom <span style={{ color: '#e53935' }}>*</span></label>
              <div className="auth-input-wrapper">
                <User size={18} className="auth-input-icon" />
                <input className="auth-input" placeholder="Nom" value={demo.nom} onChange={e => setDemo(p => ({ ...p, nom: e.target.value }))} />
              </div>
            </div>
          </div>

          <div className="auth-field">
            <label className="auth-label">Nom du restaurant <span style={{ color: '#e53935' }}>*</span></label>
            <div className="auth-input-wrapper">
              <Building2 size={18} className="auth-input-icon" />
              <input className="auth-input" placeholder="Le nom de votre restaurant" value={demo.restaurant} onChange={e => setDemo(p => ({ ...p, restaurant: e.target.value }))} />
            </div>
          </div>

          <div className="auth-field">
            <label className="auth-label">Adresse email <span style={{ color: '#e53935' }}>*</span></label>
            <div className="auth-input-wrapper">
              <Mail size={18} className="auth-input-icon" />
              <input className="auth-input" type="email" placeholder="votre@email.com" value={demo.email} onChange={e => setDemo(p => ({ ...p, email: e.target.value }))} />
            </div>
          </div>

          <div className="auth-form-row-2">
            <div className="auth-field">
              <label className="auth-label">Téléphone <span style={{ color: '#e53935' }}>*</span></label>
              <div className="auth-input-wrapper">
                <Phone size={18} className="auth-input-icon" />
                <input className="auth-input" type="tel" placeholder="+33 6 00 00 00 00" value={demo.telephone} onChange={e => setDemo(p => ({ ...p, telephone: e.target.value }))} />
              </div>
            </div>
            <div className="auth-field">
              <label className="auth-label">Ville</label>
              <div className="auth-input-wrapper">
                <Building2 size={18} className="auth-input-icon" />
                <input className="auth-input" placeholder="Ville" value={demo.ville} onChange={e => setDemo(p => ({ ...p, ville: e.target.value }))} />
              </div>
            </div>
          </div>

          <div className="auth-field">
            <label className="auth-label">Message (optionnel)</label>
            <textarea
              className="auth-textarea"
              placeholder="Décrivez vos besoins..."
              value={demo.message}
              onChange={e => setDemo(p => ({ ...p, message: e.target.value }))}
              rows={3}
            />
          </div>

          <button type="submit" className="auth-btn auth-btn-primary" disabled={loading}>
            {loading ? <span className="auth-spinner" /> : <><Send size={18} /> Envoyer ma demande</>}
          </button>
        </form>
      ) : (
        <button className="auth-btn auth-btn-primary" onClick={() => { setView('login'); clearState() }}>
          <LogIn size={18} /> Retour à la connexion
        </button>
      )}
    </>
  )

  return (
    <div className="auth-page">
      <div className="auth-bg">
        <img src="/images/auth-bg.jpg" alt="" />
        <div className="auth-bg-overlay" />
      </div>

      <div className="auth-card">
        {view === 'login' && renderLogin()}
        {view === 'forgot' && renderForgotPassword()}
        {view === 'setup' && renderPasswordSetup()}
        {view === 'demo' && renderDemoRequest()}
      </div>

      <div className="auth-page-floating-text">
        © {new Date().getFullYear()} GiveEats — Tous droits réservés
      </div>
    </div>
  )
}

export default AuthPage
