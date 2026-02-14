import React, { useState, useRef, useEffect } from 'react'
import { Truck, ShoppingBag, CalendarDays, Search, Download, ChevronDown, LayoutGrid } from 'lucide-react'
import { upcomingSubStatusOptions, pendingSubStatusOptions, serviceSubStatusOptions, completedSubStatusOptions, dateOptions, shortDateOptions, timeOptions } from '../data/orders'
import './OrderTypeTabs.css'

const typeOptions = [
  { key: 'livraison', label: 'Livraison', icon: Truck },
  { key: 'emporter', label: 'A emporter', icon: ShoppingBag },
  { key: 'reservation', label: 'Réservation', icon: CalendarDays },
]

const CUSTOM_TIME_SLOTS = {
  'PETIT DÉJEUNER': ['09:00', '09:30', '10:00', '10:30'],
  'DÉJEUNER': ['11:00', '11:30', '12:00', '12:30', '13:00', '13:30', '14:00', '14:30', '15:00', '15:30'],
  'HAPPY HOUR': ['16:00', '16:30', '17:00', '17:30'],
  'DÎNER': ['18:00', '18:30', '19:00', '19:30', '20:00', '20:30', '21:00', '21:30'],
}

function FilterDropdown({ value, onChange, options, label, onCustomAction, customLabel }) {
  const [open, setOpen] = useState(false)
  const ref = useRef(null)

  useEffect(() => {
    function handleClick(e) {
      if (ref.current && !ref.current.contains(e.target)) setOpen(false)
    }
    document.addEventListener('mousedown', handleClick)
    return () => document.removeEventListener('mousedown', handleClick)
  }, [])

  const selected = options.find(o => o.key === value)
  const displayLabel = customLabel || selected?.label || label

  return (
    <div className="filter-dropdown" ref={ref}>
      <button className="filter-dropdown-btn" onClick={() => setOpen(!open)}>
        <span>{displayLabel}</span>
        <ChevronDown size={14} />
      </button>
      {open && (
        <div className="filter-dropdown-menu">
          {options.map(opt => (
            <button
              key={opt.key}
              className={`filter-dropdown-item ${value === opt.key ? 'active' : ''}`}
              onClick={() => {
                if (opt.key === 'custom' && onCustomAction) {
                  onCustomAction()
                  setOpen(false)
                } else {
                  onChange(opt.key)
                  setOpen(false)
                }
              }}
            >
              <span>{opt.label}</span>
              {opt.count !== undefined && (
                <span className="filter-item-count">{opt.count}</span>
              )}
            </button>
          ))}
        </div>
      )}
    </div>
  )
}

function CustomDatePicker({ value, onChange, onClose }) {
  const today = new Date()
  today.setHours(0, 0, 0, 0)

  const parsedValue = value ? new Date(value) : null
  const initMonth = parsedValue ? parsedValue.getMonth() : today.getMonth()
  const initYear = parsedValue ? parsedValue.getFullYear() : today.getFullYear()

  const [viewMonth, setViewMonth] = useState(initMonth)
  const [viewYear, setViewYear] = useState(initYear)
  const [rangeStart, setRangeStart] = useState(parsedValue)
  const [rangeEnd, setRangeEnd] = useState(null)
  const [selecting, setSelecting] = useState(false)

  useEffect(() => {
    if (value && value.includes('|')) {
      const [s, e] = value.split('|')
      setRangeStart(new Date(s))
      setRangeEnd(new Date(e))
    } else if (value) {
      setRangeStart(new Date(value))
      setRangeEnd(null)
    }
  }, [])

  const DAYS_FR = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim']
  const MONTHS_FR = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre']

  const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate()
  const firstDayOfWeek = (new Date(viewYear, viewMonth, 1).getDay() + 6) % 7

  const prevMonth = () => {
    if (viewMonth === 0) { setViewMonth(11); setViewYear(viewYear - 1) }
    else setViewMonth(viewMonth - 1)
  }
  const nextMonth = () => {
    if (viewMonth === 11) { setViewMonth(0); setViewYear(viewYear + 1) }
    else setViewMonth(viewMonth + 1)
  }

  const isSameDay = (a, b) => a && b && a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate()

  const isInRange = (day) => {
    if (!rangeStart || !rangeEnd) return false
    const d = new Date(viewYear, viewMonth, day)
    const s = rangeStart < rangeEnd ? rangeStart : rangeEnd
    const e = rangeStart < rangeEnd ? rangeEnd : rangeStart
    return d > s && d < e
  }

  const isRangeEdge = (day) => {
    const d = new Date(viewYear, viewMonth, day)
    return isSameDay(d, rangeStart) || isSameDay(d, rangeEnd)
  }

  const handleDayClick = (day) => {
    const d = new Date(viewYear, viewMonth, day)
    d.setHours(0, 0, 0, 0)
    if (!selecting) {
      setRangeStart(d)
      setRangeEnd(null)
      setSelecting(true)
    } else {
      if (isSameDay(d, rangeStart)) {
        setRangeEnd(null)
        setSelecting(false)
      } else {
        setRangeEnd(d)
        setSelecting(false)
      }
    }
  }

  const isPast = (day) => {
    const d = new Date(viewYear, viewMonth, day)
    return d < today
  }

  const handleConfirm = () => {
    if (rangeStart && rangeEnd) {
      const s = rangeStart < rangeEnd ? rangeStart : rangeEnd
      const e = rangeStart < rangeEnd ? rangeEnd : rangeStart
      const fmt = (d) => d.toISOString().split('T')[0]
      onChange(`${fmt(s)}|${fmt(e)}`)
    } else if (rangeStart) {
      onChange(rangeStart.toISOString().split('T')[0])
    }
    onClose()
  }

  const formatRange = () => {
    const fmt = (d) => d.toLocaleDateString('fr-FR', { day: 'numeric', month: 'short' })
    if (rangeStart && rangeEnd) {
      const s = rangeStart < rangeEnd ? rangeStart : rangeEnd
      const e = rangeStart < rangeEnd ? rangeEnd : rangeStart
      return `${fmt(s)} — ${fmt(e)}`
    }
    if (rangeStart) return fmt(rangeStart)
    return 'Aucune date sélectionnée'
  }

  const cells = []
  for (let i = 0; i < firstDayOfWeek; i++) cells.push(null)
  for (let d = 1; d <= daysInMonth; d++) cells.push(d)

  return (
    <div className="custom-picker-overlay" onClick={onClose}>
      <div className="calendar-popup" onClick={e => e.stopPropagation()}>
        <div className="calendar-header">
          <button className="calendar-nav-btn" onClick={prevMonth}>&lsaquo;</button>
          <span className="calendar-month-label">{MONTHS_FR[viewMonth]} {viewYear}</span>
          <button className="calendar-nav-btn" onClick={nextMonth}>&rsaquo;</button>
        </div>
        <div className="calendar-weekdays">
          {DAYS_FR.map(d => <span key={d} className="calendar-weekday">{d}</span>)}
        </div>
        <div className="calendar-grid">
          {cells.map((day, i) => {
            if (!day) return <span key={`e-${i}`} className="calendar-cell empty" />
            const past = isPast(day)
            const edge = isRangeEdge(day)
            const inRange = isInRange(day)
            const isToday = isSameDay(new Date(viewYear, viewMonth, day), today)
            return (
              <button
                key={day}
                className={`calendar-cell ${edge ? 'selected' : ''} ${inRange ? 'in-range' : ''} ${isToday ? 'today' : ''} ${past ? 'past' : ''}`}
                onClick={() => !past && handleDayClick(day)}
                disabled={past}
              >
                {day}
              </button>
            )
          })}
        </div>
        {selecting && <p className="calendar-hint">Cliquez une 2ème date pour sélectionner une plage</p>}
        <div className="calendar-footer">
          <span className="calendar-selection-label">{formatRange()}</span>
          <button className="custom-picker-confirm" onClick={handleConfirm} disabled={!rangeStart}>
            Confirmer
          </button>
        </div>
      </div>
    </div>
  )
}

const HOURLY_TIME_RANGES = {
  'MATIN': [
    { label: '9h - 10h', from: '09:00', to: '10:00' },
    { label: '10h - 11h', from: '10:00', to: '11:00' },
  ],
  'DÉJEUNER': [
    { label: '11h - 12h', from: '11:00', to: '12:00' },
    { label: '12h - 13h', from: '12:00', to: '13:00' },
    { label: '13h - 14h', from: '13:00', to: '14:00' },
    { label: '14h - 15h', from: '14:00', to: '15:00' },
  ],
  'APRÈS-MIDI': [
    { label: '15h - 16h', from: '15:00', to: '16:00' },
    { label: '16h - 17h', from: '16:00', to: '17:00' },
    { label: '17h - 18h', from: '17:00', to: '18:00' },
  ],
  'DÎNER': [
    { label: '18h - 19h', from: '18:00', to: '19:00' },
    { label: '19h - 20h', from: '19:00', to: '20:00' },
    { label: '20h - 21h', from: '20:00', to: '21:00' },
    { label: '21h - 22h', from: '21:00', to: '22:00' },
  ],
}

function CustomTimePicker({ value, onChange, onClose, mode }) {
  const [selected, setSelected] = useState(value || '')

  if (mode === 'range') {
    return (
      <div className="custom-picker-overlay" onClick={onClose}>
        <div className="custom-picker-popup custom-time-popup" onClick={e => e.stopPropagation()}>
          <h4>Choisir une tranche horaire</h4>
          <p className="custom-time-subtitle">Sélectionnez un créneau pour filtrer vos commandes</p>
          <div className="custom-time-sections">
            {Object.entries(HOURLY_TIME_RANGES).map(([period, ranges]) => (
              <div className="custom-time-section" key={period}>
                <span className="custom-time-period">{period}</span>
                <div className="custom-time-grid">
                  {ranges.map(r => (
                    <button
                      key={r.label}
                      className={`custom-time-btn range-btn ${selected === `${r.from}-${r.to}` ? 'selected' : ''}`}
                      onClick={() => setSelected(`${r.from}-${r.to}`)}
                    >
                      {r.label}
                    </button>
                  ))}
                </div>
              </div>
            ))}
          </div>
          <div className="custom-picker-actions">
            <button className="custom-picker-confirm" onClick={() => { onChange(selected); onClose() }} disabled={!selected}>
              Confirmer
            </button>
          </div>
        </div>
      </div>
    )
  }

  return (
    <div className="custom-picker-overlay" onClick={onClose}>
      <div className="custom-picker-popup custom-time-popup" onClick={e => e.stopPropagation()}>
        <h4>Choisir une heure</h4>
        <p className="custom-time-subtitle">Sélectionnez un créneau de service</p>
        <div className="custom-time-sections">
          {Object.entries(CUSTOM_TIME_SLOTS).map(([period, slots]) => (
            <div className="custom-time-section" key={period}>
              <span className="custom-time-period">{period}</span>
              <div className="custom-time-grid">
                {slots.map(slot => (
                  <button
                    key={slot}
                    className={`custom-time-btn ${selected === slot ? 'selected' : ''}`}
                    onClick={() => setSelected(slot)}
                  >
                    {slot}
                  </button>
                ))}
              </div>
            </div>
          ))}
        </div>
        <div className="custom-picker-actions">
          <button className="custom-picker-confirm" onClick={() => { onChange(selected); onClose() }} disabled={!selected}>
            Confirmer
          </button>
        </div>
      </div>
    </div>
  )
}

function OrderTypeTabs({
  activeType, onTypeChange, typeCounts, newOrderCounts,
  searchQuery, onSearchChange,
  subStatusFilter, onSubStatusChange,
  dateFilter, onDateChange,
  customDate, onCustomDateChange,
  timeFilter, onTimeChange,
  customTime, onCustomTimeChange,
  onResetFilters,
  activeTab,
  onExportClick,
  onNavigateToPlan,
}) {
  const [showDatePicker, setShowDatePicker] = useState(false)
  const [showTimePicker, setShowTimePicker] = useState(false)

  const isDelivery = activeType === 'livraison'
  const isTakeaway = activeType === 'emporter'
  const isReservation = activeType === 'reservation'
  const isUpcomingTab = activeTab === 'upcoming'
  const isPendingTab = activeTab === 'pending'
  const isServiceTab = activeTab === 'service'
  const isCompletedTab = activeTab === 'completed'

  const currentSubStatusOptions = isCompletedTab
    ? completedSubStatusOptions
    : isServiceTab
    ? serviceSubStatusOptions
    : isPendingTab
    ? pendingSubStatusOptions
    : upcomingSubStatusOptions

  const hasActiveFilters = subStatusFilter !== 'all' || dateFilter !== 'all' ||
    timeFilter !== 'all' || searchQuery.trim() !== ''

  const handleDateCustomAction = () => {
    onDateChange('custom')
    setShowDatePicker(true)
  }

  const handleTimeCustomAction = () => {
    onTimeChange('custom')
    setShowTimePicker(true)
  }

  const dateDisplayLabel = dateFilter === 'custom' && customDate
    ? customDate.includes('|')
      ? (() => {
          const [s, e] = customDate.split('|')
          const fmt = (d) => new Date(d).toLocaleDateString('fr-FR', { day: 'numeric', month: 'short' })
          return `${fmt(s)} — ${fmt(e)}`
        })()
      : new Date(customDate).toLocaleDateString('fr-FR', { day: 'numeric', month: 'short', year: 'numeric' })
    : undefined

  const timeDisplayLabel = timeFilter === 'custom' && customTime
    ? customTime.includes('-')
      ? (() => {
          const [from, to] = customTime.split('-')
          return `${from.replace(':00', 'h')} - ${to.replace(':00', 'h')}`
        })()
      : customTime
    : undefined

  return (
    <div className="type-tabs-container">
      <div className="type-tabs-row">
        <div className="type-tabs">
          {typeOptions.map(opt => {
            const isActive = activeType === opt.key
            const count = typeCounts[opt.key] || 0
            const newCount = newOrderCounts ? (newOrderCounts[opt.key] || 0) : 0
            return (
              <button
                key={opt.key}
                className={`type-tab ${isActive ? 'active' : ''}`}
                onClick={() => { if (!isActive) onTypeChange(opt.key) }}
              >
                <span className="type-tab-label">{opt.label}</span>
                {count > 0 && <span className="type-tab-count">{count}</span>}
                {newCount > 0 && <span className="type-tab-new-badge">{newCount}</span>}
              </button>
            )
          })}
        </div>
        <button className="export-btn" onClick={onExportClick}>
          <Download size={14} />
          <span>Exporter l'historique des commandes</span>
        </button>
      </div>

      <div className="filters-row">
        <FilterDropdown
          value={subStatusFilter}
          onChange={onSubStatusChange}
          options={currentSubStatusOptions}
          label={
            isCompletedTab ? "Toutes les commandes"
            : isServiceTab ? "Toutes les commandes en cours de services"
            : isPendingTab ? "Toutes les commandes à traiter"
            : "Toutes les commandes à venir"
          }
        />
        <FilterDropdown
          value={dateFilter}
          onChange={onDateChange}
          options={(isDelivery || isTakeaway) ? shortDateOptions : dateOptions}
          label="Toutes les dates"
          onCustomAction={(!isDelivery && !isTakeaway) ? handleDateCustomAction : undefined}
          customLabel={dateDisplayLabel}
        />
        <FilterDropdown
          value={timeFilter}
          onChange={onTimeChange}
          options={timeOptions}
          label="Toutes les heures"
          onCustomAction={handleTimeCustomAction}
          customLabel={timeDisplayLabel}
        />
        {isReservation && onNavigateToPlan && (
          <button className="voir-plan-btn" onClick={onNavigateToPlan}>
            <LayoutGrid size={14} />
            <span>Voir plan de table</span>
          </button>
        )}
        <div className="search-input-wrapper">
          <Search size={16} className="search-icon" />
          <input
            type="text"
            className="search-input"
            placeholder="Rechercher par nom prénom ou numéro de commande"
            value={searchQuery}
            onChange={e => onSearchChange(e.target.value)}
          />
        </div>
        {hasActiveFilters && (
          <button className="reset-filters-btn" onClick={onResetFilters}>
            Tout réinitialiser
          </button>
        )}
      </div>

      {showDatePicker && (
        <CustomDatePicker
          value={customDate}
          onChange={onCustomDateChange}
          onClose={() => setShowDatePicker(false)}
        />
      )}

      {showTimePicker && (
        <CustomTimePicker
          value={customTime}
          onChange={onCustomTimeChange}
          onClose={() => setShowTimePicker(false)}
          mode={(isDelivery || isTakeaway) ? 'range' : 'slot'}
        />
      )}
    </div>
  )
}

export default OrderTypeTabs
