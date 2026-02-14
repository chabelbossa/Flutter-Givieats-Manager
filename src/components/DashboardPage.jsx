import React, { useState, useMemo, useRef, useEffect } from 'react'
import {
  ShoppingCart, Clock, Euro, TrendingUp, Star, XCircle,
  Truck, ShoppingBag, CalendarDays, Coffee, Sun, Moon,
  ChevronDown, ChevronLeft, ChevronRight, Package,
  ArrowUpRight, ArrowDownRight, Wine, Award, QrCode,
  UtensilsCrossed, CakeSlice, GlassWater, Salad
} from 'lucide-react'
import { computeStatsFromOrders, formatDuration, formatCurrency } from '../services/dashboardService'
import './DashboardPage.css'

const TYPE_FILTERS = [
  { key: 'all', label: 'Tous les types', icon: Package },
  { key: 'livraison', label: 'Livraison', icon: Truck },
  { key: 'emporter', label: 'À emporter', icon: ShoppingBag },
  { key: 'reservation', label: 'Réservation', icon: CalendarDays },
  { key: 'sur_place', label: 'Commande table', icon: QrCode },
]

const SERVICE_FILTERS = [
  { key: 'all', label: 'Tous les services', icon: Clock },
  { key: 'petit_dejeuner', label: 'Petit déjeuner', icon: Coffee, time: '9h - 11h' },
  { key: 'dejeuner', label: 'Déjeuner', icon: Sun, time: '11h - 16h' },
  { key: 'happy_hour', label: 'Happy Hour', icon: Wine, time: '16h - 18h' },
  { key: 'diner', label: 'Dîner', icon: Moon, time: '18h - 23h' },
]

const MONTHS_FR = [
  'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
  'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
]

const MONTHS_SHORT = [
  'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun',
  'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
]

const PERIOD_PRESETS = [
  { key: 'today', label: "Aujourd'hui" },
  { key: 'yesterday', label: 'Hier' },
  { key: 'week', label: 'Cette semaine' },
  { key: 'month', label: 'Ce mois' },
  { key: 'last_month', label: 'Mois dernier' },
  { key: 'custom', label: 'Période personnalisée' },
  { key: 'all', label: 'Toute la période' },
]

function getDateRange(preset, customRange) {
  const now = new Date()
  const today = now.toISOString().split('T')[0]

  switch (preset) {
    case 'today':
      return { dateFrom: today, dateTo: today }
    case 'yesterday': {
      const y = new Date(now)
      y.setDate(y.getDate() - 1)
      const yd = y.toISOString().split('T')[0]
      return { dateFrom: yd, dateTo: yd }
    }
    case 'week': {
      const d = now.getDay()
      const diff = d === 0 ? 6 : d - 1
      const monday = new Date(now)
      monday.setDate(now.getDate() - diff)
      return { dateFrom: monday.toISOString().split('T')[0], dateTo: today }
    }
    case 'month': {
      const first = new Date(now.getFullYear(), now.getMonth(), 1)
      return { dateFrom: first.toISOString().split('T')[0], dateTo: today }
    }
    case 'last_month': {
      const first = new Date(now.getFullYear(), now.getMonth() - 1, 1)
      const last = new Date(now.getFullYear(), now.getMonth(), 0)
      return { dateFrom: first.toISOString().split('T')[0], dateTo: last.toISOString().split('T')[0] }
    }
    case 'custom': {
      if (customRange) {
        return { dateFrom: customRange.dateFrom, dateTo: customRange.dateTo }
      }
      return { dateFrom: null, dateTo: null }
    }
    default:
      return { dateFrom: null, dateTo: null }
  }
}

function DropdownFilter({ value, onChange, options }) {
  const [open, setOpen] = useState(false)
  const selected = options.find(o => o.key === value) || options[0]
  const Icon = selected.icon

  return (
    <div className="dash-dropdown" onClick={() => setOpen(!open)}>
      <div className="dash-dropdown-btn">
        {Icon && <Icon size={16} />}
        <span>{selected.label}</span>
        <ChevronDown size={14} />
      </div>
      {open && (
        <>
          <div className="dash-dropdown-backdrop" onClick={(e) => { e.stopPropagation(); setOpen(false) }} />
          <div className="dash-dropdown-menu">
            {options.map(opt => {
              const OptIcon = opt.icon
              return (
                <button
                  key={opt.key}
                  className={`dash-dropdown-item ${value === opt.key ? 'active' : ''}`}
                  onClick={(e) => { e.stopPropagation(); onChange(opt.key); setOpen(false) }}
                >
                  {OptIcon && <OptIcon size={16} />}
                  <span>{opt.label}</span>
                  {opt.time && <span className="dash-dropdown-time">{opt.time}</span>}
                </button>
              )
            })}
          </div>
        </>
      )}
    </div>
  )
}

function MonthYearPicker({ dateFrom, dateTo, onChange, onClose }) {
  const now = new Date()
  const [viewYear, setViewYear] = useState(now.getFullYear())
  const [selFrom, setSelFrom] = useState(() => {
    if (dateFrom) {
      const d = new Date(dateFrom)
      return { year: d.getFullYear(), month: d.getMonth() }
    }
    return { year: now.getFullYear(), month: now.getMonth() }
  })
  const [selTo, setSelTo] = useState(() => {
    if (dateTo) {
      const d = new Date(dateTo)
      return { year: d.getFullYear(), month: d.getMonth() }
    }
    return { year: now.getFullYear(), month: now.getMonth() }
  })
  const [selectingEnd, setSelectingEnd] = useState(false)

  const handleMonthClick = (month) => {
    if (!selectingEnd) {
      setSelFrom({ year: viewYear, month })
      setSelTo({ year: viewYear, month })
      setSelectingEnd(true)
    } else {
      const from = selFrom
      const to = { year: viewYear, month }
      if (to.year < from.year || (to.year === from.year && to.month < from.month)) {
        setSelFrom(to)
        setSelTo(from)
      } else {
        setSelTo(to)
      }
      setSelectingEnd(false)
    }
  }

  const isInRange = (month) => {
    const val = viewYear * 12 + month
    const fromVal = selFrom.year * 12 + selFrom.month
    const toVal = selTo.year * 12 + selTo.month
    return val >= fromVal && val <= toVal
  }

  const isStart = (month) => viewYear === selFrom.year && month === selFrom.month
  const isEnd = (month) => viewYear === selTo.year && month === selTo.month

  const handleApply = () => {
    const from = new Date(selFrom.year, selFrom.month, 1)
    const to = new Date(selTo.year, selTo.month + 1, 0)
    onChange({
      dateFrom: from.toISOString().split('T')[0],
      dateTo: to.toISOString().split('T')[0],
    })
    onClose()
  }

  const fromLabel = `${MONTHS_SHORT[selFrom.month]} ${selFrom.year}`
  const toLabel = `${MONTHS_SHORT[selTo.month]} ${selTo.year}`

  return (
    <div className="month-picker-overlay" onClick={onClose}>
      <div className="month-picker" onClick={e => e.stopPropagation()}>
        <div className="month-picker-header">
          <button className="mp-nav-btn" onClick={() => setViewYear(y => y - 1)}>
            <ChevronLeft size={18} />
          </button>
          <span className="mp-year">{viewYear}</span>
          <button className="mp-nav-btn" onClick={() => setViewYear(y => y + 1)}>
            <ChevronRight size={18} />
          </button>
        </div>
        <div className="mp-range-label">
          {fromLabel} → {toLabel}
        </div>
        <div className="month-picker-grid">
          {MONTHS_SHORT.map((m, idx) => (
            <button
              key={idx}
              className={`mp-month ${isInRange(idx) ? 'in-range' : ''} ${isStart(idx) ? 'start' : ''} ${isEnd(idx) ? 'end' : ''}`}
              onClick={() => handleMonthClick(idx)}
            >
              {m}
            </button>
          ))}
        </div>
        <div className="mp-actions">
          <button className="mp-cancel" onClick={onClose}>Annuler</button>
          <button className="mp-apply" onClick={handleApply}>Appliquer</button>
        </div>
      </div>
    </div>
  )
}

function KpiCard({ icon: Icon, label, value, subtitle, color, trend }) {
  return (
    <div className="kpi-card">
      <div className="kpi-icon-wrap" style={{ background: `${color}15` }}>
        <Icon size={22} style={{ color }} />
      </div>
      <div className="kpi-content">
        <span className="kpi-label">{label}</span>
        <div className="kpi-value-row">
          <span className="kpi-value">{value}</span>
          {trend !== undefined && trend !== null && (
            <span className={`kpi-trend ${trend >= 0 ? 'up' : 'down'}`}>
              {trend >= 0 ? <ArrowUpRight size={14} /> : <ArrowDownRight size={14} />}
              {Math.abs(trend)}%
            </span>
          )}
        </div>
        {subtitle && <span className="kpi-subtitle">{subtitle}</span>}
      </div>
    </div>
  )
}

function ServiceBreakdown({ byService }) {
  const total = Object.values(byService).reduce((s, v) => s + v, 0) || 1
  const items = [
    { key: 'petit_dejeuner', label: 'Petit déj.', icon: Coffee, color: '#FFB74D' },
    { key: 'dejeuner', label: 'Déjeuner', icon: Sun, color: '#FF9800' },
    { key: 'happy_hour', label: 'Happy Hour', icon: Wine, color: '#AB47BC' },
    { key: 'diner', label: 'Dîner', icon: Moon, color: '#5C6BC0' },
  ]

  return (
    <div className="dash-breakdown">
      <h3 className="dash-section-title">Répartition par service</h3>
      <div className="breakdown-bars">
        {items.map(item => {
          const count = byService[item.key] || 0
          const pct = Math.round((count / total) * 100)
          return (
            <div className="breakdown-item" key={item.key}>
              <div className="breakdown-header">
                <div className="breakdown-label">
                  <item.icon size={16} style={{ color: item.color }} />
                  <span>{item.label}</span>
                </div>
                <span className="breakdown-count">{count}</span>
              </div>
              <div className="breakdown-bar-bg">
                <div
                  className="breakdown-bar-fill"
                  style={{ width: `${pct}%`, background: item.color }}
                />
              </div>
            </div>
          )
        })}
      </div>
    </div>
  )
}

function TypeBreakdown({ byType }) {
  const total = Object.values(byType).reduce((s, v) => s + v, 0) || 1
  const items = [
    { key: 'livraison', label: 'Livraison', icon: Truck, color: '#FF9800' },
    { key: 'emporter', label: 'À emporter', icon: ShoppingBag, color: '#66BB6A' },
    { key: 'reservation', label: 'Réservation', icon: CalendarDays, color: '#700CBF' },
    { key: 'sur_place', label: 'Commande table', icon: QrCode, color: '#5C6BC0' },
  ]

  return (
    <div className="dash-breakdown">
      <h3 className="dash-section-title">Répartition par type</h3>
      <div className="breakdown-donut-container">
        <svg className="breakdown-donut" viewBox="0 0 100 100">
          {(() => {
            let offset = 0
            return items.map(item => {
              const count = byType[item.key] || 0
              const pct = (count / total) * 100
              const circumference = 2 * Math.PI * 40
              const strokeDasharray = `${(pct / 100) * circumference} ${circumference}`
              const strokeDashoffset = -(offset / 100) * circumference
              offset += pct
              return (
                <circle
                  key={item.key}
                  cx="50" cy="50" r="40"
                  fill="none"
                  stroke={item.color}
                  strokeWidth="12"
                  strokeDasharray={strokeDasharray}
                  strokeDashoffset={strokeDashoffset}
                  transform="rotate(-90 50 50)"
                  style={{ transition: 'all 0.5s ease' }}
                />
              )
            })
          })()}
        </svg>
        <div className="breakdown-legend">
          {items.map(item => {
            const count = byType[item.key] || 0
            const pct = Math.round((count / total) * 100)
            return (
              <div className="legend-item" key={item.key}>
                <span className="legend-dot" style={{ background: item.color }} />
                <span className="legend-label">{item.label}</span>
                <span className="legend-value">{count} ({pct}%)</span>
              </div>
            )
          })}
        </div>
      </div>
    </div>
  )
}

function TopMenuSection({ topMenuItems }) {
  const categories = [
    { key: 'entree', label: 'ENTRÉES STARS', icon: Salad, color: '#66BB6A' },
    { key: 'plat', label: 'PLATS FAVORIS', icon: UtensilsCrossed, color: '#FF9800' },
    { key: 'dessert', label: 'DESSERTS', icon: CakeSlice, color: '#EF5350' },
    { key: 'boisson', label: 'BOISSONS', icon: GlassWater, color: '#5C6BC0' },
  ]

  return (
    <div className="top-menu-section">
      <h3 className="dash-section-title">Performances du menu</h3>
      <div className="top-menu-grid">
        {categories.map(cat => {
          const items = topMenuItems[cat.key] || []
          return (
            <div className="top-menu-card" key={cat.key}>
              <div className="top-menu-card-header">
                <Award size={16} style={{ color: cat.color }} />
                <span className="top-menu-card-title">{cat.label}</span>
              </div>
              <div className="top-menu-list">
                {items.length === 0 && (
                  <div className="top-menu-empty">Aucune donnée</div>
                )}
                {items.map((item, idx) => (
                  <div className="top-menu-item" key={idx}>
                    <span className={`top-menu-rank ${idx === 0 ? 'gold' : ''}`}>{idx + 1}</span>
                    <span className="top-menu-name">{item.name}</span>
                    <span className="top-menu-count">{item.count}</span>
                  </div>
                ))}
              </div>
            </div>
          )
        })}
      </div>
    </div>
  )
}

function RecentOrdersTable({ orders }) {
  const recent = orders.slice(0, 8)

  return (
    <div className="dash-recent">
      <h3 className="dash-section-title">Commandes récentes</h3>
      <div className="dash-table-wrap">
        <table className="dash-table">
          <thead>
            <tr>
              <th>N°</th>
              <th>Client</th>
              <th>Type</th>
              <th>Date</th>
              <th>Montant</th>
              <th>Statut</th>
            </tr>
          </thead>
          <tbody>
            {recent.map(o => {
              const etat = (o.etat || '').toLowerCase()
              let statusClass = 'status-default'
              if (etat.includes('annul')) statusClass = 'status-cancelled'
              else if (etat.includes('livr') || etat.includes('termin') || etat.includes('archiv')) statusClass = 'status-completed'
              else if (etat.includes('accept') || etat.includes('prépar')) statusClass = 'status-active'
              else if (etat.includes('nouvelle') || etat.includes('attente')) statusClass = 'status-pending'

              const t = (o.type || '').toLowerCase()
              let typeClass = 'livr'
              if (t.includes('emporter')) typeClass = 'emp'
              else if (t.includes('réservation') || t.includes('reservation')) typeClass = 'res'
              if (o.qrCode) typeClass = 'qr'

              return (
                <tr key={o.id}>
                  <td className="dash-table-id">{o.numeroCommande || o.id}</td>
                  <td>{o.client}</td>
                  <td>
                    <span className={`dash-type-badge ${typeClass}`}>
                      {o.qrCode ? 'Table QR' : o.type}
                    </span>
                  </td>
                  <td>{o.dateService?.split(' ')[0] || o.date}</td>
                  <td className="dash-table-price">{formatCurrency(parseFloat(o.prix) || 0)}</td>
                  <td><span className={`dash-status-badge ${statusClass}`}>{o.etat}</span></td>
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>
    </div>
  )
}

function DashboardPage({ orders, currentUser }) {
  const [period, setPeriod] = useState('all')
  const [typeFilter, setTypeFilter] = useState('all')
  const [serviceFilter, setServiceFilter] = useState('all')
  const [showMonthPicker, setShowMonthPicker] = useState(false)
  const [customRange, setCustomRange] = useState(null)

  const handlePeriodChange = (key) => {
    setPeriod(key)
    if (key === 'custom') {
      setShowMonthPicker(true)
    }
  }

  const handleCustomRange = (range) => {
    setCustomRange(range)
    setPeriod('custom')
  }

  const filters = useMemo(() => {
    const range = getDateRange(period, customRange)
    return {
      type: typeFilter,
      service: serviceFilter,
      dateFrom: range.dateFrom,
      dateTo: range.dateTo,
    }
  }, [period, typeFilter, serviceFilter, customRange])

  const stats = useMemo(() => computeStatsFromOrders(orders, filters), [orders, filters])

  const getPeriodLabel = () => {
    if (period === 'custom' && customRange) {
      const from = new Date(customRange.dateFrom)
      const to = new Date(customRange.dateTo)
      return `${MONTHS_SHORT[from.getMonth()]} ${from.getFullYear()} → ${MONTHS_SHORT[to.getMonth()]} ${to.getFullYear()}`
    }
    return PERIOD_PRESETS.find(p => p.key === period)?.label || 'Toute la période'
  }

  return (
    <div className="dashboard-page dashboard-fullscreen">
      {currentUser && currentUser.prenom && (
        <div className="dash-greeting">
          <h1 className="dash-greeting-text">Bonjour, {currentUser.prenom}</h1>
          <p className="dash-greeting-sub">Voici un aperçu de votre activité</p>
        </div>
      )}
      <div className="dash-header">
        <div className="dash-header-left">
          <h1 className="dash-title">Revenus Fidélité</h1>
          <span className="dash-subtitle">{getPeriodLabel()} · {stats.totalOrders} commandes</span>
        </div>
        <div className="dash-header-filters">
          <DropdownFilter value={period} onChange={handlePeriodChange} options={PERIOD_PRESETS} />
          <DropdownFilter value={typeFilter} onChange={setTypeFilter} options={TYPE_FILTERS} />
          <DropdownFilter value={serviceFilter} onChange={setServiceFilter} options={SERVICE_FILTERS} />
        </div>
      </div>

      <div className="dash-scroll-area">
        <div className="kpi-grid">
          <KpiCard
            icon={ShoppingCart}
            label="Commandes"
            value={stats.totalOrders}
            subtitle={`${stats.completedCount} terminées`}
            color="#FF9800"
          />
          <KpiCard
            icon={Clock}
            label="Temps moyen"
            value={formatDuration(stats.avgPrepTimeMin)}
            subtitle="délai moyen"
            color="#5C6BC0"
          />
          <KpiCard
            icon={Euro}
            label="Chiffre d'affaires"
            value={formatCurrency(stats.totalRevenue)}
            subtitle={`${stats.filteredOrders.filter(o => parseFloat(o.prix) > 0).length} commandes payées`}
            color="#66BB6A"
          />
          <KpiCard
            icon={TrendingUp}
            label="Panier moyen"
            value={formatCurrency(stats.avgOrderValue)}
            subtitle="par commande"
            color="#FF9800"
          />
          <KpiCard
            icon={Star}
            label="Note moyenne"
            value={stats.avgRating !== null ? `${stats.avgRating.toFixed(1)} ★` : '— ★'}
            subtitle={stats.avgRating !== null ? `${stats.filteredOrders.filter(o => o.rating).length} avis` : 'aucun avis'}
            color="#FFB74D"
          />
          <KpiCard
            icon={XCircle}
            label="Annulées"
            value={stats.cancelledCount}
            subtitle={`${stats.refusedCount} refusées`}
            color="#EF5350"
          />
        </div>

        <div className="dash-charts-row">
          <TypeBreakdown byType={stats.byType} />
          <ServiceBreakdown byService={stats.byService} />
        </div>

        <TopMenuSection topMenuItems={stats.topMenuItems} />

        <RecentOrdersTable orders={stats.filteredOrders} />
      </div>

      {showMonthPicker && (
        <MonthYearPicker
          dateFrom={customRange?.dateFrom}
          dateTo={customRange?.dateTo}
          onChange={handleCustomRange}
          onClose={() => setShowMonthPicker(false)}
        />
      )}
    </div>
  )
}

export default DashboardPage
