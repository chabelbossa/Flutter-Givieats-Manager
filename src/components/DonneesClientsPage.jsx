import React, { useState } from 'react'
import {
  Search, Plus, ChevronLeft, ChevronDown, Eye,
  X, Phone, Mail, ArrowLeft, Edit2, Download,
  MessageSquare, CalendarPlus
} from 'lucide-react'
import './DonneesClientsPage.css'

const TAG_STYLES = {
  'VIP 1': { color: '#e65100', bg: '#fff3e0' },
  'VIP 2': { color: '#e65100', bg: '#fff3e0' },
  'Habitué': { color: '#616161', bg: '#f5f5f5' },
  'Nouveau': { color: '#2e7d32', bg: '#e8f5e9' },
  'Occasionnel': { color: '#f9a825', bg: '#fffde7' },
  'Sans Gluten': { color: '#c62828', bg: '#ffebee' },
  'Végétarien': { color: '#2e7d32', bg: '#e8f5e9' },
}

const AVATAR_COLORS = [
  '#700CBF', '#FF9239', '#2196f3', '#4caf50', '#e53935', '#00bcd4', '#9c27b0',
]

const SAMPLE_CLIENTS = [
  {
    id: 'RA2B9', prenom: 'Simon', nom: 'De la Grèverie',
    email: 'simon.grevers@email.com', telephone: '+33 6 12 34 56 78',
    tags: ['VIP 1', 'Habitué'], depense: 244.20, visites: 8,
    clientDepuis: 'Mars 2024', dietTags: ['Sans Gluten', 'Végétarien'],
    lastOnline: 'En ligne il y a 2 heures',
    notes: 'Client fidèle, préfère la table près de la fenêtre. Allergique aux noix.',
    favoris: [
      { nom: 'Salade César', commandes: 12, image: null },
      { nom: 'Risotto Truffe', commandes: 8, image: null },
      { nom: 'Tiramisu', commandes: 6, image: null },
    ],
    historique: [
      { id: 'CMD-2401', type: 'Réservation', date: '15 Jan 2025', statut: 'En cours de préparation', montant: '45,90€' },
      { id: 'CMD-2398', type: 'Click & Collect', date: '12 Jan 2025', statut: 'À venir', montant: '32,50€' },
      { id: 'CMD-2385', type: 'Livraison', date: '08 Jan 2025', statut: 'Passée', montant: '28,00€' },
      { id: 'CMD-2370', type: 'Réservation', date: '02 Jan 2025', statut: 'Passée', montant: '67,20€' },
      { id: 'CMD-2355', type: 'Click & Collect', date: '28 Dec 2024', statut: 'Passée', montant: '22,40€' },
    ],
    panierMoyen: 43.60, noShow: 0,
  },
  {
    id: 'DV2N6', prenom: 'Camille', nom: 'Verdun',
    email: 'camille.verdun@email.com', telephone: '+33 6 22 33 44 55',
    tags: ['Nouveau'], depense: 80.50, visites: 7,
    clientDepuis: 'Décembre 2024', dietTags: [],
    lastOnline: 'En ligne il y a 1 jour',
    notes: '',
    favoris: [
      { nom: 'Pizza Margherita', commandes: 4, image: null },
      { nom: 'Pâtes Carbonara', commandes: 3, image: null },
    ],
    historique: [
      { id: 'CMD-2399', type: 'Livraison', date: '14 Jan 2025', statut: 'Passée', montant: '18,50€' },
      { id: 'CMD-2380', type: 'Réservation', date: '06 Jan 2025', statut: 'Passée', montant: '42,00€' },
    ],
    panierMoyen: 11.50, noShow: 0,
  },
  {
    id: 'AU7Y7', prenom: 'Mehdi', nom: 'Mahfoudi',
    email: 'mehdi.mahfoudi@email.com', telephone: '+33 6 33 44 55 66',
    tags: ['Occasionnel'], depense: 34.00, visites: 12,
    clientDepuis: 'Juin 2024', dietTags: [],
    lastOnline: 'En ligne il y a 5 jours',
    notes: 'Préfère les plats épicés.',
    favoris: [
      { nom: 'Burger Classic', commandes: 5, image: null },
      { nom: 'Frites Maison', commandes: 8, image: null },
      { nom: 'Brownie', commandes: 3, image: null },
    ],
    historique: [
      { id: 'CMD-2402', type: 'Click & Collect', date: '16 Jan 2025', statut: 'À venir', montant: '15,00€' },
      { id: 'CMD-2350', type: 'Livraison', date: '20 Dec 2024', statut: 'Passée', montant: '19,00€' },
    ],
    panierMoyen: 2.83, noShow: 0,
  },
  {
    id: 'ST9A8', prenom: 'Fred', nom: 'Vargas',
    email: 'fred.vargas@email.com', telephone: '+33 6 44 55 66 77',
    tags: ['VIP 2'], depense: 188.30, visites: 5,
    clientDepuis: 'Septembre 2024', dietTags: [],
    lastOnline: 'En ligne il y a 3 heures',
    notes: '',
    favoris: [
      { nom: 'Entrecôte', commandes: 3, image: null },
      { nom: 'Vin Rouge Maison', commandes: 4, image: null },
    ],
    historique: [
      { id: 'CMD-2395', type: 'Réservation', date: '11 Jan 2025', statut: 'Passée', montant: '78,30€' },
      { id: 'CMD-2360', type: 'Réservation', date: '25 Dec 2024', statut: 'Passée', montant: '110,00€' },
    ],
    panierMoyen: 37.66, noShow: 0,
  },
  {
    id: 'ZY5Q2', prenom: 'Mathilde', nom: 'Armand',
    email: 'mathilde.armand@email.com', telephone: '+33 6 55 66 77 88',
    tags: ['Habitué', 'Sans Gluten'], depense: 244.20, visites: 8,
    clientDepuis: 'Avril 2024', dietTags: ['Sans Gluten'],
    lastOnline: 'En ligne il y a 6 heures',
    notes: 'Intolérante au gluten. Toujours vérifier les plats.',
    favoris: [
      { nom: 'Salade Niçoise', commandes: 6, image: null },
      { nom: 'Poulet Grillé', commandes: 5, image: null },
      { nom: 'Sorbet Citron', commandes: 4, image: null },
    ],
    historique: [
      { id: 'CMD-2400', type: 'Réservation', date: '15 Jan 2025', statut: 'En cours de préparation', montant: '38,20€' },
      { id: 'CMD-2375', type: 'Click & Collect', date: '03 Jan 2025', statut: 'Passée', montant: '26,00€' },
      { id: 'CMD-2340', type: 'Livraison', date: '18 Dec 2024', statut: 'Passée', montant: '30,00€' },
    ],
    panierMoyen: 30.53, noShow: 0,
  },
  {
    id: 'ET61X', prenom: 'Jean', nom: 'Dupont',
    email: 'jean.dupont@email.com', telephone: '+33 6 66 77 88 99',
    tags: ['Nouveau'], depense: 24.20, visites: 1,
    clientDepuis: 'Janvier 2025', dietTags: [],
    lastOnline: 'En ligne il y a 1 semaine',
    notes: '',
    favoris: [],
    historique: [
      { id: 'CMD-2403', type: 'Livraison', date: '16 Jan 2025', statut: 'À venir', montant: '24,20€' },
    ],
    panierMoyen: 24.20, noShow: 0,
  },
  {
    id: 'ET62X', prenom: 'Alice', nom: 'Martin',
    email: 'alice.martin@email.com', telephone: '+33 6 77 88 99 00',
    tags: ['VIP 1'], depense: 450.00, visites: 15,
    clientDepuis: 'Février 2024', dietTags: ['Végétarien'],
    lastOnline: 'En ligne il y a 30 minutes',
    notes: 'Cliente VIP, toujours lui proposer les nouveautés végétariennes.',
    favoris: [
      { nom: 'Buddha Bowl', commandes: 10, image: null },
      { nom: 'Smoothie Vert', commandes: 8, image: null },
      { nom: 'Cheesecake Vegan', commandes: 6, image: null },
    ],
    historique: [
      { id: 'CMD-2404', type: 'Réservation', date: '17 Jan 2025', statut: 'À venir', montant: '55,00€' },
      { id: 'CMD-2390', type: 'Click & Collect', date: '10 Jan 2025', statut: 'Passée', montant: '32,00€' },
      { id: 'CMD-2365', type: 'Réservation', date: '28 Dec 2024', statut: 'Passée', montant: '88,00€' },
      { id: 'CMD-2345', type: 'Livraison', date: '20 Dec 2024', statut: 'Passée', montant: '27,00€' },
    ],
    panierMoyen: 30.00, noShow: 0,
  },
]

const STATUT_STYLES = {
  'En cours de préparation': { color: '#e65100', bg: '#fff3e0' },
  'À venir': { color: '#700CBF', bg: '#f3e5f5' },
  'Passée': { color: '#2e7d32', bg: '#e8f5e9' },
}

const EXPORT_PERIODS = [
  'Ce mois-ci',
  "Aujourd'hui",
  'Cette semaine',
  'Cette année',
  'Tranche de date personnalisée',
]

function DonneesClientsPage() {
  const [view, setView] = useState('list')
  const [selectedClient, setSelectedClient] = useState(null)
  const [searchQuery, setSearchQuery] = useState('')
  const [showExport, setShowExport] = useState(false)
  const [exportFilters, setExportFilters] = useState({ abonnes: false, vip: false, tous: true })
  const [exportPeriod, setExportPeriod] = useState('Ce mois-ci')
  const [showPeriodDropdown, setShowPeriodDropdown] = useState(false)
  const [editingNotes, setEditingNotes] = useState(false)
  const [notesValue, setNotesValue] = useState('')

  const filteredClients = SAMPLE_CLIENTS.filter(c => {
    if (!searchQuery.trim()) return true
    const q = searchQuery.toLowerCase()
    const fullName = `${c.prenom} ${c.nom}`.toLowerCase()
    return fullName.includes(q) || c.email.toLowerCase().includes(q) || c.telephone.includes(q) || c.id.toLowerCase().includes(q)
  })

  const getAvatarColor = (index) => AVATAR_COLORS[index % AVATAR_COLORS.length]

  const getInitials = (prenom, nom) => `${prenom[0]}${nom[0]}`

  const handleViewClient = (client) => {
    setSelectedClient(client)
    setNotesValue(client.notes || '')
    setEditingNotes(false)
    setView('profile')
  }

  const handleBackToList = () => {
    setView('list')
    setSelectedClient(null)
  }

  const handleResetFilters = () => {
    setSearchQuery('')
  }

  const renderExportModal = () => (
    <div className="dc-modal-overlay" onClick={() => setShowExport(false)}>
      <div className="dc-modal" onClick={e => e.stopPropagation()}>
        <div className="dc-modal-header">
          <h2 className="dc-modal-title">Exporter les données clients</h2>
          <button className="dc-modal-close" onClick={() => setShowExport(false)}>
            <X size={20} />
          </button>
        </div>
        <div className="dc-modal-body">
          <div className="dc-export-filters">
            <label className="dc-checkbox-label">
              <input
                type="checkbox"
                checked={exportFilters.abonnes}
                onChange={() => setExportFilters(p => ({ ...p, abonnes: !p.abonnes }))}
              />
              <span className="dc-checkbox-custom" />
              Abonnés
            </label>
            <label className="dc-checkbox-label">
              <input
                type="checkbox"
                checked={exportFilters.vip}
                onChange={() => setExportFilters(p => ({ ...p, vip: !p.vip }))}
              />
              <span className="dc-checkbox-custom" />
              VIP
            </label>
            <label className="dc-checkbox-label">
              <input
                type="checkbox"
                checked={exportFilters.tous}
                onChange={() => setExportFilters(p => ({ ...p, tous: !p.tous }))}
              />
              <span className="dc-checkbox-custom" />
              Tous les clients
            </label>
          </div>
          <div className="dc-export-period">
            <div className="dc-period-dropdown-wrapper">
              <button
                className="dc-period-btn"
                onClick={() => setShowPeriodDropdown(!showPeriodDropdown)}
              >
                {exportPeriod}
                <ChevronDown size={16} />
              </button>
              {showPeriodDropdown && (
                <div className="dc-period-dropdown">
                  {EXPORT_PERIODS.map(p => (
                    <div
                      key={p}
                      className={`dc-period-option ${exportPeriod === p ? 'active' : ''}`}
                      onClick={() => { setExportPeriod(p); setShowPeriodDropdown(false) }}
                    >
                      {p}
                    </div>
                  ))}
                </div>
              )}
            </div>
          </div>
        </div>
        <div className="dc-modal-footer">
          <button className="dc-btn dc-btn-export" onClick={() => setShowExport(false)}>
            <Download size={16} />
            Exporter au format CSV
          </button>
        </div>
      </div>
    </div>
  )

  const renderClientList = () => (
    <div className="dc-list-view">
      <div className="dc-header">
        <div className="dc-header-left">
          <h1 className="dc-title">Fichier Clients</h1>
          <p className="dc-subtitle">Gérez votre base de données de clients et fidélisez vos clients</p>
        </div>
        <div className="dc-header-actions">
          <button className="dc-btn dc-btn-outline" onClick={() => setShowExport(true)}>
            <Download size={16} />
            Exporter
          </button>
          <button className="dc-btn dc-btn-primary">
            <Plus size={16} />
            Nouveau client
          </button>
        </div>
      </div>

      <div className="dc-filters-row">
        <div className="dc-search-box">
          <Search size={16} className="dc-search-icon" />
          <input
            type="text"
            className="dc-search-input"
            placeholder="Rechercher (nom, email, téléphone)..."
            value={searchQuery}
            onChange={e => setSearchQuery(e.target.value)}
          />
        </div>
        <div className="dc-filter-actions">
          <button className="dc-btn dc-btn-filter">
            <ChevronDown size={14} />
            Filtres avancés
          </button>
          <button className="dc-btn dc-btn-reset" onClick={handleResetFilters}>
            Réinitialiser
          </button>
        </div>
      </div>

      <div className="dc-table-container">
        <table className="dc-table">
          <thead>
            <tr>
              <th className="dc-th-num">#</th>
              <th>CLIENT</th>
              <th>CONTACT</th>
              <th>TAGS</th>
              <th>STATS</th>
              <th>ACTION</th>
            </tr>
          </thead>
          <tbody>
            {filteredClients.map((client, index) => (
              <tr key={client.id + index} className="dc-table-row">
                <td className="dc-td-num">{String(index + 1).padStart(2, '0')}</td>
                <td>
                  <div className="dc-client-cell">
                    <div className="dc-avatar" style={{ background: getAvatarColor(index) }}>
                      {getInitials(client.prenom, client.nom)}
                    </div>
                    <div className="dc-client-info">
                      <span className="dc-client-name">{client.prenom} {client.nom}</span>
                      <span className="dc-client-id">ID: {client.id}</span>
                    </div>
                  </div>
                </td>
                <td>
                  <div className="dc-contact-cell">
                    <span className="dc-contact-email">{client.email}</span>
                    <span className="dc-contact-phone">{client.telephone}</span>
                  </div>
                </td>
                <td>
                  <div className="dc-tags-cell">
                    {client.tags.map(tag => (
                      <span
                        key={tag}
                        className="dc-tag"
                        style={{
                          color: TAG_STYLES[tag]?.color || '#666',
                          background: TAG_STYLES[tag]?.bg || '#f0f0f0',
                        }}
                      >
                        {tag}
                      </span>
                    ))}
                  </div>
                </td>
                <td>
                  <div className="dc-stats-cell">
                    <div className="dc-stat-item">
                      <span className="dc-stat-label">DÉPENSÉ</span>
                      <span className="dc-stat-value">{client.depense.toFixed(2).replace('.', ',')}€</span>
                    </div>
                    <div className="dc-stat-item">
                      <span className="dc-stat-label">VISITES</span>
                      <span className="dc-stat-value">{client.visites}</span>
                    </div>
                  </div>
                </td>
                <td>
                  <button className="dc-btn dc-btn-view" onClick={() => handleViewClient(client)}>
                    <Eye size={16} />
                    Voir
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {filteredClients.length === 0 && (
          <div className="dc-empty">Aucun client trouvé</div>
        )}
      </div>
    </div>
  )

  const renderClientProfile = () => {
    if (!selectedClient) return null
    const client = selectedClient
    const clientIndex = SAMPLE_CLIENTS.findIndex(c => c.id === client.id)

    return (
      <div className="dc-profile-view">
        <div className="dc-profile-top">
          <div className="dc-profile-top-left">
            <button className="dc-back-btn" onClick={handleBackToList}>
              <ArrowLeft size={18} />
            </button>
            <div>
              <h2 className="dc-profile-title">Fiche Client</h2>
              <span className="dc-profile-status">{client.lastOnline}</span>
            </div>
          </div>
          <div className="dc-profile-top-actions">
            <button className="dc-btn dc-btn-outline">
              <MessageSquare size={16} />
              Message
            </button>
            <button className="dc-btn dc-btn-primary">
              <CalendarPlus size={16} />
              Réserver une table
            </button>
          </div>
        </div>

        <div className="dc-profile-grid">
          <div className="dc-profile-card dc-profile-identity">
            <div className="dc-profile-avatar-lg" style={{ background: getAvatarColor(clientIndex >= 0 ? clientIndex : 0) }}>
              {getInitials(client.prenom, client.nom)}
            </div>
            <h3 className="dc-profile-name">{client.prenom} {client.nom}</h3>
            <p className="dc-profile-since">Client depuis {client.clientDepuis}</p>
            {client.dietTags.length > 0 && (
              <div className="dc-profile-diet-tags">
                {client.dietTags.map(tag => (
                  <span
                    key={tag}
                    className="dc-tag"
                    style={{
                      color: TAG_STYLES[tag]?.color || '#666',
                      background: TAG_STYLES[tag]?.bg || '#f0f0f0',
                    }}
                  >
                    {tag}
                  </span>
                ))}
              </div>
            )}
            <div className="dc-profile-contact-info">
              <div className="dc-profile-contact-row">
                <Phone size={14} />
                <span>{client.telephone}</span>
              </div>
              <div className="dc-profile-contact-row">
                <Mail size={14} />
                <span>{client.email}</span>
              </div>
            </div>
          </div>

          <div className="dc-profile-card dc-profile-stats-card">
            <div className="dc-profile-stats-grid">
              <div className="dc-profile-stat-box">
                <span className="dc-profile-stat-label">TOTAL DÉPENSÉ</span>
                <span className="dc-profile-stat-value">{client.depense.toFixed(2).replace('.', ',')}€</span>
              </div>
              <div className="dc-profile-stat-box">
                <span className="dc-profile-stat-label">PANIER MOYEN</span>
                <span className="dc-profile-stat-value">{client.panierMoyen.toFixed(2).replace('.', ',')}€</span>
              </div>
              <div className="dc-profile-stat-box">
                <span className="dc-profile-stat-label">VISITES</span>
                <span className="dc-profile-stat-value">{client.visites}</span>
              </div>
              <div className="dc-profile-stat-box">
                <span className="dc-profile-stat-label">NO-SHOW</span>
                <span className="dc-profile-stat-value">{client.noShow}%</span>
              </div>
            </div>
          </div>

          <div className="dc-profile-card dc-profile-notes">
            <div className="dc-notes-header">
              <h4 className="dc-notes-title">Notes de service</h4>
              <button className="dc-notes-edit-btn" onClick={() => setEditingNotes(!editingNotes)}>
                <Edit2 size={14} />
              </button>
            </div>
            {editingNotes ? (
              <textarea
                className="dc-notes-textarea"
                value={notesValue}
                onChange={e => setNotesValue(e.target.value)}
                placeholder="Ajouter une note..."
              />
            ) : (
              <p className="dc-notes-text">{notesValue || 'Aucune note'}</p>
            )}
          </div>
        </div>

        {client.favoris.length > 0 && (
          <div className="dc-favoris-section">
            <h3 className="dc-section-title">Ses favoris</h3>
            <div className="dc-favoris-grid">
              {client.favoris.map((fav, i) => (
                <div key={i} className="dc-favori-card">
                  <div className="dc-favori-img">
                    <span className="dc-favori-placeholder">🍽️</span>
                  </div>
                  <div className="dc-favori-info">
                    <span className="dc-favori-name">{fav.nom}</span>
                    <span className="dc-favori-count">Commandé {fav.commandes} fois</span>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        <div className="dc-historique-section">
          <h3 className="dc-section-title">Historique des commandes</h3>
          <div className="dc-table-container">
            <table className="dc-table">
              <thead>
                <tr>
                  <th>ID</th>
                  <th>TYPE</th>
                  <th>DATE</th>
                  <th>STATUT</th>
                  <th>MONTANT</th>
                </tr>
              </thead>
              <tbody>
                {client.historique.map(cmd => (
                  <tr key={cmd.id} className="dc-table-row">
                    <td className="dc-td-id">{cmd.id}</td>
                    <td>{cmd.type}</td>
                    <td>{cmd.date}</td>
                    <td>
                      <span
                        className="dc-statut-badge"
                        style={{
                          color: STATUT_STYLES[cmd.statut]?.color || '#666',
                          background: STATUT_STYLES[cmd.statut]?.bg || '#f0f0f0',
                        }}
                      >
                        {cmd.statut}
                      </span>
                    </td>
                    <td className="dc-td-montant">{cmd.montant}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    )
  }

  return (
    <div className="dc-page">
      <div className="dc-content">
        {view === 'list' ? renderClientList() : renderClientProfile()}
      </div>
      {showExport && renderExportModal()}
    </div>
  )
}

export default DonneesClientsPage
