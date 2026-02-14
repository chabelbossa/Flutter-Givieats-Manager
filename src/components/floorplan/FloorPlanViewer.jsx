import React, { useState, useMemo, useRef, useEffect, useCallback } from 'react'
import { X, Users, Clock, Play, Square, Lock, Unlock, MapPin, ChevronLeft, ChevronRight, List, ZoomIn, ZoomOut, Maximize, CalendarDays, ChevronDown, Eye, Search } from 'lucide-react'
import { TABLE_STATES, PIN_STATUSES } from '../../data/tables'

const PLAN_TIME_SLOTS = {
  'PETIT DÉJEUNER': ['09:00', '09:30', '10:00', '10:30'],
  'DÉJEUNER': ['11:00', '11:30', '12:00', '12:30', '13:00', '13:30', '14:00', '14:30', '15:00', '15:30'],
  'HAPPY HOUR': ['16:00', '16:30', '17:00', '17:30'],
  'DÎNER': ['18:00', '18:30', '19:00', '19:30', '20:00', '20:30', '21:00', '21:30'],
}

const MONTHS_FR = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre']
const DAYS_FR = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim']

function getTodayStr() {
  const d = new Date()
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}

function getCurrentTimeSlot() {
  const d = new Date()
  const h = d.getHours()
  const m = d.getMinutes() < 30 ? '00' : '30'
  const slot = `${String(h).padStart(2, '0')}:${m}`
  const allSlots = Object.values(PLAN_TIME_SLOTS).flat()
  const match = allSlots.find(s => s >= slot) || allSlots[allSlots.length - 1]
  return match
}

function addDays(dateStr, days) {
  const d = new Date(dateStr + 'T00:00:00')
  d.setDate(d.getDate() + days)
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}

function stepTimeSlot(currentSlot, direction) {
  const allSlots = Object.values(PLAN_TIME_SLOTS).flat()
  const idx = allSlots.indexOf(currentSlot)
  if (idx === -1) return allSlots[0]
  const next = idx + direction
  if (next < 0) return allSlots[0]
  if (next >= allSlots.length) return allSlots[allSlots.length - 1]
  return allSlots[next]
}

function PlanDatePicker({ value, onChange, onClose, inline = false }) {
  const today = new Date()
  today.setHours(0, 0, 0, 0)
  const initDate = value ? new Date(value) : today
  const [viewMonth, setViewMonth] = useState(initDate.getMonth())
  const [viewYear, setViewYear] = useState(initDate.getFullYear())
  const [selected, setSelected] = useState(value || getTodayStr())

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

  const isSameDay = (a, b) => a === b
  const formatDateStr = (y, m, d) => `${y}-${String(m + 1).padStart(2, '0')}-${String(d).padStart(2, '0')}`
  const todayStr = formatDateStr(today.getFullYear(), today.getMonth(), today.getDate())

  const cells = []
  for (let i = 0; i < firstDayOfWeek; i++) cells.push(null)
  for (let d = 1; d <= daysInMonth; d++) cells.push(d)

  const calendarContent = (
    <div className={`calendar-popup plan-calendar ${inline ? 'plan-calendar-inline' : ''}`} onClick={e => e.stopPropagation()}>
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
          const dateStr = formatDateStr(viewYear, viewMonth, day)
          const isSelected = isSameDay(dateStr, selected)
          const isToday = dateStr === todayStr
          return (
            <button
              key={day}
              className={`calendar-cell ${isSelected ? 'selected' : ''} ${isToday ? 'today' : ''}`}
              onClick={() => {
                setSelected(dateStr)
                onChange(dateStr)
                if (onClose) onClose()
              }}
            >
              {day}
            </button>
          )
        })}
      </div>
    </div>
  )

  if (inline) return calendarContent

  return (
    <div className="custom-picker-overlay" onClick={onClose}>
      {calendarContent}
    </div>
  )
}

function PlanTimePicker({ value, onChange, onClose }) {
  return (
    <div className="custom-picker-overlay" onClick={onClose}>
      <div className="custom-picker-popup custom-time-popup" onClick={e => e.stopPropagation()}>
        <h4>Choisir une heure</h4>
        <p className="custom-time-subtitle">Créneaux de 30 min par service</p>
        <div className="custom-time-sections">
          {Object.entries(PLAN_TIME_SLOTS).map(([period, slots]) => (
            <div className="custom-time-section" key={period}>
              <span className="custom-time-period">{period}</span>
              <div className="custom-time-grid">
                {slots.map(slot => (
                  <button
                    key={slot}
                    className={`custom-time-btn ${value === slot ? 'selected' : ''}`}
                    onClick={() => { onChange(slot); onClose() }}
                  >
                    {slot}
                  </button>
                ))}
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}

function computeChairPositions(table) {
  const numChairs = table.capacity || 4
  const w = table.width || table.size || 80
  const h = table.height || table.size || 80
  const isCircle = table.shape === 'circle'
  const chairW = 18
  const chairH = 10
  const chairGap = 2

  if (numChairs <= 0) return { chairs: [], chairW, chairH }

  const chairs = []

  if (isCircle) {
    const rx = w / 2 + chairGap + chairH / 2
    const ry = h / 2 + chairGap + chairH / 2
    for (let i = 0; i < numChairs; i++) {
      const angle = (2 * Math.PI * i) / numChairs - Math.PI / 2
      const cx = w / 2 + rx * Math.cos(angle) - chairW / 2
      const cy = h / 2 + ry * Math.sin(angle) - chairH / 2
      const tangentAngle = Math.atan2(rx * Math.sin(angle), ry * Math.cos(angle))
      const rot = (tangentAngle * 180) / Math.PI + 90
      chairs.push({ x: cx, y: cy, rot })
    }
  } else {
    const cornerInset = chairW / 2 + 4
    const usableTop = Math.max(0, w - 2 * cornerInset)
    const usableBottom = Math.max(0, w - 2 * cornerInset)
    const usableLeft = Math.max(0, h - 2 * cornerInset)
    const usableRight = Math.max(0, h - 2 * cornerInset)
    const perimeters = [
      { side: 'top', len: usableTop },
      { side: 'bottom', len: usableBottom },
      { side: 'left', len: usableLeft },
      { side: 'right', len: usableRight },
    ]
    const totalPerimeter = perimeters.reduce((s, p) => s + p.len, 0)
    if (totalPerimeter <= 0) return { chairs: [], chairW, chairH }

    const sideChairs = perimeters.map(p => ({
      ...p,
      count: Math.max(0, Math.round((p.len / totalPerimeter) * numChairs))
    }))
    let total = sideChairs.reduce((s, sc) => s + sc.count, 0)
    while (total < numChairs) {
      const longest = sideChairs.reduce((a, b) => a.len / (a.count + 1) > b.len / (b.count + 1) ? a : b)
      longest.count++
      total++
    }
    while (total > numChairs) {
      const most = sideChairs.filter(s => s.count > 0).reduce((a, b) => a.len / a.count < b.len / b.count ? a : b)
      most.count--
      total--
    }
    sideChairs.forEach(({ side, count }) => {
      if (count === 0) return
      for (let i = 0; i < count; i++) {
        const t = (i + 0.5) / count
        if (side === 'top') chairs.push({ x: cornerInset + t * usableTop - chairW / 2, y: -chairH - chairGap, rot: 0 })
        else if (side === 'bottom') chairs.push({ x: cornerInset + t * usableBottom - chairW / 2, y: h + chairGap, rot: 180 })
        else if (side === 'left') chairs.push({ x: -chairH - chairGap, y: cornerInset + t * usableLeft - chairW / 2, rot: 270 })
        else chairs.push({ x: w + chairGap, y: cornerInset + t * usableRight - chairW / 2, rot: 90 })
      }
    })
  }

  return { chairs, chairW, chairH }
}

function ChairsAroundTableOp({ table }) {
  const { chairs, chairW, chairH } = computeChairPositions(table)
  if (!chairs.length) return null

  return (
    <>
      {chairs.map((c, i) => (
        <div key={i} style={{
          position: 'absolute', left: c.x, top: c.y,
          width: chairW, height: chairH,
          borderRadius: `${chairW / 2}px ${chairW / 2}px 0 0`,
          background: '#8B6914', border: '1.5px solid #6B5210', borderBottom: 'none',
          transform: `rotate(${c.rot}deg)`, transformOrigin: 'center bottom',
          pointerEvents: 'none',
        }} />
      ))}
    </>
  )
}

function BlockTableForm({ table, onAction, onClose, isBlocked, planDateFilter, planTimeFilter }) {
  const now = new Date()
  const defaultDate = planDateFilter || `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`
  const currentHour = now.getHours()
  const currentMin = now.getMinutes() < 30 ? '00' : '30'
  const defaultTime = planTimeFilter || `${String(currentHour).padStart(2, '0')}:${currentMin}`

  const [blockDate, setBlockDate] = useState(table.blockInfo?.date || defaultDate)
  const [blockTime, setBlockTime] = useState(table.blockInfo?.time || defaultTime)
  const [blockComment, setBlockComment] = useState(table.blockInfo?.comment || '')
  const [showCalendar, setShowCalendar] = useState(false)
  const [showTimePicker, setShowTimePicker] = useState(false)

  const timeSlots = []
  for (let h = 9; h <= 23; h++) {
    for (let m = 0; m < 60; m += 30) {
      timeSlots.push(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`)
    }
  }

  const formatDateDisplay = (dateStr) => {
    if (!dateStr) return 'Choisir la tranche de date'
    const d = new Date(dateStr + 'T00:00:00')
    return d.toLocaleDateString('fr-FR', { day: 'numeric', month: 'short', year: 'numeric' })
  }

  return (
    <div className="tap-block-form">
      <div className="tap-block-field">
        <button className="tap-block-select" onClick={() => { setShowCalendar(!showCalendar); setShowTimePicker(false) }}>
          {formatDateDisplay(blockDate)}
          <ChevronDown size={14} />
        </button>
        {showCalendar && (
          <div className="tap-block-calendar-wrap">
            <PlanDatePicker
              value={blockDate}
              onChange={(v) => { setBlockDate(v); setShowCalendar(false) }}
              onClose={() => setShowCalendar(false)}
              inline
            />
          </div>
        )}
      </div>
      <div className="tap-block-field">
        <button className="tap-block-select" onClick={() => { setShowTimePicker(!showTimePicker); setShowCalendar(false) }}>
          {blockTime || 'Choisir la tranche d\'heure'}
          <ChevronDown size={14} />
        </button>
        {showTimePicker && (
          <div className="mrp-time-dropdown">
            {timeSlots.map(t => (
              <button
                key={t}
                className={`mrp-time-option ${t === blockTime ? 'active' : ''}`}
                onClick={() => { setBlockTime(t); setShowTimePicker(false) }}
              >
                {t}
              </button>
            ))}
          </div>
        )}
      </div>
      <div className="tap-block-field">
        <textarea
          className="tap-block-comment"
          placeholder="Lorem ipsum dolor sit amet, consectetur adipiscing elit..."
          value={blockComment}
          onChange={e => setBlockComment(e.target.value.slice(0, 150))}
          maxLength={150}
          rows={3}
        />
        <span className="tap-block-charlimit">150 caractères max.</span>
      </div>
      <div className="tap-block-buttons">
        <button
          className={`tap-btn tap-btn-pill ${isBlocked ? 'tap-btn-grey' : 'tap-btn-purple'}`}
          onClick={() => {
            if (!isBlocked) onAction('block', { ...table, blockInfo: { date: blockDate, time: blockTime, comment: blockComment } })
          }}
          disabled={isBlocked}
        >
          Bloquer la table
        </button>
        <button
          className={`tap-btn tap-btn-pill ${isBlocked ? 'tap-btn-orange' : 'tap-btn-grey'}`}
          onClick={() => {
            if (isBlocked) onAction('unblock', table)
          }}
          disabled={!isBlocked}
        >
          Débloquer la table
        </button>
      </div>
    </div>
  )
}

function TableActionPopup({ table, onClose, onAction, assignMode, assignOrder, tableColors, pinColors, orders, planDateFilter, planTimeFilter, onOpenOrderModal }) {
  const stateLabel = TABLE_STATES[table.tableState]?.label || table.tableState
  const pinLabel = PIN_STATUSES[table.pinStatus]?.label || table.pinStatus
  const stateColor = (tableColors || {})[table.tableState] || TABLE_STATES[table.tableState]?.color || '#999'
  const pinColor = (pinColors || {})[table.pinStatus] || PIN_STATUSES[table.pinStatus]?.color || '#999'

  const isDisponible = table.tableState === 'disponible'
  const isBloquee = table.tableState === 'bloquee'
  const isReservee = table.pinStatus === 'reservee'
  const isOccupee = table.pinStatus === 'occupee'
  const hasOrder = table.assignedOrderId
  const isLibre = table.pinStatus === 'libre'
  const isLibreBientot = table.pinStatus === 'libre_bientot'

  const [showBlockForm, setShowBlockForm] = useState(isBloquee)
  const orderConvives = assignOrder?.nombrePersonnes || 1
  const maxConvives = table.capacity + 1
  const [assignConvives, setAssignConvives] = useState(Math.min(orderConvives, table.capacity))

  const canAssign = assignMode && (isDisponible || isLibreBientot) && table.pinStatus !== 'bloquee'
  const capacityOk = assignMode && assignOrder ? orderConvives <= maxConvives : true

  const linkedOrder = useMemo(() => {
    if (!hasOrder || !orders) return null
    return orders.find(o => o.id === table.assignedOrderId)
  }, [hasOrder, orders, table.assignedOrderId])

  const groupMembers = useMemo(() => {
    if (!linkedOrder || !linkedOrder.groupId || !orders) return []
    return orders.filter(o => o.groupId === linkedOrder.groupId)
  }, [linkedOrder, orders])

  const titleState = isBloquee ? 'DEBLOQUER' : stateLabel
  const titleStateColor = isBloquee ? '#333' : stateColor

  return (
    <div className="table-action-overlay" onClick={onClose}>
      <div className="table-action-popup" onClick={e => e.stopPropagation()}>
        <div className="tap-header-v2">
          <div className="tap-title-row-v2">
            <span className="tap-title-text">
              TABLE {table.number} (<span style={{ color: titleStateColor, fontWeight: 700 }}>{titleState}</span> - <span style={{ color: pinColor, fontWeight: 700 }}>{pinLabel}</span>)
            </span>
            <button className="tap-close" onClick={onClose}><X size={20} /></button>
          </div>
        </div>

        {!assignMode && isDisponible && isLibre && !showBlockForm && !isBloquee && (
          <div className="tap-simple-actions">
            <button className="tap-btn tap-btn-pill tap-btn-purple" onClick={() => setShowBlockForm(true)}>
              Bloquer la table
            </button>
            <button className="tap-btn tap-btn-pill tap-btn-orange" onClick={() => onAction('reserve_manual', table)}>
              Réserver Manuellement
            </button>
          </div>
        )}

        {!assignMode && showBlockForm && !isReservee && !isOccupee && (
          <BlockTableForm
            table={table}
            onAction={onAction}
            onClose={onClose}
            isBlocked={isBloquee}
            planDateFilter={planDateFilter}
            planTimeFilter={planTimeFilter}
          />
        )}

        {!assignMode && isBloquee && !showBlockForm && (
          <div className="tap-simple-actions">
            <button className="tap-btn tap-btn-pill tap-btn-orange" onClick={() => setShowBlockForm(true)}>
              Débloquer la table
            </button>
          </div>
        )}

        {(hasOrder || table.manualReservation) && table.assignedClient && (isReservee || isOccupee || isLibreBientot) && (
          <div className="tap-reservation-info">
            {groupMembers.length > 1 ? (
              groupMembers.map((member, idx) => (
                <div key={member.id || idx} className="tap-guest-row">
                  <div className="tap-guest-avatar">{(member.client || '?').charAt(0)}</div>
                  <div className="tap-guest-details">
                    <span className="tap-guest-name">{member.client} ({member.groupRole === 'hote' ? 'Hôte' : 'Guest'})</span>
                    <span className="tap-guest-order tap-guest-order-link" onClick={(e) => { e.stopPropagation(); onAction('open_order_modal', { orderId: member.id }) }}>Réservation: #{member.numeroCommande}</span>
                  </div>
                  {idx === 0 && table.serviceStartedAt && (
                    <TimerBadge startedAt={table.serviceStartedAt} durationMin={table.serviceDurationMin || 45} extraMin={table.serviceExtraMin || 0} />
                  )}
                  {idx === 0 && !table.serviceStartedAt && (
                    <span className="tap-timer-placeholder">0:00</span>
                  )}
                  {idx === 0 && (
                    <button className="tap-plus15-btn" onClick={() => onAction('add_15_min', table)}>+ 15 MIN</button>
                  )}
                </div>
              ))
            ) : (
              <div className="tap-guest-row">
                <div className="tap-guest-avatar">{table.assignedClient.charAt(0)}</div>
                <div className="tap-guest-details">
                  <span className="tap-guest-name">{table.assignedClient} {table.assignedRole === 'hote' ? '(Hôte)' : table.assignedRole === 'guest' ? '(Guest)' : ''}</span>
                  {hasOrder && linkedOrder && <span className="tap-guest-order tap-guest-order-link" onClick={(e) => { e.stopPropagation(); onAction('open_order_modal', { orderId: linkedOrder.id }) }} style={{ cursor: 'pointer' }}>Réservation: #{linkedOrder.numeroCommande}</span>}
                  {!hasOrder && table.manualReservation && (
                    <span className="tap-guest-order">
                      {table.manualReservation.date} à {table.manualReservation.time} · {table.convives || '?'} pers.
                    </span>
                  )}
                </div>
                {table.serviceStartedAt ? (
                  <TimerBadge startedAt={table.serviceStartedAt} durationMin={table.serviceDurationMin || 45} extraMin={table.serviceExtraMin || 0} />
                ) : (
                  <span className="tap-timer-placeholder">0:00</span>
                )}
                <button className="tap-plus15-btn" onClick={() => onAction('add_15_min', table)}>+ 15 MIN</button>
              </div>
            )}
          </div>
        )}

        <div className="tap-actions">
          {assignMode && (
            <>
              {canAssign && capacityOk && (
                <div className="tap-assign-section">
                  <div className="tap-convives-stepper">
                    <span className="tap-convives-label">Nombre de convives</span>
                    <div className="tap-stepper-row">
                      <button className="tap-stepper-btn" onClick={() => setAssignConvives(c => Math.max(1, c - 1))}>−</button>
                      <span className="tap-stepper-value">{assignConvives}</span>
                      <button className="tap-stepper-btn" onClick={() => setAssignConvives(c => Math.min(maxConvives, c + 1))}>+</button>
                    </div>
                  </div>
                  <button className="tap-btn tap-btn-primary" onClick={() => onAction('assign', { ...table, assignConvives })}>
                    <MapPin size={16} />
                    Assigner la table
                  </button>
                </div>
              )}
              {canAssign && !capacityOk && (
                <div className="tap-warning">
                  Capacité insuffisante ({orderConvives} convives pour {table.capacity} places, max +1)
                </div>
              )}
              {!isDisponible && !isBloquee && !isLibreBientot && (
                <div className="tap-warning">Cette table n'est pas disponible</div>
              )}
              {isBloquee && (
                <>
                  <div className="tap-warning">Cette table est bloquée</div>
                  <button className="tap-btn tap-btn-pill tap-btn-orange" onClick={() => onAction('unblock', table)}>
                    Débloquer la table
                  </button>
                </>
              )}
            </>
          )}

          {!assignMode && (isReservee || isOccupee || isLibreBientot) && (hasOrder || table.manualReservation) && (
            <>
              <button
                className={`tap-btn tap-btn-pill ${table.serviceStartedAt ? 'tap-btn-grey' : 'tap-btn-orange'}`}
                onClick={() => !table.serviceStartedAt && onAction('start_service', table)}
                disabled={!!table.serviceStartedAt}
                style={table.serviceStartedAt ? { opacity: 0.5, cursor: 'not-allowed' } : {}}
              >
                Démarrer le service
              </button>
              <button
                className={`tap-btn tap-btn-pill ${table.serviceStartedAt ? 'tap-btn-purple' : 'tap-btn-grey'}`}
                onClick={() => table.serviceStartedAt && onAction('close_service', table)}
                disabled={!table.serviceStartedAt}
                style={!table.serviceStartedAt ? { opacity: 0.5, cursor: 'not-allowed' } : {}}
              >
                Cloturer le service
              </button>
              {(isOccupee || isLibreBientot) && table.serviceStartedAt && (
                <button className="tap-btn tap-btn-pill tap-btn-violet-outline" onClick={() => onAction('assign_after_close', table)}>
                  Assigner la table après la fin de ce repas
                </button>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  )
}

function getServiceTimerInfo(startedAt, durationMin = 45, extraMin = 0) {
  if (!startedAt) return null
  const totalDuration = (durationMin + extraMin) * 60
  const elapsed = Math.floor((Date.now() - startedAt) / 1000)
  const remaining = totalDuration - elapsed
  const elapsedMin = Math.floor(elapsed / 60)
  const isNearEnd = remaining <= 10 * 60 && remaining > 0
  const isOvertime = remaining <= 0
  let color = '#22C55E'
  if (elapsedMin >= 45 || isOvertime) color = '#EF4444'
  else if (elapsedMin >= 30 || isNearEnd) color = '#FF9800'
  const displayMin = Math.floor(elapsed / 60)
  const displaySec = elapsed % 60
  const display = `${String(displayMin).padStart(1, '0')}:${String(displaySec).padStart(2, '0')}`
  return { elapsed, remaining, isNearEnd, isOvertime, color, display, totalDuration }
}

function TimerBadge({ startedAt, durationMin, extraMin }) {
  const [, setTick] = useState(0)
  React.useEffect(() => {
    const iv = setInterval(() => setTick(t => t + 1), 1000)
    return () => clearInterval(iv)
  }, [startedAt])
  const info = getServiceTimerInfo(startedAt, durationMin, extraMin)
  if (!info) return null
  return (
    <span className="tap-timer" style={{ color: info.color, borderColor: info.color }}>
      <Clock size={12} />
      {info.display}
    </span>
  )
}

function TableTimer({ startedAt, durationMin = 45, extraMin = 0 }) {
  const [, setTick] = useState(0)
  React.useEffect(() => {
    const iv = setInterval(() => setTick(t => t + 1), 1000)
    return () => clearInterval(iv)
  }, [startedAt])
  const info = getServiceTimerInfo(startedAt, durationMin, extraMin)
  if (!info) return null
  return (
    <div className="fpv-table-timer">
      <Clock size={12} />
      <span>{info.display}</span>
    </div>
  )
}

function ManualReservationPopup({ table, onConfirm, onClose, planDateFilter, planTimeFilter }) {
  const now = new Date()
  const defaultDate = planDateFilter || `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`
  const currentHour = now.getHours()
  const currentMin = now.getMinutes() < 30 ? '00' : '30'
  const defaultTime = planTimeFilter || `${String(currentHour).padStart(2, '0')}:${currentMin}`

  const stateColor = TABLE_STATES[table.tableState]?.color || '#22C55E'
  const pinColor = PIN_STATUSES[table.pinStatus]?.color || '#22C55E'
  const stateLabel = TABLE_STATES[table.tableState]?.label || table.tableState
  const pinLabel = PIN_STATUSES[table.pinStatus]?.label || table.pinStatus

  const [resDate, setResDate] = useState(defaultDate)
  const [resTime, setResTime] = useState(defaultTime)
  const [guests, setGuests] = useState(table.capacity || 2)
  const [clientName, setClientName] = useState('')
  const [telephone, setTelephone] = useState('')
  const [email, setEmail] = useState('')
  const [canal, setCanal] = useState('')
  const [showCalendar, setShowCalendar] = useState(false)
  const [showTimePicker, setShowTimePicker] = useState(false)

  const timeSlots = []
  for (let h = 9; h <= 23; h++) {
    for (let m = 0; m < 60; m += 15) {
      timeSlots.push(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`)
    }
  }

  const formatDateDisplay = (dateStr) => {
    if (!dateStr) return 'Choisir une date'
    const d = new Date(dateStr + 'T00:00:00')
    return d.toLocaleDateString('fr-FR', { day: 'numeric', month: 'short', year: 'numeric' })
  }

  const handleConfirm = () => {
    onConfirm({
      date: resDate,
      time: resTime,
      guests,
      clientName: clientName || 'Réservation manuelle',
      telephone,
      email,
      canal,
      createdAt: Date.now(),
    })
  }

  return (
    <div className="custom-picker-overlay" onClick={onClose}>
      <div className="manual-reservation-popup" onClick={e => e.stopPropagation()}>
        <div className="mrp-header-v2">
          <span className="mrp-title-text">
            TABLE {table.number} (<span style={{ color: stateColor, fontWeight: 700 }}>{stateLabel}</span> - <span style={{ color: pinColor, fontWeight: 700 }}>{pinLabel}</span>)
          </span>
          <button className="mrp-close" onClick={onClose}><X size={20} /></button>
        </div>

        <div className="mrp-form-body">
          <div className="mrp-field-row">
            <label className="mrp-field-label">Nom du convive</label>
            <input
              type="text"
              className="mrp-field-input"
              placeholder="Alexis Bart"
              value={clientName}
              onChange={e => setClientName(e.target.value)}
            />
          </div>

          <div className="mrp-field-row">
            <label className="mrp-field-label">Téléphone</label>
            <input
              type="tel"
              className="mrp-field-input"
              placeholder="+ 33 ..."
              value={telephone}
              onChange={e => setTelephone(e.target.value)}
            />
          </div>

          <div className="mrp-field-row">
            <label className="mrp-field-label">Email</label>
            <input
              type="email"
              className="mrp-field-input"
              placeholder=""
              value={email}
              onChange={e => setEmail(e.target.value)}
            />
          </div>

          <div className="mrp-guests-section">
            <span className="mrp-guests-label">Nombre de convives</span>
            <div className="mrp-guests-stepper">
              <button className="mrp-stepper-btn" onClick={() => setGuests(g => Math.max(1, g - 1))}>−</button>
              <span className="mrp-stepper-value">{guests}</span>
              <button className="mrp-stepper-btn" onClick={() => setGuests(g => Math.min(20, g + 1))}>+</button>
            </div>
          </div>

          <div className="mrp-field-row">
            <label className="mrp-field-label">Canal</label>
            <div className="mrp-canal-input" />
          </div>

          <div className="mrp-field-row">
            <button className="mrp-date-btn" onClick={() => { setShowCalendar(!showCalendar); setShowTimePicker(false) }}>
              {formatDateDisplay(resDate)}
              <ChevronDown size={14} />
            </button>
            {showCalendar && (
              <div className="mrp-calendar-wrapper">
                <PlanDatePicker
                  value={resDate}
                  onChange={(v) => { setResDate(v); setShowCalendar(false) }}
                  onClose={() => setShowCalendar(false)}
                  inline
                />
              </div>
            )}
          </div>

          <div className="mrp-field-row">
            <button className="mrp-date-btn" onClick={() => { setShowTimePicker(!showTimePicker); setShowCalendar(false) }}>
              {resTime || 'Choisir une heure'}
              <ChevronDown size={14} />
            </button>
            {showTimePicker && (
              <div className="mrp-time-dropdown">
                {timeSlots.map(t => (
                  <button
                    key={t}
                    className={`mrp-time-option ${t === resTime ? 'active' : ''}`}
                    onClick={() => { setResTime(t); setShowTimePicker(false) }}
                  >
                    {t}
                  </button>
                ))}
              </div>
            )}
          </div>

          <button className="mrp-confirm-btn" onClick={handleConfirm}>
            Réserver la table
          </button>
        </div>
      </div>
    </div>
  )
}

function isOrderActiveForSlot(order, dateStr, timeStr) {
  if (!order.dateService) return false
  const parts = order.dateService.split(' ')
  if (parts.length < 2) return false
  const orderDate = parts[0]
  const orderTime = parts[1]
  if (orderDate !== dateStr) return false
  if (order.serviceStartedAt && order.serviceStatus !== 'cloture' && order.etat !== 'Traité') return true
  if (order.serviceStatus === 'cloture' || order.etat === 'Traité') return false
  if (order.etatReel === 'Annulé' || order.etatReel === 'Refusé') return false
  const [oh, om] = orderTime.split(':').map(Number)
  const [th, tm] = timeStr.split(':').map(Number)
  const orderMin = oh * 60 + om
  const slotMin = th * 60 + tm
  return slotMin >= orderMin - 30 && slotMin <= orderMin + 90
}

function enrichTablesWithOrders(rooms, orders, dateStr, timeStr) {
  return rooms.map(room => ({
    ...room,
    tables: room.tables.map(table => {
      if (table.tableState === 'bloquee') return table
      if (table.manualReservation) return table

      const tableNum = String(table.number)
      const matchingOrders = orders.filter(o =>
        o.type === 'Réservation' &&
        o.tableNumber &&
        String(o.tableNumber) === tableNum &&
        isOrderActiveForSlot(o, dateStr, timeStr)
      )

      if (matchingOrders.length === 0) {
        return {
          ...table,
          tableState: table.tableState === 'bloquee' ? 'bloquee' : 'disponible',
          pinStatus: table.pinStatus === 'bloquee' ? 'bloquee' : 'libre',
          assignedOrderId: null,
          assignedClient: null,
          assignedRole: null,
          convives: null,
          serviceStartedAt: null,
          serviceDurationMin: null,
          serviceExtraMin: null,
          groupOrders: null,
        }
      }

      const primaryOrder = matchingOrders.find(o => o.groupRole === 'hote') || matchingOrders[0]
      let tableState = 'indisponible'
      let pinStatus = 'reservee'
      let serviceStartedAt = null
      let serviceDurationMin = null
      let serviceExtraMin = null

      if (primaryOrder.serviceStartedAt && primaryOrder.serviceStatus !== 'cloture') {
        tableState = 'indisponible'
        pinStatus = 'occupee'
        serviceStartedAt = primaryOrder.serviceStartedAt
        serviceDurationMin = primaryOrder.serviceDurationMin || 45
        serviceExtraMin = primaryOrder.serviceExtraMin || 0

        const elapsed = (Date.now() - serviceStartedAt) / 1000
        const totalDur = (serviceDurationMin + serviceExtraMin) * 60
        const remaining = totalDur - elapsed
        if (remaining <= 10 * 60) {
          tableState = 'disponible'
          pinStatus = 'libre_bientot'
        }
      } else if (primaryOrder.etat === 'Traité' || primaryOrder.serviceStatus === 'cloture') {
        tableState = 'disponible'
        pinStatus = 'libre'
      }

      const totalConvives = parseInt(primaryOrder.nombrePersonnes) || 1

      return {
        ...table,
        tableState,
        pinStatus,
        assignedOrderId: primaryOrder.id,
        assignedClient: primaryOrder.client,
        assignedRole: primaryOrder.groupRole || null,
        convives: totalConvives,
        serviceStartedAt,
        serviceDurationMin,
        serviceExtraMin,
        groupOrders: matchingOrders.length > 1 ? matchingOrders : null,
      }
    })
  }))
}

function FloorPlanViewer({
  rooms,
  tableColors,
  pinColors,
  assignMode = false,
  assignOrder = null,
  onTableAction,
  onBack,
  orders = [],
  onNavigateToReservations,
  planDateFilter,
  planTimeFilter,
  onPlanDateChange,
  onPlanTimeChange,
  onOpenOrderModal,
}) {
  const [activeRoomId, setActiveRoomId] = useState(rooms[0]?.id || null)
  const [selectedTable, setSelectedTable] = useState(null)
  const [manualReserveTable, setManualReserveTable] = useState(null)
  const [zoom, setZoom] = useState(1)
  const [pan, setPan] = useState({ x: 0, y: 0 })
  const [isPanning, setIsPanning] = useState(false)
  const [panStart, setPanStart] = useState({ x: 0, y: 0 })
  const [showDatePicker, setShowDatePicker] = useState(false)
  const [showTimePicker, setShowTimePicker] = useState(false)
  const [searchQuery, setSearchQuery] = useState('')
  const [searchFocused, setSearchFocused] = useState(false)
  const [blinkingTableId, setBlinkingTableId] = useState(null)
  const canvasRef = useRef(null)
  const roomTabsRef = useRef(null)
  const blinkTimerRef = useRef(null)

  const effectiveDate = planDateFilter || getTodayStr()
  const effectiveTime = planTimeFilter || getCurrentTimeSlot()

  const enrichedRooms = useMemo(() =>
    enrichTablesWithOrders(rooms, orders, effectiveDate, effectiveTime),
    [rooms, orders, effectiveDate, effectiveTime]
  )

  const activeRoom = enrichedRooms.find(r => r.id === activeRoomId) || enrichedRooms[0]

  const getTableCountsByCapacity = useMemo(() => {
    if (!activeRoom) return []
    const allTables = enrichedRooms.flatMap(r => r.tables)
    const counts = {}
    allTables.forEach(t => {
      const cap = t.capacity || 1
      const available = t.tableState === 'disponible' && (t.pinStatus === 'libre' || t.pinStatus === 'libre_bientot')
      const key = cap <= 2 ? 'solo' : cap <= 4 ? 'double' : `${cap} pl.`
      if (!counts[key]) counts[key] = { total: 0, available: 0, cap }
      counts[key].total++
      if (available) counts[key].available++
    })
    return Object.entries(counts)
      .sort((a, b) => a[1].cap - b[1].cap)
      .map(([key, val]) => ({ key, ...val }))
  }, [enrichedRooms, activeRoom])

  const searchResults = useMemo(() => {
    if (!searchQuery || searchQuery.trim().length < 2) return []
    const q = searchQuery.toLowerCase().trim()
    const results = []
    enrichedRooms.forEach(room => {
      room.tables.forEach(t => {
        if (!t.assignedOrderId && !t.manualReservation) return
        if (t.assignedClient && t.assignedClient.toLowerCase().includes(q)) {
          results.push({ table: t, room, matchType: 'client' })
        }
      })
    })
    orders.forEach(o => {
      if (o.type !== 'reservation') return
      const matchName = o.client && o.client.toLowerCase().includes(q)
      const matchNum = o.numeroCommande && o.numeroCommande.toLowerCase().includes(q)
      if (matchName || matchNum) {
        if (results.find(r => r.table?.assignedOrderId === o.id)) return
        const tableNum = o.tableNumber
        let foundTable = null
        let foundRoom = null
        if (tableNum) {
          enrichedRooms.forEach(room => {
            room.tables.forEach(t => {
              if (String(t.number) === String(tableNum)) {
                foundTable = t
                foundRoom = room
              }
            })
          })
        }
        results.push({ order: o, table: foundTable, room: foundRoom, matchType: matchNum ? 'numero' : 'client' })
      }
    })
    return results.slice(0, 10)
  }, [searchQuery, enrichedRooms, orders])

  const handleSearchResultClick = (result) => {
    setSearchQuery('')
    setSearchFocused(false)
    if (result.room) {
      setActiveRoomId(result.room.id)
    }
    if (result.table) {
      if (blinkTimerRef.current) clearTimeout(blinkTimerRef.current)
      setBlinkingTableId(result.table.id)
      blinkTimerRef.current = setTimeout(() => {
        setBlinkingTableId(null)
      }, 7000)
      setTimeout(() => {
        setSelectedTable(result.table)
      }, 500)
    }
  }

  useEffect(() => {
    return () => {
      if (blinkTimerRef.current) clearTimeout(blinkTimerRef.current)
    }
  }, [])

  const handleTableClick = (table) => {
    setSelectedTable(table)
  }

  const handleAction = (action, table) => {
    if (action === 'reserve_manual') {
      setSelectedTable(null)
      setManualReserveTable(table)
      return
    }
    if (action === 'open_order_modal' && onOpenOrderModal) {
      onOpenOrderModal(table.orderId)
      return
    }
    setSelectedTable(null)
    if (onTableAction) onTableAction(action, table, activeRoom)
  }

  const handleManualReserveConfirm = (reservationData) => {
    if (onTableAction) {
      onTableAction('reserve_manual', { ...manualReserveTable, manualReservation: reservationData }, activeRoom)
    }
    setManualReserveTable(null)
  }

  const handleZoomIn = () => setZoom(z => Math.min(z + 0.2, 3))
  const handleZoomOut = () => setZoom(z => Math.max(z - 0.2, 0.4))
  const handleZoomReset = () => { setZoom(1); setPan({ x: 0, y: 0 }) }

  const handleWheel = useCallback((e) => {
    if (e.ctrlKey || e.metaKey) {
      e.preventDefault()
      const delta = e.deltaY > 0 ? -0.1 : 0.1
      setZoom(z => Math.min(Math.max(z + delta, 0.4), 3))
    }
  }, [])

  const handlePointerDown = useCallback((e) => {
    if (e.target.closest('.fpv-table')) return
    setIsPanning(true)
    setPanStart({ x: e.clientX - pan.x, y: e.clientY - pan.y })
  }, [pan])

  const handlePointerMove = useCallback((e) => {
    if (!isPanning) return
    setPan({ x: e.clientX - panStart.x, y: e.clientY - panStart.y })
  }, [isPanning, panStart])

  const handlePointerUp = useCallback(() => {
    setIsPanning(false)
  }, [])

  useEffect(() => {
    const el = canvasRef.current
    if (!el) return
    el.addEventListener('wheel', handleWheel, { passive: false })
    return () => el.removeEventListener('wheel', handleWheel)
  }, [handleWheel])

  const dateLabel = new Date(effectiveDate + 'T00:00:00').toLocaleDateString('fr-FR', { day: 'numeric', month: 'short', year: 'numeric' })
  const timeLabel = effectiveTime

  if (!activeRoom) return <div className="fpv-empty">Aucune salle configurée</div>

  return (
    <div className="fpv-container">
      <div className="fpv-header">
        <div className="fpv-header-top">
          <div className="fpv-header-row">
            <div className="fpv-room-tabs" ref={roomTabsRef}>
              {rooms.map(r => (
                <button
                  key={r.id}
                  className={`fpv-room-tab ${r.id === activeRoomId ? 'active' : ''}`}
                  onClick={() => { setActiveRoomId(r.id); setSelectedTable(null) }}
                >
                  {r.name}
                </button>
              ))}
            </div>
          </div>

          <div className="fpv-header-actions">
            <div className="fpv-nav-group">
              <button className="fpv-nav-arrow" onClick={() => onPlanDateChange(addDays(effectiveDate, -1))}>
                <ChevronLeft size={16} />
              </button>
              <button className="fpv-filter-btn" onClick={() => setShowDatePicker(true)}>
                <CalendarDays size={14} />
                <span>{dateLabel}</span>
                <ChevronDown size={12} />
              </button>
              <button className="fpv-nav-arrow" onClick={() => onPlanDateChange(addDays(effectiveDate, 1))}>
                <ChevronRight size={16} />
              </button>
            </div>
            <div className="fpv-nav-group">
              <button className="fpv-nav-arrow" onClick={() => onPlanTimeChange(stepTimeSlot(effectiveTime, -1))}>
                <ChevronLeft size={16} />
              </button>
              <button className="fpv-filter-btn" onClick={() => setShowTimePicker(true)}>
                <Clock size={14} />
                <span>{timeLabel}</span>
                <ChevronDown size={12} />
              </button>
              <button className="fpv-nav-arrow" onClick={() => onPlanTimeChange(stepTimeSlot(effectiveTime, 1))}>
                <ChevronRight size={16} />
              </button>
            </div>
            {onNavigateToReservations && (
              <button className="fpv-list-btn" onClick={onNavigateToReservations}>
                <List size={14} />
                <span>Vue liste réservations</span>
              </button>
            )}
          </div>
        </div>

        {assignMode && assignOrder && (
          <div className="fpv-assign-banner">
            <span>Assigner une table pour : <strong>{assignOrder.client}</strong> ({assignOrder.nombrePersonnes || '?'} convives)</span>
            {onBack && <button className="fpv-cancel-assign" onClick={onBack}>Annuler</button>}
          </div>
        )}

        {!assignMode && (
          <div className="fpv-search-bar">
            <div className="fpv-search-wrap">
              <Search size={14} className="fpv-search-icon" />
              <input
                className="fpv-search-input"
                type="text"
                placeholder="Rechercher par nom, prénom ou n° commande..."
                value={searchQuery}
                onChange={e => setSearchQuery(e.target.value)}
                onFocus={() => setSearchFocused(true)}
                onBlur={() => setTimeout(() => setSearchFocused(false), 200)}
              />
              {searchFocused && searchQuery.trim().length >= 2 && (
                <div className="fpv-search-results">
                  {searchResults.length > 0 ? searchResults.map((result, idx) => {
                    const name = result.table?.assignedClient || result.order?.client || '?'
                    const orderNum = result.order?.numeroCommande || (result.table?.assignedOrderId ? orders.find(o => o.id === result.table.assignedOrderId)?.numeroCommande : null) || '—'
                    const tableNum = result.table?.number || result.order?.tableNumber || '—'
                    const roomName = result.room?.name || '—'
                    const dateStr = result.order?.dateService || '—'
                    const timeStr = result.order?.heure || '—'
                    return (
                      <div key={idx} className="fpv-search-result-card" onMouseDown={() => handleSearchResultClick(result)}>
                        <span className="fpv-search-result-name">{name}</span>
                        <div className="fpv-search-result-meta">
                          <span><MapPin size={11} /> Table {tableNum} · {roomName}</span>
                          <span><CalendarDays size={11} /> {dateStr} à {timeStr}</span>
                          <span>#{orderNum}</span>
                        </div>
                      </div>
                    )
                  }) : (
                    <div className="fpv-search-no-results">Aucun résultat</div>
                  )}
                </div>
              )}
            </div>
          </div>
        )}
      </div>

      <div className="fpv-legend">
        <div className="fpv-legend-row">
          {Object.entries(PIN_STATUSES).map(([key, val]) => (
            <span key={key} className="fpv-legend-item">
              <span className="fpv-legend-dot" style={{ background: (pinColors || {})[key] || val.color }} />
              {val.label}
            </span>
          ))}
        </div>
        <div className="fpv-capacity-chips">
          {getTableCountsByCapacity.map(c => (
            <span key={c.key} className="fpv-cap-chip">
              {c.key}: <strong>{c.available}</strong>/{c.total}
            </span>
          ))}
        </div>
      </div>

      <div
        ref={canvasRef}
        className="fpv-canvas"
        style={{
          background: activeRoom.bgColor || '#F5E6D3',
          position: 'relative',
          minHeight: 500,
          overflow: 'hidden',
          cursor: isPanning ? 'grabbing' : 'grab',
        }}
        onPointerDown={handlePointerDown}
        onPointerMove={handlePointerMove}
        onPointerUp={handlePointerUp}
        onPointerLeave={handlePointerUp}
      >
        <div className="fpv-zoom-controls">
          <button className="fpv-zoom-btn" onClick={handleZoomIn}><ZoomIn size={16} /></button>
          <span className="fpv-zoom-level">{Math.round(zoom * 100)}%</span>
          <button className="fpv-zoom-btn" onClick={handleZoomOut}><ZoomOut size={16} /></button>
          <button className="fpv-zoom-btn" onClick={handleZoomReset}><Maximize size={14} /></button>
        </div>

        <div
          className="fpv-transform-layer"
          style={{
            transform: `translate(${pan.x}px, ${pan.y}px) scale(${zoom})`,
            transformOrigin: '0 0',
            position: 'relative',
            width: '100%',
            height: '100%',
            minWidth: 800,
            minHeight: 500,
          }}
        >
          {activeRoom.bgImage && (
            <img src={activeRoom.bgImage} className="fpv-bg-image" alt="" />
          )}

          {activeRoom.decorations?.map(d => (
            <div
              key={d.id}
              className="fpv-deco"
              style={{
                position: 'absolute',
                left: d.x, top: d.y,
                width: d.width || 40, height: d.height || 40,
                transform: `rotate(${d.rotation || 0}deg)`,
                background: d.color || '#8B4513',
                borderRadius: d.shape === 'circle' ? '50%' : 4,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                fontSize: 10, color: '#fff', opacity: 0.7,
                pointerEvents: 'none',
              }}
            >
              {d.label || d.type}
            </div>
          ))}

          {activeRoom.tables.map(t => {
            const stateColor = (tableColors || {})[t.tableState] || TABLE_STATES[t.tableState]?.color || '#999'
            const pinColor = (pinColors || {})[t.pinStatus] || PIN_STATUSES[t.pinStatus]?.color || '#999'
            const w = t.width || t.size || 80
            const h = t.height || t.size || 80
            const isCircle = t.shape === 'circle'
            const isAssignable = assignMode && (t.tableState === 'disponible' || t.pinStatus === 'libre_bientot') && t.pinStatus !== 'bloquee'
            const capacityOk = assignOrder ? (assignOrder.nombrePersonnes || 1) <= (t.capacity + 1) : true
            const isBlinking = blinkingTableId === t.id

            return (
              <div
                key={t.id}
                className={`fpv-table ${isAssignable ? 'fpv-table-assignable' : ''} ${isAssignable && !capacityOk ? 'fpv-table-too-small' : ''} ${isBlinking ? 'fpv-table-blinking' : ''}`}
                style={{
                  position: 'absolute',
                  left: t.x, top: t.y,
                  width: w, height: h,
                  transform: `rotate(${t.rotation || 0}deg)`,
                  cursor: 'pointer',
                }}
                onClick={() => handleTableClick(t)}
              >
                <ChairsAroundTableOp table={t} />
                <div
                  className="fpv-table-surface"
                  style={{
                    width: '100%', height: '100%',
                    background: stateColor,
                    borderRadius: isCircle ? '50%' : 8,
                    border: `3px solid ${stateColor}`,
                    display: 'flex', flexDirection: 'column',
                    alignItems: 'center', justifyContent: 'center',
                    position: 'relative',
                    opacity: t.tableState === 'bloquee' ? 0.5 : 1,
                  }}
                >
                  <div className="fpv-pin-dot" style={{ background: pinColor, position: 'absolute', top: -6, right: -6, width: 18, height: 18, borderRadius: '50%', border: '2.5px solid #fff', boxShadow: '0 1px 4px rgba(0,0,0,0.3)' }} />
                  <span style={{ color: '#fff', fontWeight: 700, fontSize: 11, lineHeight: 1.1, textAlign: 'center' }}>{t.name || `T${t.number}`}</span>
                  {t.assignedClient && (t.pinStatus === 'occupee' || t.pinStatus === 'libre_bientot' || t.pinStatus === 'reservee') ? (
                    <>
                      <span style={{ color: '#fff', fontSize: 9, opacity: 0.95, fontWeight: 600, textAlign: 'center', lineHeight: 1.1, maxWidth: '90%', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                        {t.assignedClient}
                      </span>
                      <span style={{ color: '#FFE082', fontSize: 10, fontWeight: 700 }}>
                        {t.convives || '?'}/{t.capacity}
                      </span>
                      {t.groupOrders && (
                        <span style={{ color: '#fff', fontSize: 8, opacity: 0.8, fontStyle: 'italic' }}>Groupe</span>
                      )}
                    </>
                  ) : (
                    <span style={{ color: '#fff', fontSize: 10, opacity: 0.9 }}>{t.capacity} pl.</span>
                  )}
                </div>
                {t.serviceStartedAt && (
                  <div className="fpv-table-timer-wrap" style={{ transform: `rotate(${-(t.rotation || 0)}deg)` }}>
                    <TableTimer startedAt={t.serviceStartedAt} durationMin={t.serviceDurationMin || 45} extraMin={t.serviceExtraMin || 0} />
                  </div>
                )}
              </div>
            )
          })}
        </div>
      </div>

      {selectedTable && (
        <TableActionPopup
          table={selectedTable}
          onClose={() => setSelectedTable(null)}
          onAction={handleAction}
          assignMode={assignMode}
          assignOrder={assignOrder}
          tableColors={tableColors}
          pinColors={pinColors}
          orders={orders}
          planDateFilter={planDateFilter}
          planTimeFilter={planTimeFilter}
          onOpenOrderModal={onOpenOrderModal}
        />
      )}

      {showDatePicker && (
        <PlanDatePicker
          value={planDateFilter}
          onChange={onPlanDateChange}
          onClose={() => setShowDatePicker(false)}
        />
      )}

      {showTimePicker && (
        <PlanTimePicker
          value={planTimeFilter}
          onChange={onPlanTimeChange}
          onClose={() => setShowTimePicker(false)}
        />
      )}

      {manualReserveTable && (
        <ManualReservationPopup
          table={manualReserveTable}
          onConfirm={handleManualReserveConfirm}
          onClose={() => setManualReserveTable(null)}
          planDateFilter={planDateFilter}
          planTimeFilter={planTimeFilter}
        />
      )}
    </div>
  )
}

export default FloorPlanViewer
