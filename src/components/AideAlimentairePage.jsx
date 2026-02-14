import React, { useState, useEffect, useCallback, useRef } from 'react'
import { Heart, Package, Clock, ShoppingBag, Plus, Edit2, Trash2, X, Check, ChevronDown, Users, TrendingUp, Calendar, MapPin, Eye, EyeOff, Infinity, AlertCircle, ArrowLeft, Upload, Copy, DollarSign, RotateCcw } from 'lucide-react'
import './AideAlimentairePage.css'

const ALLERGENS_LIST = [
  { key: 'gluten', label: 'Gluten' },
  { key: 'arachides', label: 'Arachides' },
  { key: 'soja', label: 'Soja' },
  { key: 'crustaces', label: 'Crustacés' },
  { key: 'lactose', label: 'Lactose' },
  { key: 'oeuf', label: 'Oeuf' },
]

const DIET_OPTIONS = [
  { key: 'halal', label: 'Halal', emoji: '🕌' },
  { key: 'vegan', label: 'Vegan', emoji: '🌱' },
  { key: 'vegetarien', label: 'Végétarien', emoji: '🟧' },
  { key: 'sans_gluten', label: 'Sans gluten', emoji: '🍪' },
  { key: 'kasher', label: 'Kasher', emoji: '✡️' },
]

const STATS = [
  { icon: Package, label: 'Paniers distribués', value: '1 247', subtitle: 'depuis le lancement', gradient: 'linear-gradient(135deg, #FFAF3B, #FF9239)' },
  { icon: Users, label: 'Personnes aidées', value: '893', subtitle: 'bénéficiaires uniques', gradient: 'linear-gradient(135deg, #7B1FA2, #9C27B0)' },
  { icon: TrendingUp, label: 'Économies réalisées', value: '6 420 €', subtitle: 'pour les bénéficiaires', gradient: 'linear-gradient(135deg, #43A047, #66BB6A)' },
  { icon: DollarSign, label: 'CA réalisé', value: '8 934 €', subtitle: 'revenus paniers solidaires & invendus', gradient: 'linear-gradient(135deg, #1976D2, #42A5F5)' },
]

const MENU_DISHES = [
  { id: 1, name: 'Burger Classic', price: 12.90 },
  { id: 2, name: 'Pizza Margherita', price: 10.50 },
  { id: 3, name: 'Salade César', price: 9.90 },
  { id: 4, name: 'Pâtes Carbonara', price: 11.50 },
  { id: 5, name: 'Wrap Poulet', price: 8.90 },
  { id: 6, name: 'Bowl Veggie', price: 10.90 },
  { id: 7, name: 'Soupe du jour', price: 6.50 },
  { id: 8, name: 'Croque-Monsieur', price: 7.90 },
]

const INITIAL_SOLIDARITY = [
  { id: 1, dishId: 1, dishName: 'Burger Classic', originalPrice: 12.90, solidarityPrice: 3.50, quantity: null, active: true, availability: 'always', days: [], hours: '', photo: null, allergens: [], dietLabels: [] },
  { id: 2, dishId: 3, dishName: 'Salade César', originalPrice: 9.90, solidarityPrice: 2.90, quantity: 10, active: true, availability: 'always', days: [], hours: '', photo: null, allergens: [], dietLabels: [] },
  { id: 3, dishId: 7, dishName: 'Soupe du jour', originalPrice: 6.50, solidarityPrice: 1.50, quantity: 5, active: false, availability: 'specific', days: ['Lun', 'Mar', 'Mer'], hours: '11:30 - 14:00', photo: null, allergens: [], dietLabels: [] },
]

const INITIAL_UNSOLD = [
  { id: 1, name: 'Panier surprise du jour', description: 'Assortiment de plats du jour invendus', contents: '1 plat principal + 1 accompagnement + 1 dessert', price: 3.99, pickupStart: '2026-02-08T17:00', pickupEnd: '2026-02-08T20:00', quantity: 3, quantityLeft: 2, status: 'disponible', photo: null, allergens: ['arachides', 'lactose'], dietLabels: ['vegan'], tva: 20 },
  { id: 2, name: 'Panier viennoiseries', description: 'Viennoiseries et pâtisseries du matin', contents: '3 croissants + 2 pains au chocolat', price: 2.50, pickupStart: '2026-02-08T14:00', pickupEnd: '2026-02-08T16:00', quantity: 2, quantityLeft: 0, status: 'reserve', photo: null, allergens: ['arachides', 'lactose'], dietLabels: ['vegan'], tva: 20 },
  { id: 3, name: 'Panier anti-gaspi midi', description: 'Restes du service du midi, qualité garantie', contents: 'Plat du jour + salade', price: 4.50, pickupStart: '2026-02-07T14:00', pickupEnd: '2026-02-07T17:00', quantity: 1, quantityLeft: 0, status: 'recupere', photo: null, allergens: ['arachides', 'lactose'], dietLabels: ['vegan'], tva: 20 },
  { id: 4, name: 'Panier desserts', description: 'Desserts maison à prix réduit', contents: '2 parts de gâteau + 1 mousse', price: 3.00, pickupStart: '2026-02-06T16:00', pickupEnd: '2026-02-06T19:00', quantity: 2, quantityLeft: 2, status: 'expire', photo: null, allergens: ['arachides', 'lactose'], dietLabels: ['vegan'], tva: 20 },
]

const TABS = [
  { key: 'solidaires', label: 'Paniers solidaires' },
  { key: 'invendus', label: 'Paniers invendus' },
]

const STATUS_LABELS = {
  disponible: 'Disponible',
  reserve: 'Réservé',
  recupere: 'Récupéré',
  expire: 'Expiré',
}

const STATUS_COLORS = {
  disponible: '#43A047',
  reserve: '#FF9239',
  recupere: '#700CBF',
  expire: '#999',
}

function getCountdown(endDateStr) {
  const now = new Date()
  const end = new Date(endDateStr)
  const diff = end.getTime() - now.getTime()
  if (diff <= 0) return null
  const hours = Math.floor(diff / (1000 * 60 * 60))
  const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60))
  if (hours > 0) return `${hours}h ${minutes}min`
  return `${minutes}min`
}

function AideAlimentairePage() {
  const [activeTab, setActiveTab] = useState('solidaires')
  const [viewMode, setViewMode] = useState('list')
  const [solidarityOffers, setSolidarityOffers] = useState(INITIAL_SOLIDARITY)
  const [unsoldBaskets, setUnsoldBaskets] = useState(INITIAL_UNSOLD)
  const [showSolidarityModal, setShowSolidarityModal] = useState(false)
  const [editingSolidarity, setEditingSolidarity] = useState(null)
  const [editingUnsold, setEditingUnsold] = useState(null)
  const [, setTick] = useState(0)
  const [showRemettrePopup, setShowRemettrePopup] = useState(null)
  const [remettreForm, setRemettreForm] = useState({ pickupStart: '', pickupEnd: '' })

  const fileInputRef = useRef(null)

  const [toasts, setToasts] = useState([])
  const addToast = useCallback((message, type = 'success') => {
    const id = Date.now() + Math.random()
    setToasts(prev => [...prev, { id, message, type }])
    setTimeout(() => setToasts(prev => prev.filter(t => t.id !== id)), 4000)
  }, [])

  const [solForm, setSolForm] = useState({
    selectedDishes: [],
    prices: {},
    quantityType: 'unlimited',
    quantityValue: 5,
    availability: 'always',
    days: [],
    hours: '',
    allergens: [],
    dietLabels: [],
  })

  const [unsoldForm, setUnsoldForm] = useState({
    name: '',
    description: '',
    contents: '',
    price: '',
    pickupStart: '',
    pickupEnd: '',
    quantity: 1,
    photo: null,
    allergens: [],
    dietLabels: [],
    tva: 20,
  })

  useEffect(() => {
    const interval = setInterval(() => setTick(t => t + 1), 60000)
    return () => clearInterval(interval)
  }, [])

  const resetSolForm = () => {
    setSolForm({ selectedDishes: [], prices: {}, quantityType: 'unlimited', quantityValue: 5, availability: 'always', days: [], hours: '', allergens: [], dietLabels: [] })
    setEditingSolidarity(null)
  }

  const resetUnsoldForm = () => {
    setUnsoldForm({ name: '', description: '', contents: '', price: '', pickupStart: '', pickupEnd: '', quantity: 1, photo: null, allergens: [], dietLabels: [], tva: 20 })
    setEditingUnsold(null)
  }

  const openSolidarityCreate = () => {
    resetSolForm()
    setShowSolidarityModal(true)
  }

  const openSolidarityEdit = (offer) => {
    setEditingSolidarity(offer)
    const dish = MENU_DISHES.find(d => d.id === offer.dishId)
    setSolForm({
      selectedDishes: dish ? [dish.id] : [],
      prices: { [offer.dishId]: offer.solidarityPrice },
      quantityType: offer.quantity === null ? 'unlimited' : 'limited',
      quantityValue: offer.quantity || 5,
      availability: offer.availability,
      days: offer.days || [],
      hours: offer.hours || '',
      allergens: offer.allergens || [],
      dietLabels: offer.dietLabels || [],
    })
    setShowSolidarityModal(true)
  }

  const saveSolidarity = () => {
    if (solForm.selectedDishes.length === 0) return
    const newOffers = solForm.selectedDishes.map(dishId => {
      const dish = MENU_DISHES.find(d => d.id === dishId)
      if (!dish) return null
      return {
        id: editingSolidarity ? editingSolidarity.id : Date.now() + dishId,
        dishId: dish.id,
        dishName: dish.name,
        originalPrice: dish.price,
        solidarityPrice: parseFloat(solForm.prices[dishId]) || dish.price * 0.3,
        quantity: solForm.quantityType === 'unlimited' ? null : parseInt(solForm.quantityValue) || 5,
        active: true,
        availability: solForm.availability,
        days: solForm.days,
        hours: solForm.hours,
        photo: editingSolidarity ? editingSolidarity.photo : null,
        allergens: solForm.allergens,
        dietLabels: solForm.dietLabels,
      }
    }).filter(Boolean)

    if (editingSolidarity) {
      setSolidarityOffers(prev => prev.map(o => o.id === editingSolidarity.id ? newOffers[0] : o))
    } else {
      setSolidarityOffers(prev => [...prev, ...newOffers])
    }
    setShowSolidarityModal(false)
    resetSolForm()
    addToast('Panier solidaire enregistré avec succès')
  }

  const deleteSolidarity = (id) => {
    setSolidarityOffers(prev => prev.filter(o => o.id !== id))
    addToast('Panier solidaire supprimé')
  }

  const toggleSolidarityActive = (id) => {
    setSolidarityOffers(prev => prev.map(o => o.id === id ? { ...o, active: !o.active } : o))
  }

  const openUnsoldCreate = () => {
    resetUnsoldForm()
    setEditingUnsold(null)
    setViewMode('createUnsold')
  }

  const openUnsoldEdit = (basket) => {
    setEditingUnsold(basket)
    setUnsoldForm({
      name: basket.name,
      description: basket.description,
      contents: basket.contents,
      price: basket.price,
      pickupStart: basket.pickupStart,
      pickupEnd: basket.pickupEnd,
      quantity: basket.quantity,
      photo: basket.photo || null,
      allergens: basket.allergens || [],
      dietLabels: basket.dietLabels || [],
      tva: basket.tva || 20,
    })
    setViewMode('editUnsold')
  }

  const saveUnsold = () => {
    if (!unsoldForm.name || !unsoldForm.price) return
    const basket = {
      id: editingUnsold ? editingUnsold.id : Date.now(),
      name: unsoldForm.name,
      description: unsoldForm.description,
      contents: unsoldForm.contents,
      price: parseFloat(unsoldForm.price) || 0,
      pickupStart: unsoldForm.pickupStart,
      pickupEnd: unsoldForm.pickupEnd,
      quantity: parseInt(unsoldForm.quantity) || 1,
      quantityLeft: editingUnsold ? editingUnsold.quantityLeft : parseInt(unsoldForm.quantity) || 1,
      status: editingUnsold ? editingUnsold.status : 'disponible',
      photo: unsoldForm.photo,
      allergens: unsoldForm.allergens,
      dietLabels: unsoldForm.dietLabels,
      tva: parseFloat(unsoldForm.tva) || 20,
    }

    if (editingUnsold) {
      setUnsoldBaskets(prev => prev.map(b => b.id === editingUnsold.id ? { ...basket, quantityLeft: editingUnsold.quantityLeft, status: editingUnsold.status } : b))
    } else {
      setUnsoldBaskets(prev => [basket, ...prev])
    }
    setViewMode('list')
    resetUnsoldForm()
    addToast('Panier invendu enregistré avec succès')
  }

  const deleteUnsold = (id) => {
    setUnsoldBaskets(prev => prev.filter(b => b.id !== id))
    setViewMode('list')
    resetUnsoldForm()
    addToast('Panier invendu supprimé')
  }

  const duplicateUnsold = () => {
    if (!editingUnsold) return
    const dup = {
      ...editingUnsold,
      id: Date.now(),
      name: unsoldForm.name + ' (copie)',
      description: unsoldForm.description,
      contents: unsoldForm.contents,
      price: parseFloat(unsoldForm.price) || 0,
      quantity: parseInt(unsoldForm.quantity) || 1,
      quantityLeft: parseInt(unsoldForm.quantity) || 1,
      status: 'disponible',
      photo: unsoldForm.photo,
      allergens: unsoldForm.allergens,
      dietLabels: unsoldForm.dietLabels,
      tva: parseFloat(unsoldForm.tva) || 20,
      pickupStart: unsoldForm.pickupStart,
      pickupEnd: unsoldForm.pickupEnd,
    }
    setUnsoldBaskets(prev => [dup, ...prev])
    setViewMode('list')
    resetUnsoldForm()
    addToast('Panier invendu dupliqué avec succès')
  }

  const handlePhotoUpload = (e) => {
    const file = e.target.files?.[0]
    if (!file) return
    if (file.size > 10 * 1024 * 1024) {
      addToast('Le fichier est trop volumineux (max 10 MB)', 'error')
      return
    }
    if (!['image/jpeg', 'image/png'].includes(file.type)) {
      addToast('Format non supporté (JPEG ou PNG uniquement)', 'error')
      return
    }
    const reader = new FileReader()
    reader.onload = (ev) => {
      setUnsoldForm(prev => ({ ...prev, photo: ev.target.result }))
    }
    reader.readAsDataURL(file)
  }

  const toggleUnsoldAllergen = (key) => {
    setUnsoldForm(prev => ({
      ...prev,
      allergens: prev.allergens.includes(key) ? prev.allergens.filter(a => a !== key) : [...prev.allergens, key],
    }))
  }

  const toggleUnsoldDiet = (key) => {
    setUnsoldForm(prev => ({
      ...prev,
      dietLabels: prev.dietLabels.includes(key) ? prev.dietLabels.filter(d => d !== key) : [...prev.dietLabels, key],
    }))
  }

  const toggleSolAllergen = (key) => {
    setSolForm(prev => ({
      ...prev,
      allergens: prev.allergens.includes(key) ? prev.allergens.filter(a => a !== key) : [...prev.allergens, key],
    }))
  }

  const toggleSolDiet = (key) => {
    setSolForm(prev => ({
      ...prev,
      dietLabels: prev.dietLabels.includes(key) ? prev.dietLabels.filter(d => d !== key) : [...prev.dietLabels, key],
    }))
  }

  const toggleDay = (day) => {
    setSolForm(prev => ({
      ...prev,
      days: prev.days.includes(day) ? prev.days.filter(d => d !== day) : [...prev.days, day],
    }))
  }

  const toggleDish = (dishId) => {
    setSolForm(prev => {
      const selected = prev.selectedDishes.includes(dishId)
        ? prev.selectedDishes.filter(id => id !== dishId)
        : [...prev.selectedDishes, dishId]
      return { ...prev, selectedDishes: selected }
    })
  }

  const handleRemettre = (basket) => {
    setShowRemettrePopup(basket)
    const now = new Date()
    const later = new Date(now.getTime() + 3 * 60 * 60 * 1000)
    const fmt = (d) => d.toISOString().slice(0, 16)
    setRemettreForm({ pickupStart: fmt(now), pickupEnd: fmt(later) })
  }

  const confirmRemettre = () => {
    if (!showRemettrePopup || !remettreForm.pickupStart || !remettreForm.pickupEnd) return
    setUnsoldBaskets(prev => prev.map(b =>
      b.id === showRemettrePopup.id
        ? { ...b, status: 'disponible', pickupStart: remettreForm.pickupStart, pickupEnd: remettreForm.pickupEnd, quantityLeft: b.quantity }
        : b
    ))
    setShowRemettrePopup(null)
    addToast('Panier remis en ligne avec succès')
  }

  const renderToasts = () => (
    <div className="aap-toasts">
      {toasts.map(t => (
        <div key={t.id} className={`aap-toast ${t.type === 'error' ? 'aap-toast-error' : ''}`}>
          <Check size={16} />
          {t.message}
        </div>
      ))}
    </div>
  )

  const renderStats = () => (
    <div className="aap-stats-row">
      {STATS.map((stat, i) => {
        const Icon = stat.icon
        return (
          <div key={i} className="aap-stat-card" style={{ background: stat.gradient }}>
            <div className="aap-stat-icon-wrap">
              <Icon size={28} />
            </div>
            <div className="aap-stat-label">{stat.label}</div>
            <div className="aap-stat-value">{stat.value}</div>
            <div className="aap-stat-subtitle">{stat.subtitle}</div>
          </div>
        )
      })}
    </div>
  )

  const renderSolidarityTab = () => (
    <div className="aap-tab-content">
      <div className="aap-tab-header">
        <h3 className="aap-tab-title">Vos paniers solidaires</h3>
        <button className="aap-btn-primary" onClick={openSolidarityCreate}>
          <Plus size={18} />
          Créer un panier solidaire
        </button>
      </div>
      {solidarityOffers.length === 0 ? (
        <div className="aap-empty">
          <ShoppingBag size={48} />
          <p>Aucun panier solidaire créé</p>
          <span>Proposez vos plats à prix réduit pour aider les personnes en difficulté</span>
        </div>
      ) : (
        <div className="aap-offers-grid">
          {solidarityOffers.map(offer => (
            <div key={offer.id} className={`aap-offer-card ${!offer.active ? 'aap-offer-inactive' : ''}`}>
              <div className="aap-offer-photo">
                {offer.photo ? (
                  <img src={offer.photo} alt={offer.dishName} className="aap-offer-photo-img" />
                ) : (
                  <ShoppingBag size={32} />
                )}
              </div>
              <div className="aap-offer-body">
                <div className="aap-offer-top">
                  <h4 className="aap-offer-name">{offer.dishName}</h4>
                  <div className="aap-offer-actions">
                    <button className="aap-icon-btn" onClick={() => openSolidarityEdit(offer)}>
                      <Edit2 size={16} />
                    </button>
                    <button className="aap-icon-btn aap-icon-btn-danger" onClick={() => deleteSolidarity(offer.id)}>
                      <Trash2 size={16} />
                    </button>
                  </div>
                </div>
                <div className="aap-offer-prices">
                  <span className="aap-price-original">{offer.originalPrice.toFixed(2)} €</span>
                  <span className="aap-price-solidarity">{offer.solidarityPrice.toFixed(2)} €</span>
                </div>
                {(offer.dietLabels?.length > 0 || offer.allergens?.length > 0) && (
                  <div className="aap-offer-tags">
                    {offer.dietLabels?.map(d => {
                      const opt = DIET_OPTIONS.find(o => o.key === d)
                      return opt ? <span key={d} className="aap-diet-tag">{opt.emoji} {opt.label}</span> : null
                    })}
                  </div>
                )}
                <div className="aap-offer-meta">
                  <span className="aap-quantity-badge">
                    {offer.quantity === null ? (
                      <><Infinity size={14} /> Illimité</>
                    ) : (
                      <>{offer.quantity} restants</>
                    )}
                  </span>
                  {offer.availability === 'specific' && (
                    <span className="aap-availability-badge">
                      <Calendar size={14} />
                      {offer.days.join(', ')} {offer.hours}
                    </span>
                  )}
                </div>
                <div className="aap-offer-footer">
                  <div className="aap-toggle-wrap" onClick={() => toggleSolidarityActive(offer.id)}>
                    <div className={`aap-toggle ${offer.active ? 'aap-toggle-on' : ''}`}>
                      <div className="aap-toggle-knob" />
                    </div>
                    <span className="aap-toggle-label">{offer.active ? 'Actif' : 'Inactif'}</span>
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )

  const renderUnsoldTab = () => (
    <div className="aap-tab-content">
      <div className="aap-tab-header">
        <h3 className="aap-tab-title">Vos paniers invendus</h3>
        <button className="aap-btn-primary" onClick={openUnsoldCreate}>
          <Plus size={18} />
          Créer un panier invendu
        </button>
      </div>
      {unsoldBaskets.length === 0 ? (
        <div className="aap-empty">
          <Package size={48} />
          <p>Aucun panier invendu créé</p>
          <span>Réduisez le gaspillage en proposant vos invendus à petit prix</span>
        </div>
      ) : (
        <div className="aap-unsold-grid">
          {unsoldBaskets.map(basket => {
            const countdown = basket.status === 'disponible' ? getCountdown(basket.pickupEnd) : null
            return (
              <div key={basket.id} className="aap-unsold-card">
                <div className="aap-unsold-photo-area">
                  {basket.photo ? (
                    <img src={basket.photo} alt={basket.name} className="aap-unsold-photo-img" />
                  ) : (
                    <div className="aap-unsold-photo-placeholder">
                      <Package size={36} />
                    </div>
                  )}
                  <div className="aap-unsold-status" style={{ background: STATUS_COLORS[basket.status] }}>
                    {STATUS_LABELS[basket.status]}
                  </div>
                </div>
                <div className="aap-unsold-body">
                  <div className="aap-unsold-top-row">
                    <h4 className="aap-unsold-name">{basket.name}</h4>
                    {countdown && (
                      <div className="aap-countdown">
                        <Clock size={14} />
                        {countdown}
                      </div>
                    )}
                  </div>
                  <p className="aap-unsold-desc">{basket.description}</p>
                  {basket.dietLabels?.length > 0 && (
                    <div className="aap-offer-tags">
                      {basket.dietLabels.map(d => {
                        const opt = DIET_OPTIONS.find(o => o.key === d)
                        return opt ? <span key={d} className="aap-diet-tag">{opt.emoji} {opt.label}</span> : null
                      })}
                    </div>
                  )}
                  <div className="aap-unsold-contents">
                    <Package size={14} />
                    {basket.contents}
                  </div>
                  <div className="aap-unsold-price-row">
                    <span className="aap-unsold-price">{basket.price.toFixed(2)} €</span>
                    <span className="aap-unsold-qty">{basket.quantityLeft}/{basket.quantity} disponible(s)</span>
                  </div>
                  <div className="aap-unsold-pickup">
                    <MapPin size={14} />
                    À emporter
                    <span className="aap-unsold-pickup-time">
                      <Clock size={14} />
                      {new Date(basket.pickupStart).toLocaleString('fr-FR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' })} → {new Date(basket.pickupEnd).toLocaleString('fr-FR', { hour: '2-digit', minute: '2-digit' })}
                    </span>
                  </div>
                  <div className="aap-unsold-actions">
                    {(basket.status === 'expire' || basket.status === 'recupere') && (
                      <button className="aap-btn-remettre" onClick={() => handleRemettre(basket)}>
                        <RotateCcw size={14} />
                        Remettre en ligne
                      </button>
                    )}
                    {(basket.status === 'disponible' || basket.status === 'reserve') && (
                      <button className="aap-icon-btn" onClick={() => openUnsoldEdit(basket)}>
                        <Edit2 size={16} />
                      </button>
                    )}
                    <button className="aap-icon-btn aap-icon-btn-danger" onClick={() => deleteUnsold(basket.id)}>
                      <Trash2 size={16} />
                    </button>
                  </div>
                </div>
              </div>
            )
          })}
        </div>
      )}
    </div>
  )

  const renderSolidarityModal = () => (
    <div className="aap-modal-overlay" onClick={() => { setShowSolidarityModal(false); resetSolForm() }}>
      <div className="aap-modal aap-modal-wide" onClick={e => e.stopPropagation()}>
        <div className="aap-modal-header">
          <h3>{editingSolidarity ? 'Modifier le panier solidaire' : 'Créer un panier solidaire'}</h3>
          <button className="aap-modal-close" onClick={() => { setShowSolidarityModal(false); resetSolForm() }}>
            <X size={20} />
          </button>
        </div>
        <div className="aap-modal-body">
          <div className="aap-form-section">
            <label className="aap-form-label">Sélectionnez les plats</label>
            <div className="aap-dishes-list">
              {MENU_DISHES.map(dish => (
                <div key={dish.id} className={`aap-dish-item ${solForm.selectedDishes.includes(dish.id) ? 'aap-dish-selected' : ''}`} onClick={() => toggleDish(dish.id)}>
                  <div className="aap-dish-check">
                    {solForm.selectedDishes.includes(dish.id) ? <Check size={16} /> : null}
                  </div>
                  <span className="aap-dish-name">{dish.name}</span>
                  <span className="aap-dish-price">{dish.price.toFixed(2)} €</span>
                </div>
              ))}
            </div>
          </div>

          {solForm.selectedDishes.length > 0 && (
            <div className="aap-form-section">
              <label className="aap-form-label">Prix solidaire par plat</label>
              {solForm.selectedDishes.map(dishId => {
                const dish = MENU_DISHES.find(d => d.id === dishId)
                return (
                  <div key={dishId} className="aap-price-input-row">
                    <span>{dish?.name}</span>
                    <div className="aap-price-input-wrap">
                      <input
                        type="number"
                        step="0.10"
                        min="0"
                        className="aap-input aap-input-small"
                        value={solForm.prices[dishId] || ''}
                        onChange={e => setSolForm(prev => ({ ...prev, prices: { ...prev.prices, [dishId]: e.target.value } }))}
                        placeholder={(dish?.price * 0.3).toFixed(2)}
                      />
                      <span className="aap-input-suffix">€</span>
                    </div>
                  </div>
                )
              })}
            </div>
          )}

          <div className="aap-form-section">
            <label className="aap-form-label">Quantité</label>
            <div className="aap-radio-group">
              <div className={`aap-radio-option ${solForm.quantityType === 'unlimited' ? 'aap-radio-active' : ''}`} onClick={() => setSolForm(prev => ({ ...prev, quantityType: 'unlimited' }))}>
                <Infinity size={16} />
                Illimité
              </div>
              <div className={`aap-radio-option ${solForm.quantityType === 'limited' ? 'aap-radio-active' : ''}`} onClick={() => setSolForm(prev => ({ ...prev, quantityType: 'limited' }))}>
                Limité
              </div>
            </div>
            {solForm.quantityType === 'limited' && (
              <input
                type="number"
                min="1"
                className="aap-input"
                value={solForm.quantityValue}
                onChange={e => setSolForm(prev => ({ ...prev, quantityValue: e.target.value }))}
                placeholder="Nombre"
              />
            )}
          </div>

          <div className="aap-form-section">
            <label className="aap-form-label">Disponibilité</label>
            <div className="aap-radio-group">
              <div className={`aap-radio-option ${solForm.availability === 'always' ? 'aap-radio-active' : ''}`} onClick={() => setSolForm(prev => ({ ...prev, availability: 'always' }))}>
                Toujours disponible
              </div>
              <div className={`aap-radio-option ${solForm.availability === 'specific' ? 'aap-radio-active' : ''}`} onClick={() => setSolForm(prev => ({ ...prev, availability: 'specific' }))}>
                Jours / horaires spécifiques
              </div>
            </div>
            {solForm.availability === 'specific' && (
              <div className="aap-availability-details">
                <div className="aap-days-picker">
                  {['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'].map(day => (
                    <button key={day} className={`aap-day-btn ${solForm.days.includes(day) ? 'aap-day-active' : ''}`} onClick={() => toggleDay(day)}>
                      {day}
                    </button>
                  ))}
                </div>
                <input
                  type="text"
                  className="aap-input"
                  value={solForm.hours}
                  onChange={e => setSolForm(prev => ({ ...prev, hours: e.target.value }))}
                  placeholder="ex: 11:30 - 14:00"
                />
              </div>
            )}
          </div>

          <div className="aap-form-section">
            <div className="aap-form-label-row">
              <label className="aap-form-label">Description (optionnel)</label>
              <div className="aap-diet-inline">
                {DIET_OPTIONS.map(opt => (
                  <label key={opt.key} className={`aap-diet-check ${solForm.dietLabels.includes(opt.key) ? 'aap-diet-check-active' : ''}`}>
                    <input type="checkbox" checked={solForm.dietLabels.includes(opt.key)} onChange={() => toggleSolDiet(opt.key)} />
                    <span>{opt.emoji} {opt.label}</span>
                  </label>
                ))}
              </div>
            </div>
          </div>

          <div className="aap-form-section">
            <label className="aap-form-label">Allergènes</label>
            <div className="aap-allergens-grid">
              {ALLERGENS_LIST.map(al => (
                <label key={al.key} className={`aap-allergen-check ${solForm.allergens.includes(al.key) ? 'aap-allergen-active' : ''}`}>
                  <input type="checkbox" checked={solForm.allergens.includes(al.key)} onChange={() => toggleSolAllergen(al.key)} />
                  <span>{al.label}</span>
                </label>
              ))}
            </div>
          </div>
        </div>
        <div className="aap-modal-footer">
          <button className="aap-btn-secondary" onClick={() => { setShowSolidarityModal(false); resetSolForm() }}>Annuler</button>
          <button className="aap-btn-primary" onClick={saveSolidarity} disabled={solForm.selectedDishes.length === 0}>
            <Check size={18} />
            {editingSolidarity ? 'Modifier' : 'Créer'}
          </button>
        </div>
      </div>
    </div>
  )

  const renderUnsoldFormView = () => {
    const isEditing = viewMode === 'editUnsold'
    return (
      <div className="aap-form-page">
        <div className="aap-form-page-header">
          <button className="aap-back-btn" onClick={() => { setViewMode('list'); resetUnsoldForm() }}>
            <ArrowLeft size={20} />
          </button>
          <h2 className="aap-form-page-title">
            Paniers invendus - {isEditing ? 'modifier un panier invendu' : 'créer un panier invendu'}
          </h2>
        </div>

        <div className="aap-form-page-body">
          <div className="aap-form-section">
            <label className="aap-form-label">Nom</label>
            <input
              type="text"
              className="aap-input aap-input-large"
              value={unsoldForm.name}
              onChange={e => setUnsoldForm(prev => ({ ...prev, name: e.target.value }))}
              placeholder="ex: Panier surprise du jour"
            />
          </div>

          <div className="aap-form-section">
            <label className="aap-form-label">Photo</label>
            <div className="aap-photo-upload-area">
              <div className="aap-photo-preview">
                {unsoldForm.photo ? (
                  <img src={unsoldForm.photo} alt="Preview" className="aap-photo-preview-img" />
                ) : (
                  <div className="aap-photo-placeholder">
                    <Package size={32} />
                  </div>
                )}
              </div>
              <div className="aap-photo-info">
                <p className="aap-photo-specs">Up to 10 MB JPEG, PNG</p>
                <p className="aap-photo-specs">Height: 550 px Width: 440 px</p>
                <button className="aap-btn-upload" onClick={() => fileInputRef.current?.click()}>
                  <Plus size={16} />
                  Ajouter / modifier
                </button>
                <input
                  ref={fileInputRef}
                  type="file"
                  accept="image/jpeg,image/png"
                  style={{ display: 'none' }}
                  onChange={handlePhotoUpload}
                />
              </div>
            </div>
          </div>

          <div className="aap-form-section">
            <div className="aap-form-label-row">
              <label className="aap-form-label">Description (optionnel)</label>
              <div className="aap-diet-inline">
                {DIET_OPTIONS.map(opt => (
                  <label key={opt.key} className={`aap-diet-check ${unsoldForm.dietLabels.includes(opt.key) ? 'aap-diet-check-active' : ''}`}>
                    <input type="checkbox" checked={unsoldForm.dietLabels.includes(opt.key)} onChange={() => toggleUnsoldDiet(opt.key)} />
                    <span>{opt.emoji} {opt.label}</span>
                  </label>
                ))}
              </div>
            </div>
            <textarea
              className="aap-input aap-textarea"
              value={unsoldForm.description}
              onChange={e => setUnsoldForm(prev => ({ ...prev, description: e.target.value }))}
              placeholder="Décrivez votre panier..."
              rows={3}
            />
          </div>

          <div className="aap-form-section">
            <label className="aap-form-label">Contenu</label>
            <textarea
              className="aap-input aap-textarea"
              value={unsoldForm.contents}
              onChange={e => setUnsoldForm(prev => ({ ...prev, contents: e.target.value }))}
              placeholder="ex: 1 plat principal + 1 dessert"
              rows={2}
            />
          </div>

          <div className="aap-form-section">
            <label className="aap-form-label">Allergènes</label>
            <div className="aap-allergens-grid">
              {ALLERGENS_LIST.map(al => (
                <label key={al.key} className={`aap-allergen-check ${unsoldForm.allergens.includes(al.key) ? 'aap-allergen-active' : ''}`}>
                  <input type="checkbox" checked={unsoldForm.allergens.includes(al.key)} onChange={() => toggleUnsoldAllergen(al.key)} />
                  <span>{al.label}</span>
                </label>
              ))}
            </div>
          </div>

          <div className="aap-form-section">
            <label className="aap-form-label">Menu (par défaut)</label>
            <div className="aap-menu-badge-row">
              <span className="aap-menu-badge">Paniers invendus</span>
            </div>
          </div>

          <div className="aap-form-section">
            <div className="aap-price-fields-row">
              <div className="aap-price-field">
                <label className="aap-form-label">Prix (par défaut)</label>
                <div className="aap-price-input-styled">
                  <span className="aap-badge-euro">€</span>
                  <input
                    type="number"
                    step="0.01"
                    min="0"
                    className="aap-input"
                    value={unsoldForm.price}
                    onChange={e => setUnsoldForm(prev => ({ ...prev, price: e.target.value }))}
                    placeholder="3.99"
                  />
                </div>
              </div>
              <div className="aap-price-field">
                <label className="aap-form-label">Quantité (journalier)</label>
                <div className="aap-price-input-styled">
                  <span className="aap-badge-qty">Qté</span>
                  <input
                    type="number"
                    min="1"
                    max="100"
                    className="aap-input"
                    value={unsoldForm.quantity}
                    onChange={e => setUnsoldForm(prev => ({ ...prev, quantity: e.target.value }))}
                  />
                </div>
              </div>
              <div className="aap-price-field">
                <label className="aap-form-label">TVA (taxe rate)</label>
                <div className="aap-price-input-styled">
                  <input
                    type="number"
                    step="0.1"
                    min="0"
                    max="100"
                    className="aap-input"
                    value={unsoldForm.tva}
                    onChange={e => setUnsoldForm(prev => ({ ...prev, tva: e.target.value }))}
                  />
                  <span className="aap-badge-percent">%</span>
                </div>
              </div>
            </div>
          </div>

          <div className="aap-form-row">
            <div className="aap-form-section aap-form-half">
              <label className="aap-form-label">Début de récupération</label>
              <input
                type="datetime-local"
                className="aap-input"
                value={unsoldForm.pickupStart}
                onChange={e => setUnsoldForm(prev => ({ ...prev, pickupStart: e.target.value }))}
              />
            </div>
            <div className="aap-form-section aap-form-half">
              <label className="aap-form-label">Fin de récupération</label>
              <input
                type="datetime-local"
                className="aap-input"
                value={unsoldForm.pickupEnd}
                onChange={e => setUnsoldForm(prev => ({ ...prev, pickupEnd: e.target.value }))}
              />
            </div>
          </div>

          <div className="aap-form-section">
            <label className="aap-form-label">Mode de récupération</label>
            <div className="aap-collection-mode">
              <MapPin size={16} />
              À emporter uniquement
            </div>
          </div>

          <div className="aap-form-ctas">
            <button className="aap-btn-primary aap-btn-save" onClick={saveUnsold} disabled={!unsoldForm.name || !unsoldForm.price}>
              <Check size={18} />
              Enregistrer
            </button>
            {isEditing && (
              <>
                <button className="aap-btn-purple" onClick={() => deleteUnsold(editingUnsold.id)}>
                  <Trash2 size={18} />
                  Supprimer
                </button>
                <button className="aap-btn-purple" onClick={duplicateUnsold}>
                  <Copy size={18} />
                  Dupliquer
                </button>
              </>
            )}
          </div>
        </div>
      </div>
    )
  }

  const renderRemettrePopup = () => {
    if (!showRemettrePopup) return null
    return (
      <div className="aap-modal-overlay" onClick={() => setShowRemettrePopup(null)}>
        <div className="aap-modal aap-modal-small" onClick={e => e.stopPropagation()}>
          <div className="aap-modal-header">
            <h3>Remettre en ligne</h3>
            <button className="aap-modal-close" onClick={() => setShowRemettrePopup(null)}>
              <X size={20} />
            </button>
          </div>
          <div className="aap-modal-body">
            <p className="aap-remettre-desc">Définissez les nouveaux horaires de récupération pour « {showRemettrePopup.name} »</p>
            <div className="aap-form-section">
              <label className="aap-form-label">Début de récupération</label>
              <input
                type="datetime-local"
                className="aap-input"
                value={remettreForm.pickupStart}
                onChange={e => setRemettreForm(prev => ({ ...prev, pickupStart: e.target.value }))}
              />
            </div>
            <div className="aap-form-section">
              <label className="aap-form-label">Fin de récupération</label>
              <input
                type="datetime-local"
                className="aap-input"
                value={remettreForm.pickupEnd}
                onChange={e => setRemettreForm(prev => ({ ...prev, pickupEnd: e.target.value }))}
              />
            </div>
          </div>
          <div className="aap-modal-footer">
            <button className="aap-btn-secondary" onClick={() => setShowRemettrePopup(null)}>Annuler</button>
            <button className="aap-btn-primary" onClick={confirmRemettre} disabled={!remettreForm.pickupStart || !remettreForm.pickupEnd}>
              <Check size={18} />
              Remettre en ligne
            </button>
          </div>
        </div>
      </div>
    )
  }

  if (viewMode === 'createUnsold' || viewMode === 'editUnsold') {
    return (
      <div className="aap-page">
        {renderToasts()}
        {renderUnsoldFormView()}
      </div>
    )
  }

  return (
    <div className="aap-page">
      {renderToasts()}
      <div className="aap-header">
        <div className="aap-title-row">
          <Heart size={28} className="aap-title-icon" />
          <div>
            <h1 className="aap-title">Programme d'aide alimentaire</h1>
            <p className="aap-subtitle">Proposez vos plats et invendus à prix réduit pour aider les personnes en situation de précarité alimentaire</p>
          </div>
        </div>
      </div>

      {renderStats()}

      <div className="aap-banner">
        <AlertCircle size={20} />
        <p>En partenariat avec Giveats, votre restaurant participe activement à la lutte contre la précarité alimentaire. Chaque panier solidaire ou invendu proposé contribue à nourrir ceux qui en ont le plus besoin.</p>
      </div>

      <div className="aap-tabs-bar">
        <div className="aap-tabs-scroll">
          {TABS.map(tab => (
            <button
              key={tab.key}
              className={`aap-tab ${activeTab === tab.key ? 'active' : ''}`}
              onClick={() => setActiveTab(tab.key)}
            >
              {tab.key === 'solidaires' ? <ShoppingBag size={16} /> : <Package size={16} />}
              {tab.label}
            </button>
          ))}
        </div>
      </div>

      <div className="aap-content">
        {activeTab === 'solidaires' && renderSolidarityTab()}
        {activeTab === 'invendus' && renderUnsoldTab()}
      </div>

      {showSolidarityModal && renderSolidarityModal()}
      {renderRemettrePopup()}
    </div>
  )
}

export default AideAlimentairePage
