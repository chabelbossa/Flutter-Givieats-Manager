import React, { useState } from 'react'
import { X } from 'lucide-react'
import { TABLE_STATES, PIN_STATUSES } from '../../data/tables'

function ColorConfigPopup({ tableColors, pinColors, onSave, onClose }) {
  const [tColors, setTColors] = useState({ ...tableColors })
  const [pColors, setPColors] = useState({ ...pinColors })

  return (
    <div className="fp-popup-overlay" onClick={onClose}>
      <div className="fp-popup" onClick={e => e.stopPropagation()} style={{ maxWidth: 580 }}>
        <div className="fp-popup-header">
          <div>
            <h3>Charte graphique plan de table</h3>
            <p style={{ margin: '4px 0 0', fontSize: 13, color: 'var(--text-muted)' }}>Code couleur des tables</p>
          </div>
          <button className="fp-popup-close" onClick={onClose}><X size={20} /></button>
        </div>
        <div className="fp-popup-body">
          <div className="color-config-section">
            <h4 className="color-config-title">Tables (états principaux)</h4>
            <div className="color-config-grid">
              {Object.entries(TABLE_STATES).map(([key, val]) => (
                <div className="color-config-item" key={key}>
                  <span className="color-config-label">{val.label}</span>
                  <div className="color-config-right">
                    <input
                      type="color"
                      value={tColors[key]}
                      onChange={e => setTColors(prev => ({ ...prev, [key]: e.target.value }))}
                      className="color-input"
                    />
                    <span className="color-config-badge" style={{ background: tColors[key] }}>
                      {val.label}
                    </span>
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="color-config-divider" />

          <div className="color-config-section">
            <h4 className="color-config-title">Code couleur des pins</h4>
            <div className="color-config-grid">
              {Object.entries(PIN_STATUSES).map(([key, val]) => (
                <div className="color-config-item" key={key}>
                  <span className="color-config-label">{val.label}</span>
                  <div className="color-config-right">
                    <input
                      type="color"
                      value={pColors[key]}
                      onChange={e => setPColors(prev => ({ ...prev, [key]: e.target.value }))}
                      className="color-input"
                    />
                    <span className="color-config-badge" style={{ background: pColors[key] }}>
                      {val.label}
                    </span>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
        <div className="fp-popup-footer">
          <button className="fp-btn-cancel" onClick={onClose}>Annuler</button>
          <button className="fp-btn-primary" onClick={() => { onSave(tColors, pColors); onClose() }}>Enregistrer</button>
        </div>
      </div>
    </div>
  )
}

export default ColorConfigPopup
