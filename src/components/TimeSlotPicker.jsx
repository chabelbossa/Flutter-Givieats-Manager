import React, { useState, useRef, useEffect } from 'react'
import { ChevronLeft, Clock } from 'lucide-react'
import './TimeSlotPicker.css'

const DELIVERY_TIME_SLOTS = {
  'PETIT DÉJEUNER': [
    '09:00', '09:30',
    '10:00', '10:30',
  ],
  'DÉJEUNER': [
    '11:00', '11:30',
    '12:00', '12:30',
    '13:00', '13:30',
    '14:00', '14:30',
    '15:00', '15:30',
  ],
  'HAPPY HOUR': [
    '16:00', '16:30',
    '17:00', '17:30',
  ],
  'DÎNER': [
    '18:00', '18:30',
    '19:00', '19:30',
    '20:00', '20:30',
    '21:00', '21:30',
  ],
}

function TimeSlotPicker({ selectedSlots, onSlotsChange }) {
  const [open, setOpen] = useState(false)
  const ref = useRef(null)

  useEffect(() => {
    function handleClick(e) {
      if (ref.current && !ref.current.contains(e.target)) setOpen(false)
    }
    document.addEventListener('mousedown', handleClick)
    return () => document.removeEventListener('mousedown', handleClick)
  }, [])

  const toggleSlot = (slot) => {
    if (selectedSlots.includes(slot)) {
      onSlotsChange(selectedSlots.filter(s => s !== slot))
    } else {
      onSlotsChange([...selectedSlots, slot])
    }
  }

  const label = selectedSlots.length === 0
    ? 'Toutes les heures'
    : selectedSlots.length === 1
      ? selectedSlots[0]
      : `${selectedSlots.length} créneaux`

  return (
    <div className="timeslot-picker" ref={ref}>
      <button className="timeslot-trigger" onClick={() => setOpen(!open)}>
        <Clock size={14} />
        <span>{label}</span>
      </button>

      {open && (
        <div className="timeslot-panel">
          <div className="timeslot-header">
            <button className="timeslot-back" onClick={() => setOpen(false)}>
              <ChevronLeft size={18} />
            </button>
            <div className="timeslot-header-text">
              <span className="timeslot-title">Choisir une heure ou une tranche d'heure</span>
              <span className="timeslot-subtitle">Cliquez un par un sur les heures souhaitées pour filtrer</span>
            </div>
          </div>

          <div className="timeslot-sections">
            {Object.entries(DELIVERY_TIME_SLOTS).map(([period, slots]) => (
              <div className="timeslot-section" key={period}>
                <span className="timeslot-period-label">{period}</span>
                <div className="timeslot-grid">
                  {slots.map(slot => (
                    <button
                      key={slot}
                      className={`timeslot-btn ${selectedSlots.includes(slot) ? 'selected' : ''}`}
                      onClick={() => toggleSlot(slot)}
                    >
                      {slot}
                    </button>
                  ))}
                </div>
              </div>
            ))}
          </div>

          {selectedSlots.length > 0 && (
            <button className="timeslot-clear" onClick={() => onSlotsChange([])}>
              Effacer la sélection
            </button>
          )}
        </div>
      )}
    </div>
  )
}

export default TimeSlotPicker
