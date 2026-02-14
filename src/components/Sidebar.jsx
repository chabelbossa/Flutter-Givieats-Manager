import React, { useState } from 'react'
import {
  LayoutDashboard, Menu, X, ClipboardList, LayoutGrid, BarChart3,
  Store, UtensilsCrossed, Heart, Tag, PiggyBank, Info,
  Users, Database, HelpCircle, Globe, MapPin, LogOut, Check
} from 'lucide-react'
import './Sidebar.css'

const NAV_ITEMS = [
  { key: 'dashboard', label: 'Dashboard', icon: BarChart3 },
  { key: 'commandes', label: 'Commandes', icon: ClipboardList, hasBadge: true },
  { key: 'restaurant', label: 'Restaurant', icon: Store },
  { key: 'menus', label: 'Menus', icon: UtensilsCrossed },
  { key: 'plan', label: 'Plan de table', icon: LayoutGrid },
  { key: 'aide_alimentaire', label: 'Programme d\'aide alimentaire', icon: Heart },
  { key: 'offres', label: 'Offres promotionnelles', icon: Tag },
  { key: 'cagnotte', label: 'Cagnotte solidaire', icon: PiggyBank },
  { key: 'mission', label: 'La mission Giveats', icon: Info },
  { key: 'comptes', label: 'Comptes utilisateurs', icon: Users },
  { key: 'donnees', label: 'Données clients', icon: Database },
  { key: 'aide', label: 'Aide & support', icon: HelpCircle },
]

const LANGUAGES = [
  { code: 'fr', label: 'Français', flag: '🇫🇷' },
  { code: 'en', label: 'English', flag: '🇬🇧' },
  { code: 'es', label: 'Español', flag: '🇪🇸' },
  { code: 'zh', label: '中文', flag: '🇨🇳' },
  { code: 'ar', label: 'العربية', flag: '🇸🇦' },
  { code: 'pt', label: 'Português', flag: '🇧🇷' },
  { code: 'de', label: 'Deutsch', flag: '🇩🇪' },
  { code: 'it', label: 'Italiano', flag: '🇮🇹' },
]

function Sidebar({ totalOrders, pendingAcceptanceCount, collapsed, onToggle, activePage, onPageChange, onLogout, currentUser }) {
  const [showLogoutConfirm, setShowLogoutConfirm] = useState(false)
  const [showLangPicker, setShowLangPicker] = useState(false)
  const [selectedLang, setSelectedLang] = useState('fr')

  const handleNav = (key) => {
    onPageChange(key)
    if (window.innerWidth < 1200) onToggle()
  }

  const handleLogout = () => {
    setShowLogoutConfirm(false)
    if (onLogout) {
      onLogout()
    } else {
      window.location.reload()
    }
  }

  const currentLang = LANGUAGES.find(l => l.code === selectedLang)

  return (
    <>
      <button className={`sidebar-burger ${collapsed ? 'visible' : ''}`} onClick={onToggle}>
        <Menu size={22} />
      </button>

      <aside className={`sidebar ${collapsed ? 'collapsed' : ''}`}>
        <div className="sidebar-top-row">
          <button className="sidebar-close-btn" onClick={onToggle}>
            <X size={20} />
          </button>
        </div>

        <nav className="sidebar-nav">
          {NAV_ITEMS.map(item => {
            const Icon = item.icon
            return (
              <button
                key={item.key}
                className={`sidebar-nav-item ${activePage === item.key ? 'active' : ''}`}
                onClick={() => handleNav(item.key)}
              >
                <Icon size={18} />
                <span className="nav-item-label">
                  {item.label}
                  {item.hasBadge && pendingAcceptanceCount > 0 && (
                    <span className="sidebar-badge">{pendingAcceptanceCount}</span>
                  )}
                </span>
              </button>
            )
          })}
        </nav>

        <div className="sidebar-footer">
          {currentUser && (
            <div className="sidebar-user-info">
              <div className="sidebar-user-avatar">
                {currentUser.photo ? (
                  <img src={currentUser.photo} alt="" className="sidebar-user-photo" />
                ) : (
                  <span className="sidebar-user-initials">
                    {(currentUser.prenom || '')[0]}{(currentUser.nom || '')[0]}
                  </span>
                )}
                <span className="sidebar-user-status-dot" />
              </div>
              <div className="sidebar-user-details">
                <span className="sidebar-user-name">{currentUser.prenom} {currentUser.nom}</span>
                <span className="sidebar-user-role">{currentUser.role || 'Utilisateur'}</span>
                <span className="sidebar-user-online">En ligne</span>
              </div>
            </div>
          )}
          <div className="sidebar-footer-logo">
            <div className="sidebar-footer-logo-icon">
              <LayoutDashboard size={20} />
            </div>
            <div className="sidebar-footer-logo-text">
              <span className="sidebar-footer-logo-title">giveats</span>
              <span className="sidebar-footer-logo-sub">Gestion des commandes</span>
            </div>
          </div>
          <div className="sidebar-footer-links">
            <div className="sidebar-lang-wrapper">
              <button className="sidebar-footer-link" onClick={() => setShowLangPicker(!showLangPicker)}>
                <Globe size={14} />
                <span>{currentLang?.flag} {currentLang?.label}</span>
              </button>
              {showLangPicker && (
                <div className="sidebar-lang-popup">
                  <div className="sidebar-lang-popup-title">Choisir la langue</div>
                  {LANGUAGES.map(lang => (
                    <button
                      key={lang.code}
                      className={`sidebar-lang-option ${selectedLang === lang.code ? 'active' : ''}`}
                      onClick={() => { setSelectedLang(lang.code); setShowLangPicker(false) }}
                    >
                      <span className="sidebar-lang-flag">{lang.flag}</span>
                      <span className="sidebar-lang-label">{lang.label}</span>
                      {selectedLang === lang.code && <Check size={14} className="sidebar-lang-check" />}
                    </button>
                  ))}
                </div>
              )}
            </div>
            <span className="sidebar-footer-sep">›</span>
            <button className="sidebar-footer-link">
              <MapPin size={14} />
              <span>Localisation</span>
            </button>
          </div>
          <button className="sidebar-footer-link sidebar-logout" onClick={() => setShowLogoutConfirm(true)}>
            <LogOut size={14} />
            <span>Déconnexion</span>
          </button>
          <div className="sidebar-footer-version">Version 1.0.0 • Powered by Giveats</div>
        </div>
      </aside>

      {!collapsed && <div className="sidebar-overlay" onClick={onToggle} />}

      {showLogoutConfirm && (
        <div className="sidebar-logout-overlay" onClick={() => setShowLogoutConfirm(false)}>
          <div className="sidebar-logout-modal" onClick={e => e.stopPropagation()}>
            <div className="sidebar-logout-icon">
              <LogOut size={28} color="#700CBF" />
            </div>
            <h3 className="sidebar-logout-title">Confirmer la déconnexion</h3>
            <p className="sidebar-logout-desc">Êtes-vous sûr de vouloir vous déconnecter de votre compte ?</p>
            <div className="sidebar-logout-actions">
              <button className="sidebar-logout-cancel" onClick={() => setShowLogoutConfirm(false)}>Annuler</button>
              <button className="sidebar-logout-confirm" onClick={handleLogout}>Se déconnecter</button>
            </div>
          </div>
        </div>
      )}
    </>
  )
}

export default Sidebar
