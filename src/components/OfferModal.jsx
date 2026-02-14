import React, { useState, useMemo, useCallback } from 'react'
import {
  X, Tag, Percent, Gift, Euro, ChevronDown, ChevronRight,
  Check, Users, TrendingUp, Target, Calendar, Clock,
  UtensilsCrossed, QrCode, ShoppingBag, Car, CheckCircle
} from 'lucide-react'

const REDUCTION_TYPES = [
  { key: 'pourcentage', icon: Percent, label: '%', sub: '-10%, -20%, -30%' },
  { key: 'gratuit', icon: Gift, label: '1 acheté = 1 offert', sub: 'BOGO' },
  { key: 'montant', icon: Euro, label: '€', sub: '-5€, -7€, -10€, -15€' },
]

const PERCENT_VALUES = [5, 10, 15, 20, 30, 50]
const AMOUNT_VALUES = [5, 7, 10, 15, 20, 25]

const SMART_SUGGESTIONS = [
  { label: 'Sur toute la carte', cats: ['entrees', 'plats', 'desserts', 'boissons'] },
  { label: 'Sur tous les desserts', cats: ['desserts'] },
  { label: 'Sur les entrées et plats', cats: ['entrees', 'plats'] },
  { label: 'Happy hour boissons', cats: ['boissons'] },
  { label: 'Menu complet', cats: ['entrees', 'plats', 'desserts'] },
  { label: 'Sur les plats et desserts', cats: ['plats', 'desserts'] },
]

const CATEGORIES_DATA = [
  {
    key: 'entrees', label: 'Entrées',
    items: [
      { id: 'e1', name: 'Salade César', price: 8.50 },
      { id: 'e2', name: 'Soupe à l\'oignon', price: 7.00 },
      { id: 'e3', name: 'Bruschetta', price: 6.50 },
      { id: 'e4', name: 'Carpaccio de bœuf', price: 12.00 },
    ]
  },
  {
    key: 'plats', label: 'Plats',
    items: [
      { id: 'p1', name: 'Steak frites', price: 18.50 },
      { id: 'p2', name: 'Poulet rôti', price: 15.00 },
      { id: 'p3', name: 'Saumon grillé', price: 19.00 },
      { id: 'p4', name: 'Risotto aux champignons', price: 16.00 },
    ]
  },
  {
    key: 'desserts', label: 'Desserts',
    items: [
      { id: 'd1', name: 'Tiramisu', price: 7.50 },
      { id: 'd2', name: 'Crème brûlée', price: 8.00 },
      { id: 'd3', name: 'Fondant chocolat', price: 9.00 },
    ]
  },
  {
    key: 'boissons', label: 'Boissons',
    items: [
      { id: 'b1', name: 'Coca-Cola', price: 3.50 },
      { id: 'b2', name: 'Jus d\'orange', price: 4.00 },
      { id: 'b3', name: 'Eau minérale', price: 2.50 },
      { id: 'b4', name: 'Café', price: 2.00 },
    ]
  },
  {
    key: 'partager', label: 'À partager',
    items: [
      { id: 'a1', name: 'Planche mixte', price: 22.00 },
      { id: 'a2', name: 'Nachos', price: 12.00 },
    ]
  },
]

const TARGETING_OPTIONS = [
  { key: 'top10', emoji: '🏆', label: 'Top 10 meilleurs clients', count: 10 },
  { key: 'top50', emoji: '⭐', label: 'Top 50 meilleurs clients', count: 50 },
  { key: 'top100', emoji: '💎', label: 'Top 100 meilleurs clients', count: 100 },
  { key: 'nouveaux', emoji: '👥', label: 'Nouveaux clients', count: 450 },
  { key: 'inactifs7', emoji: '💤', label: 'Inactifs 7 jours', count: 180 },
  { key: 'inactifs30', emoji: '💤', label: 'Inactifs 30 jours', count: 320 },
  { key: 'tous', emoji: '✅', label: 'Tous les utilisateurs', count: 2400 },
]

const ORDER_MODES = [
  { key: 'reservation', emoji: '🍽️', label: 'Réservation de table' },
  { key: 'qrcode', emoji: '📱', label: 'QR Code Ordering' },
  { key: 'emporter', emoji: '🛍️', label: 'À emporter' },
  { key: 'livraison', emoji: '🚗', label: 'Livraison' },
]

const COLORS = [
  { key: 'orange', value: '#FF9800', gradient: 'linear-gradient(135deg, #FFAF3B, #FF9239)' },
  { key: 'purple', value: '#9C27B0', gradient: 'linear-gradient(135deg, #9C27B0, #7B1FA2)' },
  { key: 'green', value: '#66BB6A', gradient: 'linear-gradient(135deg, #66BB6A, #43A047)' },
  { key: 'yellow', value: '#FFC107', gradient: 'linear-gradient(135deg, #FFC107, #FF9800)' },
]

const PERIOD_PRESETS = [
  { key: 'today', label: "Aujourd'hui" },
  { key: '1week', label: '1 semaine' },
  { key: 'tomorrow', label: 'Demain' },
  { key: '1month', label: '1 mois' },
  { key: '3months', label: '3 mois' },
  { key: '6months', label: '6 mois' },
]

const MIN_ORDER_PRESETS = [
  { label: 'Pas de minimum', value: '' },
  { label: '20€', value: '20' },
  { label: '30€', value: '30' },
  { label: '60€', value: '60' },
  { label: 'Personnalisé', value: 'custom' },
]

const MIN_COVERS_OPTIONS = ['Aucun', '2', '4', '6', '10']

const TIME_SLOTS = {
  'Petit déjeuner': ['07:00', '07:30', '08:00', '08:30', '09:00', '09:30', '10:00', '10:30', '11:00'],
  'Déjeuner': ['11:30', '12:00', '12:30', '13:00', '13:30', '14:00', '14:30'],
  'Happy Hour': ['17:00', '17:30', '18:00', '18:30', '19:00'],
}

const DAY_NAMES = ['L', 'M', 'M', 'J', 'V', 'S', 'D']
const MONTH_NAMES = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre']

function getPresetDates(key) {
  const now = new Date()
  const start = new Date(now.getFullYear(), now.getMonth(), now.getDate())
  let end = new Date(start)
  switch (key) {
    case 'today': break
    case 'tomorrow': start.setDate(start.getDate() + 1); end = new Date(start); break
    case '1week': end.setDate(end.getDate() + 7); break
    case '1month': end.setMonth(end.getMonth() + 1); break
    case '3months': end.setMonth(end.getMonth() + 3); break
    case '6months': end.setMonth(end.getMonth() + 6); break
    default: break
  }
  return { start, end }
}

function formatDateFr(d) {
  if (!d) return ''
  const date = d instanceof Date ? d : new Date(d)
  return date.toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit', year: 'numeric' })
}

function toDateStr(d) {
  if (!d) return ''
  const date = d instanceof Date ? d : new Date(d)
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`
}

function getDaysInMonth(year, month) {
  return new Date(year, month + 1, 0).getDate()
}

function getFirstDayOfMonth(year, month) {
  const d = new Date(year, month, 1).getDay()
  return d === 0 ? 6 : d - 1
}

function OfferModal({ offer, onSave, onClose }) {
  const [type, setType] = useState(offer?.type || 'pourcentage')
  const [value, setValue] = useState(offer?.value || 15)
  const [categories, setCategories] = useState(offer?.categories || [])
  const [selectedItems, setSelectedItems] = useState(offer?.selectedItems || [])
  const [expandedCats, setExpandedCats] = useState([])
  const [showSuggestions, setShowSuggestions] = useState(false)
  const [targetAudience, setTargetAudience] = useState(offer?.targetAudience || ['tous'])
  const [orderModes, setOrderModes] = useState(offer?.orderModes || ['reservation', 'livraison'])
  const [color, setColor] = useState(offer?.color || 'orange')
  const [periodPreset, setPeriodPreset] = useState(offer?.periodPreset || null)
  const [startDate, setStartDate] = useState(offer?.startDate ? new Date(offer.startDate) : null)
  const [endDate, setEndDate] = useState(offer?.endDate ? new Date(offer.endDate) : null)
  const [active, setActive] = useState(offer?.active ?? true)
  const [minOrder, setMinOrder] = useState(offer?.minOrder?.toString() || '')
  const [minOrderPreset, setMinOrderPreset] = useState('')
  const [minCovers, setMinCovers] = useState(offer?.minCovers || 'Aucun')
  const [showCalendar, setShowCalendar] = useState(false)
  const [calMonth, setCalMonth] = useState(new Date().getMonth())
  const [calYear, setCalYear] = useState(new Date().getFullYear())
  const [calSelecting, setCalSelecting] = useState('start')
  const [showTimeSlots, setShowTimeSlots] = useState(false)
  const [selectedSlots, setSelectedSlots] = useState(offer?.timeSlots || [])
  const [allTime, setAllTime] = useState(offer?.allTime ?? true)
  const [showMinOrderDropdown, setShowMinOrderDropdown] = useState(false)
  const [showMinCoversDropdown, setShowMinCoversDropdown] = useState(false)

  const isEdit = !!offer?.id

  const allCategories = categories.length === 0

  const handleCategoryToggle = useCallback((key) => {
    setCategories(prev => {
      if (prev.includes(key)) return prev.filter(c => c !== key)
      return [...prev, key]
    })
  }, [])

  const handleExpandCategory = useCallback((key) => {
    setExpandedCats(prev =>
      prev.includes(key) ? prev.filter(c => c !== key) : [...prev, key]
    )
  }, [])

  const handleItemToggle = useCallback((itemId) => {
    setSelectedItems(prev =>
      prev.includes(itemId) ? prev.filter(i => i !== itemId) : [...prev, itemId]
    )
  }, [])

  const handleSmartSuggestion = useCallback((suggestion) => {
    setCategories(suggestion.cats)
    setSelectedItems([])
    setShowSuggestions(false)
  }, [])

  const handleTargetToggle = useCallback((key) => {
    setTargetAudience(prev => {
      if (key === 'tous') return ['tous']
      const next = prev.filter(k => k !== 'tous')
      if (next.includes(key)) {
        const filtered = next.filter(k => k !== key)
        return filtered.length === 0 ? ['tous'] : filtered
      }
      return [...next, key]
    })
  }, [])

  const handleOrderModeToggle = useCallback((key) => {
    setOrderModes(prev =>
      prev.includes(key) ? prev.filter(k => k !== key) : [...prev, key]
    )
  }, [])

  const handlePeriodPreset = useCallback((key) => {
    setPeriodPreset(key)
    setAllTime(false)
    const { start, end } = getPresetDates(key)
    setStartDate(start)
    setEndDate(end)
  }, [])

  const handleCalendarDayClick = useCallback((day) => {
    const date = new Date(calYear, calMonth, day)
    if (calSelecting === 'start') {
      setStartDate(date)
      setEndDate(null)
      setCalSelecting('end')
    } else {
      if (date < startDate) {
        setStartDate(date)
        setEndDate(startDate)
      } else {
        setEndDate(date)
      }
      setCalSelecting('start')
    }
    setPeriodPreset(null)
    setAllTime(false)
  }, [calYear, calMonth, calSelecting, startDate])

  const handleSlotToggle = useCallback((slot) => {
    setSelectedSlots(prev =>
      prev.includes(slot) ? prev.filter(s => s !== slot) : [...prev, slot]
    )
  }, [])

  const handleSelectAllSlots = useCallback(() => {
    const all = Object.values(TIME_SLOTS).flat()
    setSelectedSlots(all)
  }, [])

  const handleClearAllSlots = useCallback(() => {
    setSelectedSlots([])
  }, [])

  const handleMinOrderPreset = useCallback((preset) => {
    if (preset.value === 'custom') {
      setMinOrderPreset('custom')
    } else {
      setMinOrder(preset.value)
      setMinOrderPreset(preset.value)
    }
    setShowMinOrderDropdown(false)
  }, [])

  const targetCount = useMemo(() => {
    if (targetAudience.includes('tous')) return 2400
    return targetAudience.reduce((sum, key) => {
      const opt = TARGETING_OPTIONS.find(t => t.key === key)
      return sum + (opt?.count || 0)
    }, 0)
  }, [targetAudience])

  const handleSave = () => {
    onSave({
      ...(offer || {}),
      type,
      value: Number(value),
      categories: categories.length === 0 ? [] : categories,
      selectedItems,
      targetAudience,
      orderModes,
      color,
      allTime: !startDate && !endDate && allTime,
      startDate: startDate ? toDateStr(startDate) : null,
      endDate: endDate ? toDateStr(endDate) : null,
      active,
      minOrder: minOrder ? Number(minOrder) : null,
      minCovers: minCovers !== 'Aucun' ? Number(minCovers) : null,
      timeSlots: selectedSlots,
      periodPreset,
    })
  }

  const values = type === 'pourcentage' ? PERCENT_VALUES : AMOUNT_VALUES
  const symbol = type === 'pourcentage' ? '%' : '€'
  const colorObj = COLORS.find(c => c.key === color) || COLORS[0]

  const catDisplay = useMemo(() => {
    if (categories.length === 0) return 'Toutes catégories'
    return categories.map(c => {
      const cat = CATEGORIES_DATA.find(cd => cd.key === c)
      return cat?.label || c
    }).join(', ')
  }, [categories])

  const selectedItemsCount = selectedItems.length

  const daysInMonth = getDaysInMonth(calYear, calMonth)
  const firstDay = getFirstDayOfMonth(calYear, calMonth)

  const calendarDays = useMemo(() => {
    const days = []
    for (let i = 0; i < firstDay; i++) days.push(null)
    for (let d = 1; d <= daysInMonth; d++) days.push(d)
    return days
  }, [daysInMonth, firstDay])

  const isInRange = useCallback((day) => {
    if (!day || !startDate || !endDate) return false
    const d = new Date(calYear, calMonth, day)
    return d > startDate && d < endDate
  }, [startDate, endDate, calYear, calMonth])

  const isStartDay = useCallback((day) => {
    if (!day || !startDate) return false
    const d = new Date(calYear, calMonth, day)
    return d.toDateString() === startDate.toDateString()
  }, [startDate, calYear, calMonth])

  const isEndDay = useCallback((day) => {
    if (!day || !endDate) return false
    const d = new Date(calYear, calMonth, day)
    return d.toDateString() === endDate.toDateString()
  }, [endDate, calYear, calMonth])

  return (
    <div className="offer-modal-overlay" onClick={onClose}>
      <div className="offer-modal-v2" onClick={e => e.stopPropagation()}>
        <div className="offer-modal-header">
          <Tag size={22} color="#FF9800" />
          <h2>{isEdit ? 'Modifier l\'offre' : 'Créer une offre promotionnelle'}</h2>
          <button className="offer-modal-close" onClick={onClose}>
            <X size={20} />
          </button>
        </div>

        <div className="offer-modal-body-v2">
          <div className="offer-col-left">
            <div className="offer-form-section">
              <label className="offer-form-label">TYPE DE RÉDUCTION</label>
              <div className="offer-type-cards">
                {REDUCTION_TYPES.map(rt => {
                  const Icon = rt.icon
                  return (
                    <button
                      key={rt.key}
                      className={`offer-type-card ${type === rt.key ? 'active' : ''}`}
                      onClick={() => setType(rt.key)}
                    >
                      <div className="offer-type-card-icon">
                        <Icon size={18} />
                      </div>
                      <div className="offer-type-card-text">
                        <span className="offer-type-card-label">{rt.label}</span>
                        <span className="offer-type-card-sub">{rt.sub}</span>
                      </div>
                    </button>
                  )
                })}
              </div>
            </div>

            {type !== 'gratuit' && (
              <div className="offer-form-section">
                <label className="offer-form-label">VALEUR DE LA RÉDUCTION</label>
                <div className="offer-value-pills">
                  {values.map(v => (
                    <button
                      key={v}
                      className={`offer-value-pill ${value === v ? 'active' : ''}`}
                      onClick={() => setValue(v)}
                    >
                      -{v}{symbol}
                    </button>
                  ))}
                </div>
              </div>
            )}

            <div className="offer-form-section">
              <label className="offer-form-label">PÉRIMÈTRE DE LA RÉDUCTION</label>
              <div className="offer-suggestions-wrap">
                <button
                  className="offer-suggestions-btn"
                  onClick={() => setShowSuggestions(!showSuggestions)}
                >
                  <span>Suggestions intelligentes</span>
                  <ChevronDown size={16} className={showSuggestions ? 'rotated' : ''} />
                </button>
                {showSuggestions && (
                  <div className="offer-suggestions-dropdown">
                    {SMART_SUGGESTIONS.map((s, i) => (
                      <button
                        key={i}
                        className="offer-suggestion-item"
                        onClick={() => handleSmartSuggestion(s)}
                      >
                        <span>{s.label}</span>
                        <span className="offer-suggestion-cats">
                          {s.cats.map(c => CATEGORIES_DATA.find(cd => cd.key === c)?.label).join(', ')}
                        </span>
                      </button>
                    ))}
                  </div>
                )}
              </div>

              <div className="offer-cat-pills">
                {CATEGORIES_DATA.map(cat => (
                  <button
                    key={cat.key}
                    className={`offer-cat-pill ${categories.includes(cat.key) ? 'active' : ''}`}
                    onClick={() => handleCategoryToggle(cat.key)}
                  >
                    {cat.label}
                  </button>
                ))}
              </div>

              <div className="offer-cat-expand-list">
                {CATEGORIES_DATA.filter(c => categories.includes(c.key) || allCategories).map(cat => (
                  <div key={cat.key} className="offer-cat-expand-group">
                    <button
                      className="offer-cat-expand-header"
                      onClick={() => handleExpandCategory(cat.key)}
                    >
                      {expandedCats.includes(cat.key) ? <ChevronDown size={14} /> : <ChevronRight size={14} />}
                      <span>{cat.label}</span>
                      <span className="offer-cat-expand-count">{cat.items.length} plats</span>
                    </button>
                    {expandedCats.includes(cat.key) && (
                      <div className="offer-cat-items">
                        {cat.items.map(item => (
                          <label key={item.id} className="offer-cat-item">
                            <input
                              type="checkbox"
                              checked={selectedItems.includes(item.id)}
                              onChange={() => handleItemToggle(item.id)}
                            />
                            <span className="offer-cat-item-name">{item.name}</span>
                            <span className="offer-cat-item-price">{item.price.toFixed(2)}€</span>
                          </label>
                        ))}
                      </div>
                    )}
                  </div>
                ))}
              </div>

              <div className="offer-selection-summary">
                <span className="offer-selection-title">Sélection actuelle</span>
                <span className="offer-selection-detail">
                  {allCategories ? 'Toutes catégories' : `${categories.length} catégorie(s)`}
                  {selectedItemsCount > 0 && ` · ${selectedItemsCount} plat(s) spécifique(s)`}
                </span>
              </div>
            </div>

            <div className="offer-form-section">
              <label className="offer-form-label">MIN. COMMANDE</label>
              <div className="offer-input-dropdown-wrap">
                <div className="offer-input-with-suffix">
                  <input
                    type="number"
                    value={minOrder}
                    onChange={e => { setMinOrder(e.target.value); setMinOrderPreset('custom') }}
                    placeholder="0"
                  />
                  <span className="offer-input-suffix">€</span>
                </div>
                <button
                  className="offer-dropdown-trigger"
                  onClick={() => setShowMinOrderDropdown(!showMinOrderDropdown)}
                >
                  <ChevronDown size={14} />
                </button>
                {showMinOrderDropdown && (
                  <div className="offer-mini-dropdown">
                    {MIN_ORDER_PRESETS.map((p, i) => (
                      <button key={i} className="offer-mini-dropdown-item" onClick={() => handleMinOrderPreset(p)}>
                        {p.label}
                      </button>
                    ))}
                  </div>
                )}
              </div>
            </div>

            <div className="offer-form-section">
              <label className="offer-form-label">MIN. COUVERTS (RÉSERVATION)</label>
              <div className="offer-input-dropdown-wrap">
                <div className="offer-covers-display" onClick={() => setShowMinCoversDropdown(!showMinCoversDropdown)}>
                  <span>{minCovers}</span>
                  <ChevronDown size={14} />
                </div>
                {showMinCoversDropdown && (
                  <div className="offer-mini-dropdown">
                    {MIN_COVERS_OPTIONS.map((o, i) => (
                      <button
                        key={i}
                        className={`offer-mini-dropdown-item ${minCovers === o ? 'active' : ''}`}
                        onClick={() => { setMinCovers(o); setShowMinCoversDropdown(false) }}
                      >
                        {o}
                      </button>
                    ))}
                  </div>
                )}
              </div>
            </div>

            <div className="offer-form-section">
              <label className="offer-form-label">TYPOLOGIE DE CLIENTS (MULTICHOIX)</label>
              <div className="offer-target-list">
                {TARGETING_OPTIONS.map(t => (
                  <label
                    key={t.key}
                    className={`offer-target-item ${targetAudience.includes(t.key) ? 'active' : ''}`}
                  >
                    <input
                      type="checkbox"
                      checked={targetAudience.includes(t.key)}
                      onChange={() => handleTargetToggle(t.key)}
                    />
                    <span className="offer-target-emoji">{t.emoji}</span>
                    <span className="offer-target-label">{t.label}</span>
                    <span className="offer-target-count">({t.count} pers.)</span>
                  </label>
                ))}
              </div>
              <div className="offer-target-total">
                Total : <strong>{targetCount} clients ciblés</strong>
              </div>
            </div>

            <div className="offer-form-section">
              <label className="offer-form-label">MODES DE COMMANDE</label>
              <div className="offer-order-modes">
                {ORDER_MODES.map(m => (
                  <label
                    key={m.key}
                    className={`offer-order-mode ${orderModes.includes(m.key) ? 'active' : ''}`}
                  >
                    <input
                      type="checkbox"
                      checked={orderModes.includes(m.key)}
                      onChange={() => handleOrderModeToggle(m.key)}
                    />
                    <span className="offer-order-mode-emoji">{m.emoji}</span>
                    <span>{m.label}</span>
                  </label>
                ))}
              </div>
            </div>
          </div>

          <div className="offer-col-center">
            <label className="offer-form-label preview-label">PREVIEW LIVE</label>
            <p className="preview-hint">Visualisez votre promotion en temps réel</p>

            <div className="offer-preview-card-v2" style={{ background: colorObj.gradient }}>
              <div className="preview-badge-v2">
                {type === 'gratuit' ? '1 acheté\n= 1 offert' : `-${value}${symbol}`}
              </div>
              <div className="preview-categories-v2">{catDisplay}</div>
              <div className="preview-conditions">
                {minOrder && <span>Min. {minOrder}€</span>}
                {minCovers !== 'Aucun' && <span>Min. {minCovers} couverts</span>}
              </div>
              {endDate && (
                <div className="preview-end-date">
                  Jusqu'au {formatDateFr(endDate)}
                </div>
              )}
              <div className="preview-status-badge-wrap">
                <div className={`preview-status-badge ${active ? 'on' : 'off'}`}>
                  {active ? 'Active' : 'Inactive'}
                </div>
              </div>
            </div>

            <div className="offer-kpi-row">
              <div className="offer-kpi-card">
                <Users size={16} />
                <div className="offer-kpi-value">~{targetCount}</div>
                <div className="offer-kpi-label">Clients ciblés</div>
              </div>
              <div className="offer-kpi-card">
                <TrendingUp size={16} />
                <div className="offer-kpi-value">+30%</div>
                <div className="offer-kpi-label">Impact estimé</div>
              </div>
              <div className="offer-kpi-card">
                <Target size={16} />
                <div className="offer-kpi-value">x2.3</div>
                <div className="offer-kpi-label">ROI prévu</div>
              </div>
            </div>
          </div>

          <div className="offer-col-right">
            <div className="offer-form-section">
              <label className="offer-form-label">COULEUR</label>
              <div className="offer-colors-grid">
                {COLORS.map(c => (
                  <button
                    key={c.key}
                    className={`offer-color-square ${color === c.key ? 'active' : ''}`}
                    style={{ background: c.gradient }}
                    onClick={() => setColor(c.key)}
                  >
                    {color === c.key && <Check size={16} color="white" />}
                  </button>
                ))}
              </div>
            </div>

            <div className="offer-form-section">
              <label className="offer-form-label">PÉRIODE DE VALIDITÉ</label>
              <div className="offer-period-grid">
                {PERIOD_PRESETS.map(p => (
                  <button
                    key={p.key}
                    className={`offer-period-btn ${periodPreset === p.key ? 'active' : ''}`}
                    onClick={() => handlePeriodPreset(p.key)}
                  >
                    {p.label}
                  </button>
                ))}
              </div>
              <button
                className="offer-date-range-btn"
                onClick={() => setShowCalendar(true)}
              >
                <Calendar size={14} />
                <span>
                  {startDate && endDate
                    ? `Du ${formatDateFr(startDate)} au ${formatDateFr(endDate)}`
                    : 'Du XX/XX/XXXX au XX/XX/XXXX'}
                </span>
              </button>

              <div className="offer-alltime-row">
                <button
                  className={`offer-alltime-btn ${allTime && !startDate ? 'active' : ''}`}
                  onClick={() => { setAllTime(true); setStartDate(null); setEndDate(null); setPeriodPreset(null) }}
                >
                  <Clock size={14} />
                  <span>Tout le temps par défaut</span>
                </button>
              </div>
            </div>

            <div className="offer-form-section">
              <button
                className="offer-timeslot-trigger"
                onClick={() => setShowTimeSlots(true)}
              >
                <Clock size={16} />
                <span>Tranches horaires</span>
                {selectedSlots.length > 0 && (
                  <span className="offer-timeslot-badge">{selectedSlots.length}</span>
                )}
              </button>
            </div>

            <div className="offer-form-section">
              <label className="offer-form-label">STATUT DE L'OFFRE</label>
              <div className={`offer-status-card ${active ? 'on' : 'off'}`}>
                <div className="offer-status-card-top">
                  <CheckCircle size={18} />
                  <span>Offre {active ? 'active' : 'inactive'}</span>
                  <button
                    className={`offer-toggle ${active ? 'on' : 'off'}`}
                    onClick={() => setActive(a => !a)}
                  >
                    <span className="offer-toggle-thumb" />
                  </button>
                </div>
                <span className="offer-status-card-sub">
                  {active ? 'Visible par vos clients' : 'Non visible par vos clients'}
                </span>
              </div>
            </div>

            <div className="offer-form-section">
              <label className="offer-form-label">DEV NOTES</label>
              <div className="offer-dev-notes">
                <ul>
                  <li>Vérifier les marges par catégorie</li>
                  <li>Tester l'impact sur le panier moyen</li>
                  <li>Suivre le taux de conversion</li>
                </ul>
              </div>
            </div>
          </div>
        </div>

        <div className="offer-modal-footer">
          <button className="offer-footer-cancel" onClick={onClose}>
            Annuler
          </button>
          <button className="offer-footer-save" onClick={handleSave}>
            <Check size={16} />
            <span>Enregistrer les modifications</span>
          </button>
        </div>

        {showCalendar && (
          <div className="offer-popup-overlay" onClick={() => setShowCalendar(false)}>
            <div className="offer-calendar-popup" onClick={e => e.stopPropagation()}>
              <div className="offer-calendar-header">
                <h3>Sélectionner une période</h3>
                <button className="offer-popup-close" onClick={() => setShowCalendar(false)}>
                  <X size={16} />
                </button>
              </div>
              <div className="offer-calendar-dates-bar">
                <div className={`offer-calendar-date-box ${calSelecting === 'start' ? 'selecting' : ''}`}>
                  <span className="offer-calendar-date-label">Début</span>
                  <span className="offer-calendar-date-val">
                    {startDate ? formatDateFr(startDate) : '--/--/----'}
                  </span>
                </div>
                <div className="offer-calendar-date-sep">→</div>
                <div className={`offer-calendar-date-box ${calSelecting === 'end' ? 'selecting' : ''}`}>
                  <span className="offer-calendar-date-label">Fin</span>
                  <span className="offer-calendar-date-val">
                    {endDate ? formatDateFr(endDate) : '--/--/----'}
                  </span>
                </div>
              </div>
              <div className="offer-calendar-nav">
                <button onClick={() => {
                  if (calMonth === 0) { setCalMonth(11); setCalYear(y => y - 1) }
                  else setCalMonth(m => m - 1)
                }}>‹</button>
                <span>{MONTH_NAMES[calMonth]} {calYear}</span>
                <button onClick={() => {
                  if (calMonth === 11) { setCalMonth(0); setCalYear(y => y + 1) }
                  else setCalMonth(m => m + 1)
                }}>›</button>
              </div>
              <div className="offer-calendar-grid">
                {DAY_NAMES.map((d, i) => (
                  <div key={i} className="offer-calendar-day-name">{d}</div>
                ))}
                {calendarDays.map((day, i) => (
                  <button
                    key={i}
                    className={`offer-calendar-day ${!day ? 'empty' : ''} ${isStartDay(day) ? 'start' : ''} ${isEndDay(day) ? 'end' : ''} ${isInRange(day) ? 'in-range' : ''}`}
                    onClick={() => day && handleCalendarDayClick(day)}
                    disabled={!day}
                  >
                    {day || ''}
                  </button>
                ))}
              </div>
              <div className="offer-calendar-footer">
                <button className="offer-popup-cancel" onClick={() => setShowCalendar(false)}>Annuler</button>
                <button className="offer-popup-confirm" onClick={() => setShowCalendar(false)}>
                  Valider
                </button>
              </div>
            </div>
          </div>
        )}

        {showTimeSlots && (
          <div className="offer-popup-overlay" onClick={() => setShowTimeSlots(false)}>
            <div className="offer-timeslot-popup" onClick={e => e.stopPropagation()}>
              <div className="offer-timeslot-header">
                <h3>Tranches horaires</h3>
                <button className="offer-popup-close" onClick={() => setShowTimeSlots(false)}>
                  <X size={16} />
                </button>
              </div>
              <div className="offer-timeslot-actions">
                <button className="offer-timeslot-action" onClick={handleSelectAllSlots}>Tout sélectionner</button>
                <button className="offer-timeslot-action" onClick={handleClearAllSlots}>Tout effacer</button>
                <span className="offer-timeslot-counter">{selectedSlots.length} créneau(x) sélectionné(s)</span>
              </div>
              <div className="offer-timeslot-groups">
                {Object.entries(TIME_SLOTS).map(([group, slots]) => (
                  <div key={group} className="offer-timeslot-group">
                    <h4>{group}</h4>
                    <div className="offer-timeslot-pills">
                      {slots.map(slot => (
                        <button
                          key={slot}
                          className={`offer-timeslot-pill ${selectedSlots.includes(slot) ? 'active' : ''}`}
                          onClick={() => handleSlotToggle(slot)}
                        >
                          {slot}
                        </button>
                      ))}
                    </div>
                  </div>
                ))}
              </div>
              <div className="offer-timeslot-footer">
                <button className="offer-popup-cancel" onClick={() => setShowTimeSlots(false)}>Annuler</button>
                <button className="offer-popup-confirm" onClick={() => setShowTimeSlots(false)}>
                  Valider ({selectedSlots.length})
                </button>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}

export default OfferModal
