import React, { useState, useRef, useEffect } from 'react'
import { X, ChevronDown, ChevronUp } from 'lucide-react'
import './ExportPopup.css'

const periodOptions = [
  { key: 'aujourd_hui', label: "Aujourd'hui" },
  { key: 'cette_semaine', label: 'Cette semaine' },
  { key: 'ce_mois', label: 'Ce mois-ci' },
  { key: 'cette_annee', label: 'Cette année' },
  { key: 'date_personnalisee', label: 'Date personnalisée' },
]

function ExportPopup({ onClose }) {
  const [types, setTypes] = useState({ livraisons: true, emporter: false, reservations: false })
  const [period, setPeriod] = useState('ce_mois')
  const [periodOpen, setPeriodOpen] = useState(false)
  const periodRef = useRef(null)

  useEffect(() => {
    function handleClick(e) {
      if (periodRef.current && !periodRef.current.contains(e.target)) setPeriodOpen(false)
    }
    document.addEventListener('mousedown', handleClick)
    return () => document.removeEventListener('mousedown', handleClick)
  }, [])

  const toggleType = (key) => {
    setTypes(prev => ({ ...prev, [key]: !prev[key] }))
  }

  const selectedPeriod = periodOptions.find(o => o.key === period)

  const handleExport = () => {
    onClose()
  }

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="export-popup-container" onClick={e => e.stopPropagation()}>
        <button className="export-popup-close" onClick={onClose}>
          <X size={24} />
        </button>

        <h2 className="export-popup-title">Exporter l'historique des commandes</h2>

        <div className="export-popup-body">
          <div className="export-popup-section">
            <h3 className="export-section-title">Type de commandes</h3>
            <div className="export-checkboxes">
              <label className={`export-checkbox-label ${types.livraisons ? 'checked' : ''}`} onClick={() => toggleType('livraisons')}>
                <div className={`export-checkbox ${types.livraisons ? 'checked' : ''}`}>
                  {types.livraisons && <span className="check-mark">✓</span>}
                </div>
                <span>Livraisons</span>
              </label>
              <label className={`export-checkbox-label ${types.emporter ? 'checked' : ''}`} onClick={() => toggleType('emporter')}>
                <div className={`export-checkbox ${types.emporter ? 'checked' : ''}`}>
                  {types.emporter && <span className="check-mark">✓</span>}
                </div>
                <span>A emporter</span>
              </label>
              <label className={`export-checkbox-label ${types.reservations ? 'checked' : ''}`} onClick={() => toggleType('reservations')}>
                <div className={`export-checkbox ${types.reservations ? 'checked' : ''}`}>
                  {types.reservations && <span className="check-mark">✓</span>}
                </div>
                <span>Réservations</span>
              </label>
            </div>
          </div>

          <div className="export-popup-section">
            <h3 className="export-section-title">Période</h3>
            <div className="export-period-dropdown" ref={periodRef}>
              <button className="export-period-btn" onClick={() => setPeriodOpen(!periodOpen)}>
                <span>{selectedPeriod?.label || 'Ce mois-ci'}</span>
                {periodOpen ? <ChevronUp size={16} /> : <ChevronDown size={16} />}
              </button>
              {periodOpen && (
                <div className="export-period-menu">
                  {periodOptions.map(opt => (
                    <button
                      key={opt.key}
                      className={`export-period-item ${period === opt.key ? 'active' : ''}`}
                      onClick={() => { setPeriod(opt.key); setPeriodOpen(false) }}
                    >
                      {opt.label}
                    </button>
                  ))}
                </div>
              )}
            </div>
          </div>
        </div>

        <button className="export-submit-btn" onClick={handleExport}>
          Exporter au format CSV
        </button>
      </div>
    </div>
  )
}

export default ExportPopup
