import React, { useState, useEffect, useRef } from 'react'
import {
  Search, Plus, ChevronLeft, ChevronDown, ChevronRight,
  Edit2, Trash2, X, Check, Eye, EyeOff,
  Users, Shield, Settings, Mail, Phone, Clock, Lock, Camera
} from 'lucide-react'
import { fetchUsers, createUser, updateUser, deleteUser, uploadUserPhoto, mapApiUser } from '../services/userService'
import './UserAccountsPage.css'

const ROLES = [
  { key: 'directeur', label: 'Directeur', color: '#e53935', bg: '#fbe9e7' },
  { key: 'gerant', label: 'Gérant', color: '#FF9800', bg: '#fff3e0' },
  { key: 'serveur', label: 'Serveur', color: '#2196f3', bg: '#e3f2fd' },
  { key: 'cuisinier', label: 'Cuisinier', color: '#4caf50', bg: '#e8f5e9' },
  { key: 'manager', label: 'Manager', color: '#9c27b0', bg: '#f3e5f5' },
]

const SAMPLE_MEMBERS = [
  {
    id: 1, prenom: 'Nicolas', nom: 'Dupont', identifiant: 'Resto-A05D2',
    role: 'directeur', email: 'nicolas.dupont@resto.fr', telephone: '+33 6 12 34 56 78',
    online: true, lastActive: 'Actif maintenant', photo: null, password: 'Admin@2026',
  },
  {
    id: 2, prenom: 'Adeline', nom: 'Bernard', identifiant: 'Resto-B12F3',
    role: 'gerant', email: 'adeline.bernard@resto.fr', telephone: '+33 6 98 76 54 32',
    online: true, lastActive: 'Actif maintenant', photo: null, password: 'Gerant@2026',
  },
  {
    id: 3, prenom: 'Jean', nom: 'Armand', identifiant: 'Resto-C34G7',
    role: 'serveur', email: 'jean.armand@resto.fr', telephone: '+33 6 55 44 33 22',
    online: false, lastActive: 'Il y a 2 heures', photo: null, password: 'Serveur@2026',
  },
  {
    id: 4, prenom: 'Sophie', nom: 'Martin', identifiant: 'Resto-D56H9',
    role: 'cuisinier', email: 'sophie.martin@resto.fr', telephone: '+33 6 11 22 33 44',
    online: true, lastActive: 'Actif maintenant', photo: null, password: 'Cuisinier@2026',
  },
]

const ROLE_DEFINITIONS = [
  { key: 'directeur', label: 'Directeur', color: '#e53935', description: 'Accès complet à toutes les fonctionnalités et paramètres du restaurant.', members: 1 },
  { key: 'gerant', label: 'Gérant', color: '#FF9800', description: 'Gestion quotidienne du restaurant, commandes et équipe.', members: 1 },
  { key: 'serveur', label: 'Serveur', color: '#2196f3', description: 'Prise de commandes, gestion des tables et service client.', members: 1 },
  { key: 'cuisinier', label: 'Cuisinier', color: '#4caf50', description: 'Gestion de la cuisine, préparation des commandes.', members: 1 },
  { key: 'manager', label: 'Manager', color: '#9c27b0', description: 'Supervision des opérations et gestion du personnel.', members: 0 },
]

const PERMISSIONS_PAGES = [
  { key: 'home', label: 'Home dashboard', expandable: false },
  {
    key: 'commandes', label: 'Commandes', expandable: true,
    children: [
      { key: 'reservations', label: 'Réservations / commande à tables' },
      { key: 'click_collect', label: 'Click & collect à emporter' },
      { key: 'livraison', label: 'Livraison' },
    ]
  },
  { key: 'restaurant', label: 'Restaurant', expandable: false },
  { key: 'menus', label: 'Menus', expandable: false },
  { key: 'aide_alimentaire', label: "Programme d'aide alimentaire", expandable: false },
  { key: 'offres', label: 'Offres promotionnelles', expandable: false },
  { key: 'comptes', label: 'Comptes utilisateurs', expandable: false },
  { key: 'donnees_clients', label: 'Données clients', expandable: false },
  { key: 'aide_support', label: 'Aide et support', expandable: false },
]

const ACCESS_LEVELS = ['Accès complet', 'Lecture seule', 'Aucun accès']

function UserAccountsPage() {
  const [mainTab, setMainTab] = useState('comptes')
  const [subTab, setSubTab] = useState('equipe')
  const [members, setMembers] = useState(SAMPLE_MEMBERS)
  const [loadingUsers, setLoadingUsers] = useState(true)
  const [searchQuery, setSearchQuery] = useState('')
  const [roleFilter, setRoleFilter] = useState('')
  const [showRoleFilter, setShowRoleFilter] = useState(false)

  const [view, setView] = useState('list')
  const [editingMember, setEditingMember] = useState(null)

  const [permConfigRole, setPermConfigRole] = useState(null)
  const [permUserType, setPermUserType] = useState('admin')
  const [expandedRows, setExpandedRows] = useState({})
  const [permissions, setPermissions] = useState(() => {
    const p = {}
    PERMISSIONS_PAGES.forEach(page => {
      p[page.key] = 'Accès complet'
      if (page.children) {
        page.children.forEach(child => {
          p[child.key] = 'Accès complet'
        })
      }
    })
    return p
  })

  const [newUser, setNewUser] = useState({
    prenom: '', nom: '', email: '', telephone: '',
    password: '', passwordConfirm: '', role: '',
    visibleEquipe: true, photo: null,
  })
  const [showPassword, setShowPassword] = useState(false)
  const [showPasswordConfirm, setShowPasswordConfirm] = useState(false)

  const [showEditCurrentPassword, setShowEditCurrentPassword] = useState(false)
  const [editNewPassword, setEditNewPassword] = useState('')
  const [editNewPasswordConfirm, setEditNewPasswordConfirm] = useState('')
  const [showEditNewPassword, setShowEditNewPassword] = useState(false)
  const [showEditNewPasswordConfirm, setShowEditNewPasswordConfirm] = useState(false)
  const [passwordChangeSuccess, setPasswordChangeSuccess] = useState('')
  const [passwordChangeError, setPasswordChangeError] = useState('')

  const [deletePopup, setDeletePopup] = useState(null)
  const [deleteWarning, setDeleteWarning] = useState('')
  const photoInputRef = useRef(null)

  useEffect(() => {
    async function loadUsers() {
      try {
        const result = await fetchUsers()
        if (result.ok && result.data) {
          const items = result.data['hydra:member'] || result.data.member || (Array.isArray(result.data) ? result.data : [])
          if (items.length > 0) {
            setMembers(items.map(mapApiUser))
          }
        }
      } catch (e) {
        console.warn('[Users] Failed to load from API:', e)
      } finally {
        setLoadingUsers(false)
      }
    }
    loadUsers()
  }, [])

  const getRoleInfo = (roleKey) => ROLES.find(r => r.key === roleKey) || ROLES[0]

  const filteredMembers = members.filter(m => {
    const q = searchQuery.toLowerCase()
    const matchSearch = !q || `${m.prenom} ${m.nom}`.toLowerCase().includes(q) ||
      m.email.toLowerCase().includes(q) || m.identifiant.toLowerCase().includes(q)
    const matchRole = !roleFilter || m.role === roleFilter
    return matchSearch && matchRole
  })

  const activeCount = members.filter(m => m.online).length

  const generateId = () => {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
    let result = 'Resto-'
    for (let i = 0; i < 5; i++) result += chars.charAt(Math.floor(Math.random() * chars.length))
    return result
  }

  const handleCreateUser = async () => {
    if (!newUser.prenom || !newUser.nom || !newUser.email || !newUser.telephone || !newUser.password || !newUser.role) return
    const result = await createUser(newUser)
    if (result.ok && result.data) {
      const mapped = mapApiUser(result.data)
      setMembers(prev => [...prev, mapped])
    } else {
      const member = {
        id: Date.now(),
        prenom: newUser.prenom, nom: newUser.nom,
        identifiant: generateId(), role: newUser.role,
        email: newUser.email, telephone: newUser.telephone,
        online: false, lastActive: 'Jamais connecté', photo: newUser.photo,
      }
      setMembers(prev => [...prev, member])
    }
    setNewUser({ prenom: '', nom: '', email: '', telephone: '', password: '', passwordConfirm: '', role: '', visibleEquipe: true, photo: null })
    setView('list')
  }

  const handleDeleteMember = (id) => {
    setMembers(prev => prev.filter(m => m.id !== id))
  }

  const handleRequestDelete = (member) => {
    const directeurCount = members.filter(m => m.role === 'directeur').length
    if (member.role === 'directeur' && directeurCount <= 1) {
      setDeleteWarning('Impossible de supprimer le dernier directeur. Il doit y avoir au moins un directeur dans l\'équipe.')
      setTimeout(() => setDeleteWarning(''), 4000)
      return
    }
    setDeletePopup(member)
  }

  const handleConfirmDelete = async () => {
    if (deletePopup) {
      if (deletePopup._source === 'api' && deletePopup.id) {
        await deleteUser(deletePopup.id)
      }
      handleDeleteMember(deletePopup.id)
      if (editingMember && editingMember.id === deletePopup.id) {
        setEditingMember(null)
        setView('list')
      }
      setDeletePopup(null)
    }
  }

  const handlePhotoUpload = async (e) => {
    const file = e.target.files?.[0]
    if (!file) return
    const reader = new FileReader()
    reader.onload = (ev) => {
      const url = ev.target.result
      if (editingMember) {
        setEditingMember(prev => ({ ...prev, photo: url }))
        setMembers(prev => prev.map(m => m.id === editingMember.id ? { ...m, photo: url } : m))
      }
    }
    reader.readAsDataURL(file)
    if (editingMember?._source === 'api' && editingMember?.id) {
      await uploadUserPhoto(editingMember.id, file)
    }
  }

  const handlePasswordChange = () => {
    setPasswordChangeError('')
    setPasswordChangeSuccess('')
    if (!editNewPassword) {
      setPasswordChangeError('Veuillez saisir un nouveau mot de passe.')
      return
    }
    if (editNewPassword !== editNewPasswordConfirm) {
      setPasswordChangeError('Les mots de passe ne correspondent pas.')
      return
    }
    if (editNewPassword.length < 6) {
      setPasswordChangeError('Le mot de passe doit contenir au moins 6 caractères.')
      return
    }
    setMembers(prev => prev.map(m => m.id === editingMember.id ? { ...m, password: editNewPassword } : m))
    setEditingMember(prev => ({ ...prev, password: editNewPassword }))
    setEditNewPassword('')
    setEditNewPasswordConfirm('')
    setPasswordChangeSuccess('Mot de passe modifié avec succès !')
    setTimeout(() => setPasswordChangeSuccess(''), 3000)
  }

  const toggleExpand = (key) => {
    setExpandedRows(prev => ({ ...prev, [key]: !prev[key] }))
  }

  const renderTeamView = () => (
    <div className="ua-team-section">
      <div className="ua-section-header">
        <div>
          <h2 className="ua-section-title">Équipe</h2>
          <p className="ua-section-sub">{members.length} membre(s) • {activeCount} actif(s)</p>
        </div>
        <span className="ua-help-link">Guide</span>
      </div>

      <div className="ua-filters-row">
        <div className="ua-search-box">
          <Search size={16} className="ua-search-icon" />
          <input
            type="text"
            className="ua-search-input"
            placeholder="Rechercher un membre..."
            value={searchQuery}
            onChange={e => setSearchQuery(e.target.value)}
          />
        </div>
        <div className="ua-filter-dropdown-wrapper">
          <button className="ua-filter-btn" onClick={() => setShowRoleFilter(!showRoleFilter)}>
            {roleFilter ? getRoleInfo(roleFilter).label : 'Tous les rôles'}
            <ChevronDown size={14} />
          </button>
          {showRoleFilter && (
            <div className="ua-dropdown-menu">
              <div className="ua-dropdown-item" onClick={() => { setRoleFilter(''); setShowRoleFilter(false) }}>
                Tous les rôles
              </div>
              {ROLES.map(r => (
                <div key={r.key} className="ua-dropdown-item" onClick={() => { setRoleFilter(r.key); setShowRoleFilter(false) }}>
                  <span className="ua-role-dot" style={{ background: r.color }} />
                  {r.label}
                </div>
              ))}
            </div>
          )}
        </div>
      </div>

      <div className="ua-members-grid">
        {filteredMembers.map(member => {
          const role = getRoleInfo(member.role)
          return (
            <div key={member.id} className="ua-member-card">
              <div className="ua-member-status">
                <span className={`ua-status-dot ${member.online ? 'online' : 'offline'}`} />
              </div>
              <div className="ua-member-avatar">
                {member.photo ? (
                  <img src={member.photo} alt="" />
                ) : (
                  <span>{member.prenom[0]}{member.nom[0]}</span>
                )}
              </div>
              <h3 className="ua-member-name">{member.prenom} {member.nom}</h3>
              <p className="ua-member-id">{member.identifiant}</p>
              <span className="ua-role-badge" style={{ background: role.bg, color: role.color }}>
                {role.label}
              </span>
              <div className="ua-member-info">
                <div className="ua-member-info-row">
                  <Mail size={13} />
                  <span>{member.email}</span>
                </div>
                <div className="ua-member-info-row">
                  <Phone size={13} />
                  <span>{member.telephone}</span>
                </div>
                <div className="ua-member-info-row">
                  <Clock size={13} />
                  <span>{member.lastActive}</span>
                </div>
              </div>
              <div className="ua-member-actions">
                <button className="ua-btn ua-btn-outline-sm" onClick={() => { setEditingMember(member); setView('edit') }}>
                  <Edit2 size={13} /> Éditer
                </button>
                <button className="ua-btn ua-btn-outline-orange-sm">
                  <Mail size={13} /> Email
                </button>
                <button className="ua-btn ua-btn-outline-sm ua-btn-delete-icon" onClick={() => handleRequestDelete(member)}>
                  <Trash2 size={13} />
                </button>
              </div>
            </div>
          )
        })}
      </div>

      <div className="ua-cta-row">
        <button className="ua-btn ua-btn-cta-orange" onClick={() => setView('create')}>
          <Plus size={18} /> Ajouter un membre
        </button>
        <button className="ua-btn ua-btn-cta-orange" onClick={() => setSubTab('permissions')}>
          <Shield size={18} /> Gérer les rôles
        </button>
      </div>
    </div>
  )

  const renderRolesView = () => (
    <div className="ua-roles-section">
      <div className="ua-section-header">
        <div>
          <h2 className="ua-section-title">Rôles & Statuts</h2>
          <p className="ua-section-sub">Définissez les rôles de votre équipe et configurez les permissions d'accès pour chaque rôle.</p>
        </div>
      </div>

      <div className="ua-roles-grid">
        {ROLE_DEFINITIONS.map(role => (
          <div key={role.key} className="ua-role-card">
            <div className="ua-role-card-header">
              <span className="ua-role-dot-lg" style={{ background: role.color }} />
              <h3 className="ua-role-card-title">{role.label}</h3>
            </div>
            <p className="ua-role-card-desc">{role.description}</p>
            <span className="ua-role-member-count">
              <Users size={13} /> {role.members} membre(s)
            </span>
            <button
              className="ua-btn ua-btn-role-config"
              style={{ background: `linear-gradient(135deg, ${role.color}cc, ${role.color})` }}
              onClick={() => setPermConfigRole(role)}
            >
              <Settings size={14} /> Configurer les permissions
            </button>
          </div>
        ))}
        <div className="ua-role-card ua-role-card-add" onClick={() => {}}>
          <div className="ua-role-add-icon">
            <Plus size={28} />
          </div>
          <h3 className="ua-role-card-title">Nouveau rôle</h3>
          <p className="ua-role-card-desc">Créer un nouveau rôle personnalisé</p>
        </div>
      </div>
    </div>
  )

  const renderPermissionsConfig = () => (
    <div className="ua-perm-config">
      <button className="ua-back-btn" onClick={() => setPermConfigRole(null)}>
        <ChevronLeft size={18} /> Retour aux rôles
      </button>
      <div className="ua-section-header">
        <div>
          <h2 className="ua-section-title">Permissions — {permConfigRole.label}</h2>
          <p className="ua-section-sub">Configurez les droits d'accès pour le rôle {permConfigRole.label}.</p>
        </div>
      </div>

      <div className="ua-perm-toggle-row">
        <button
          className={`ua-perm-toggle-btn ${permUserType === 'admin' ? 'active' : ''}`}
          onClick={() => setPermUserType('admin')}
        >
          Administrateur principal
        </button>
        <button
          className={`ua-perm-toggle-btn ${permUserType === 'users' ? 'active' : ''}`}
          onClick={() => setPermUserType('users')}
        >
          Utilisateurs
        </button>
      </div>

      <div className="ua-perm-table">
        <div className="ua-perm-table-header">
          <span>Page du menu</span>
          <span>Niveau d'accès</span>
        </div>
        {PERMISSIONS_PAGES.map(page => (
          <React.Fragment key={page.key}>
            <div className="ua-perm-table-row">
              <div className="ua-perm-page-label">
                {page.expandable && (
                  <button className="ua-expand-btn" onClick={() => toggleExpand(page.key)}>
                    {expandedRows[page.key] ? <ChevronDown size={14} /> : <ChevronRight size={14} />}
                  </button>
                )}
                <span>{page.label}</span>
              </div>
              <div className="ua-perm-select-wrapper">
                <select
                  className="ua-perm-select"
                  value={permissions[page.key]}
                  onChange={e => setPermissions(prev => ({ ...prev, [page.key]: e.target.value }))}
                >
                  {ACCESS_LEVELS.map(level => (
                    <option key={level} value={level}>{level}</option>
                  ))}
                </select>
                <ChevronDown size={14} className="ua-perm-select-icon" />
              </div>
            </div>
            {page.expandable && expandedRows[page.key] && page.children.map(child => (
              <div key={child.key} className="ua-perm-table-row ua-perm-child-row">
                <div className="ua-perm-page-label ua-perm-child-label">
                  <span>{child.label}</span>
                </div>
                <div className="ua-perm-select-wrapper">
                  <select
                    className="ua-perm-select"
                    value={permissions[child.key]}
                    onChange={e => setPermissions(prev => ({ ...prev, [child.key]: e.target.value }))}
                  >
                    {ACCESS_LEVELS.map(level => (
                      <option key={level} value={level}>{level}</option>
                    ))}
                  </select>
                  <ChevronDown size={14} className="ua-perm-select-icon" />
                </div>
              </div>
            ))}
          </React.Fragment>
        ))}
      </div>

      <div className="ua-perm-impact">
        <h3 className="ua-perm-impact-title">Aperçu de l'impact</h3>
        <p className="ua-perm-impact-sub">Aperçu du menu pour le rôle <strong>{permConfigRole.label}</strong> :</p>
        <div className="ua-perm-impact-list">
          {PERMISSIONS_PAGES.filter(p => !p.children).map(page => {
            const level = permissions[page.key]
            const isNone = level === 'Aucun accès'
            const isReadOnly = level === 'Lecture seule'
            return (
              <div key={page.key} className={`ua-perm-impact-item ${isNone ? 'ua-perm-impact-none' : ''} ${isReadOnly ? 'ua-perm-impact-readonly' : ''}`}>
                <span className="ua-perm-impact-icon">
                  {isNone ? <X size={14} /> : isReadOnly ? <Lock size={14} /> : <Check size={14} />}
                </span>
                <span className="ua-perm-impact-label">{page.label}</span>
                <span className={`ua-perm-impact-badge ${isNone ? 'ua-badge-none' : isReadOnly ? 'ua-badge-readonly' : 'ua-badge-full'}`}>
                  {level}
                </span>
              </div>
            )
          })}
          {PERMISSIONS_PAGES.filter(p => p.children).map(page => {
            const level = permissions[page.key]
            const isNone = level === 'Aucun accès'
            const isReadOnly = level === 'Lecture seule'
            return (
              <div key={page.key} className={`ua-perm-impact-item ${isNone ? 'ua-perm-impact-none' : ''} ${isReadOnly ? 'ua-perm-impact-readonly' : ''}`}>
                <span className="ua-perm-impact-icon">
                  {isNone ? <X size={14} /> : isReadOnly ? <Lock size={14} /> : <Check size={14} />}
                </span>
                <span className="ua-perm-impact-label">{page.label}</span>
                <span className={`ua-perm-impact-badge ${isNone ? 'ua-badge-none' : isReadOnly ? 'ua-badge-readonly' : 'ua-badge-full'}`}>
                  {level}
                </span>
              </div>
            )
          })}
        </div>
      </div>

      <div className="ua-perm-actions">
        <button className="ua-btn ua-btn-cta-purple" onClick={() => setPermConfigRole(null)}>
          <Check size={16} /> Enregistrer les permissions
        </button>
        <button className="ua-btn ua-btn-outline" onClick={() => setPermConfigRole(null)}>
          Annuler
        </button>
      </div>
    </div>
  )

  const renderCreateUser = () => {
    const autoId = generateId()
    return (
      <div className="ua-create-form">
        <button className="ua-back-btn" onClick={() => setView('list')}>
          <ChevronLeft size={18} /> Retour
        </button>
        <div className="ua-form-header">
          <h2 className="ua-section-title">Nouvel utilisateur</h2>
          <p className="ua-section-sub">Création d'un nouvel utilisateur — Ajoutez un membre à votre équipe</p>
        </div>

        <div className="ua-form-avatar-upload">
          <div className="ua-form-avatar-circle">
            {newUser.photo ? (
              <img src={newUser.photo} alt="" />
            ) : (
              <Users size={28} />
            )}
          </div>
          <label className="ua-form-avatar-label">
            Photo de profil
            <input type="file" accept="image/*" style={{ display: 'none' }} onChange={e => {
              const file = e.target.files?.[0]
              if (file) {
                const reader = new FileReader()
                reader.onload = ev => setNewUser(prev => ({ ...prev, photo: ev.target.result }))
                reader.readAsDataURL(file)
              }
            }} />
          </label>
        </div>

        <div className="ua-form-grid">
          <div className="ua-form-row-2">
            <div className="ua-field">
              <label>Prénom <span className="ua-required">*</span></label>
              <input
                className="ua-input"
                placeholder="Prénom"
                value={newUser.prenom}
                onChange={e => setNewUser(prev => ({ ...prev, prenom: e.target.value }))}
              />
            </div>
            <div className="ua-field">
              <label>Nom <span className="ua-required">*</span></label>
              <input
                className="ua-input"
                placeholder="Nom"
                value={newUser.nom}
                onChange={e => setNewUser(prev => ({ ...prev, nom: e.target.value }))}
              />
            </div>
          </div>

          <div className="ua-field">
            <label>Adresse email <span className="ua-required">*</span></label>
            <input
              className="ua-input"
              type="email"
              placeholder="email@exemple.com"
              value={newUser.email}
              onChange={e => setNewUser(prev => ({ ...prev, email: e.target.value }))}
            />
          </div>

          <div className="ua-field">
            <label>Téléphone mobile <span className="ua-required">*</span></label>
            <input
              className="ua-input"
              type="tel"
              placeholder="+33 6 00 00 00 00"
              value={newUser.telephone}
              onChange={e => setNewUser(prev => ({ ...prev, telephone: e.target.value }))}
            />
          </div>

          <div className="ua-form-row-2">
            <div className="ua-field">
              <label>Mot de passe <span className="ua-required">*</span></label>
              <div className="ua-password-wrapper">
                <input
                  className="ua-input ua-input-password"
                  type={showPassword ? 'text' : 'password'}
                  placeholder="Mot de passe"
                  value={newUser.password}
                  onChange={e => setNewUser(prev => ({ ...prev, password: e.target.value }))}
                />
                <button className="ua-eye-btn" onClick={() => setShowPassword(!showPassword)}>
                  {showPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
            </div>
            <div className="ua-field">
              <label>Confirmation <span className="ua-required">*</span></label>
              <div className="ua-password-wrapper">
                <input
                  className="ua-input ua-input-password"
                  type={showPasswordConfirm ? 'text' : 'password'}
                  placeholder="Confirmer le mot de passe"
                  value={newUser.passwordConfirm}
                  onChange={e => setNewUser(prev => ({ ...prev, passwordConfirm: e.target.value }))}
                />
                <button className="ua-eye-btn" onClick={() => setShowPasswordConfirm(!showPasswordConfirm)}>
                  {showPasswordConfirm ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
            </div>
          </div>

          <div className="ua-field">
            <label>Identifiant</label>
            <input className="ua-input ua-input-disabled" value={autoId} readOnly />
          </div>

          <div className="ua-field">
            <label>Rôle <span className="ua-required">*</span></label>
            <div className="ua-select-wrapper">
              <select
                className="ua-input ua-select"
                value={newUser.role}
                onChange={e => setNewUser(prev => ({ ...prev, role: e.target.value }))}
              >
                <option value="">Sélectionner un rôle</option>
                {ROLES.map(r => (
                  <option key={r.key} value={r.key}>{r.label}</option>
                ))}
              </select>
              <ChevronDown size={14} className="ua-select-icon" />
            </div>
          </div>

          <div className="ua-field ua-toggle-field">
            <div className="ua-toggle-row">
              <div
                className={`ua-toggle ${newUser.visibleEquipe ? 'active' : ''}`}
                onClick={() => setNewUser(prev => ({ ...prev, visibleEquipe: !prev.visibleEquipe }))}
              >
                <div className="ua-toggle-thumb" />
              </div>
              <div>
                <span className="ua-toggle-label">Visible dans la page équipe</span>
                <p className="ua-toggle-desc">Ce membre sera visible dans la liste de l'équipe pour tous les utilisateurs.</p>
              </div>
            </div>
          </div>
        </div>

        <div className="ua-form-actions">
          <button className="ua-btn ua-btn-cta-purple" onClick={handleCreateUser}>
            <Check size={16} /> Créer l'utilisateur
          </button>
          <button className="ua-btn ua-btn-outline" onClick={() => setView('list')}>
            Annuler
          </button>
        </div>
      </div>
    )
  }

  const renderEditUser = () => {
    if (!editingMember) return null
    return (
      <div className="ua-create-form">
        <button className="ua-back-btn" onClick={() => { setView('list'); setEditingMember(null) }}>
          <ChevronLeft size={18} /> Retour
        </button>
        <div className="ua-form-header">
          <h2 className="ua-section-title">Modifier l'utilisateur</h2>
          <p className="ua-section-sub">{editingMember.prenom} {editingMember.nom} — {editingMember.identifiant}</p>
        </div>

        <div className="ua-form-avatar-upload">
          <div className="ua-edit-avatar-wrapper" onClick={() => photoInputRef.current?.click()} style={{ cursor: 'pointer', position: 'relative' }}>
            <div className="ua-form-avatar-circle">
              {editingMember.photo ? (
                <img src={editingMember.photo} alt="" />
              ) : (
                <span>{editingMember.prenom[0]}{editingMember.nom[0]}</span>
              )}
            </div>
            <div className="ua-edit-avatar-overlay">
              <Camera size={20} />
            </div>
            <input ref={photoInputRef} type="file" accept="image/*" style={{ display: 'none' }} onChange={handlePhotoUpload} />
          </div>
        </div>

        <div className="ua-form-grid">
          <div className="ua-form-row-2">
            <div className="ua-field">
              <label>Prénom <span className="ua-required">*</span></label>
              <input
                className="ua-input"
                value={editingMember.prenom}
                onChange={e => setEditingMember(prev => ({ ...prev, prenom: e.target.value }))}
              />
            </div>
            <div className="ua-field">
              <label>Nom <span className="ua-required">*</span></label>
              <input
                className="ua-input"
                value={editingMember.nom}
                onChange={e => setEditingMember(prev => ({ ...prev, nom: e.target.value }))}
              />
            </div>
          </div>
          <div className="ua-field">
            <label>Adresse email <span className="ua-required">*</span></label>
            <input
              className="ua-input"
              type="email"
              value={editingMember.email}
              onChange={e => setEditingMember(prev => ({ ...prev, email: e.target.value }))}
            />
          </div>
          <div className="ua-field">
            <label>Téléphone mobile <span className="ua-required">*</span></label>
            <input
              className="ua-input"
              type="tel"
              value={editingMember.telephone}
              onChange={e => setEditingMember(prev => ({ ...prev, telephone: e.target.value }))}
            />
          </div>
          <div className="ua-field">
            <label>Identifiant</label>
            <input className="ua-input ua-input-disabled" value={editingMember.identifiant} readOnly />
          </div>
          <div className="ua-field">
            <label>Rôle <span className="ua-required">*</span></label>
            <div className="ua-select-wrapper">
              <select
                className="ua-input ua-select"
                value={editingMember.role}
                onChange={e => setEditingMember(prev => ({ ...prev, role: e.target.value }))}
              >
                {ROLES.map(r => (
                  <option key={r.key} value={r.key}>{r.label}</option>
                ))}
              </select>
              <ChevronDown size={14} className="ua-select-icon" />
            </div>
          </div>

          <div className="ua-password-section">
            <h3 className="ua-password-section-title">Mot de passe</h3>
            <div className="ua-field">
              <label>Mot de passe actuel</label>
              <div className="ua-password-wrapper">
                <input
                  className="ua-input ua-input-password"
                  type={showEditCurrentPassword ? 'text' : 'password'}
                  value={editingMember.password || ''}
                  readOnly
                />
                <button className="ua-eye-btn" onClick={() => setShowEditCurrentPassword(!showEditCurrentPassword)}>
                  {showEditCurrentPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
            </div>
            <div className="ua-form-row-2">
              <div className="ua-field">
                <label>Nouveau mot de passe</label>
                <div className="ua-password-wrapper">
                  <input
                    className="ua-input ua-input-password"
                    type={showEditNewPassword ? 'text' : 'password'}
                    placeholder="Nouveau mot de passe"
                    value={editNewPassword}
                    onChange={e => setEditNewPassword(e.target.value)}
                  />
                  <button className="ua-eye-btn" onClick={() => setShowEditNewPassword(!showEditNewPassword)}>
                    {showEditNewPassword ? <EyeOff size={16} /> : <Eye size={16} />}
                  </button>
                </div>
              </div>
              <div className="ua-field">
                <label>Confirmation</label>
                <div className="ua-password-wrapper">
                  <input
                    className="ua-input ua-input-password"
                    type={showEditNewPasswordConfirm ? 'text' : 'password'}
                    placeholder="Confirmer le mot de passe"
                    value={editNewPasswordConfirm}
                    onChange={e => setEditNewPasswordConfirm(e.target.value)}
                  />
                  <button className="ua-eye-btn" onClick={() => setShowEditNewPasswordConfirm(!showEditNewPasswordConfirm)}>
                    {showEditNewPasswordConfirm ? <EyeOff size={16} /> : <Eye size={16} />}
                  </button>
                </div>
              </div>
            </div>
            {passwordChangeError && <p className="ua-password-error">{passwordChangeError}</p>}
            {passwordChangeSuccess && <p className="ua-password-success">{passwordChangeSuccess}</p>}
            <button className="ua-btn ua-btn-cta-purple ua-btn-change-password" onClick={handlePasswordChange}>
              <Lock size={16} /> Modifier le mot de passe
            </button>
          </div>
        </div>

        <div className="ua-form-actions">
          <button className="ua-btn ua-btn-cta-purple" onClick={async () => {
            if (editingMember._source === 'api' && editingMember.id) {
              await updateUser(editingMember.id, {
                prenom: editingMember.prenom,
                nom: editingMember.nom,
                email: editingMember.email,
                telephone: editingMember.telephone,
                role: editingMember.role,
              })
            }
            setMembers(prev => prev.map(m => m.id === editingMember.id ? editingMember : m))
            setEditingMember(null)
            setView('list')
          }}>
            <Check size={16} /> Enregistrer
          </button>
          <button className="ua-btn ua-btn-danger-outline" onClick={() => handleRequestDelete(editingMember)}>
            <Trash2 size={14} /> Supprimer
          </button>
          <button className="ua-btn ua-btn-outline" onClick={() => { setView('list'); setEditingMember(null) }}>
            Annuler
          </button>
        </div>
        {deleteWarning && <p className="ua-delete-warning">{deleteWarning}</p>}
      </div>
    )
  }

  const renderContent = () => {
    if (view === 'create') return renderCreateUser()
    if (view === 'edit') return renderEditUser()

    if (subTab === 'equipe') return renderTeamView()
    if (subTab === 'permissions') {
      if (permConfigRole) return renderPermissionsConfig()
      return renderRolesView()
    }
    return null
  }

  return (
    <div className="ua-page">
      <div className="ua-tabs-bar">
        <div className="ua-tabs-scroll">
          <button
            className={`ua-tab ${mainTab === 'comptes' ? 'active' : ''}`}
            onClick={() => setMainTab('comptes')}
          >
            Gestion des comptes utilisateurs
          </button>
          <button
            className={`ua-tab ${mainTab === 'parametres' ? 'active' : ''}`}
            onClick={() => setMainTab('parametres')}
          >
            Paramètres
          </button>
        </div>
      </div>

      {mainTab === 'comptes' && view === 'list' && (
        <div className="ua-sub-nav">
          <button
            className={`ua-sub-nav-btn ${subTab === 'equipe' ? 'active' : ''}`}
            onClick={() => { setSubTab('equipe'); setPermConfigRole(null) }}
          >
            <Users size={15} /> Équipe
          </button>
          <button
            className={`ua-sub-nav-btn ${subTab === 'permissions' ? 'active' : ''}`}
            onClick={() => { setSubTab('permissions'); setPermConfigRole(null) }}
          >
            <Shield size={15} /> Permissions
          </button>
        </div>
      )}

      <div className="ua-content">
        {mainTab === 'comptes' ? renderContent() : (
          <div className="ua-empty">
            <div className="ua-empty-icon"><Settings size={28} color="#700CBF" /></div>
            <h3>Paramètres</h3>
            <p>Les paramètres généraux seront disponibles prochainement.</p>
          </div>
        )}
      </div>

      {deletePopup && (
        <div className="ua-delete-popup-overlay" onClick={() => setDeletePopup(null)}>
          <div className="ua-delete-popup" onClick={e => e.stopPropagation()}>
            <div className="ua-delete-popup-icon">
              <Trash2 size={28} color="#e53935" />
            </div>
            <h3 className="ua-delete-popup-title">Êtes-vous sûr de vouloir supprimer ce compte ?</h3>
            <p className="ua-delete-popup-name">{deletePopup.prenom} {deletePopup.nom} — {deletePopup.identifiant}</p>
            <p className="ua-delete-popup-desc">Cette action est irréversible. Toutes les données associées à ce compte seront définitivement supprimées.</p>
            <div className="ua-delete-popup-actions">
              <button className="ua-btn ua-btn-danger-solid" onClick={handleConfirmDelete}>
                <Trash2 size={14} /> Supprimer définitivement
              </button>
              <button className="ua-btn ua-btn-outline" onClick={() => setDeletePopup(null)}>
                Annuler
              </button>
            </div>
          </div>
        </div>
      )}

      {deleteWarning && view === 'list' && (
        <div className="ua-delete-warning-toast">{deleteWarning}</div>
      )}
    </div>
  )
}

export default UserAccountsPage
