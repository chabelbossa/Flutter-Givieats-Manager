import React, { useState, useRef } from 'react'
import { X, Upload, Trash2 } from 'lucide-react'

const PRESET_COLORS = [
  '#F5E6D3', '#E8D5B7', '#D4E6F1', '#FADBD8', '#D5F5E3',
  '#F9E79F', '#E8DAEF', '#D6DBDF', '#F5CBA7', '#AED6F1',
  '#ABEBC6', '#F1948A', '#BB8FCE', '#85C1E9', '#82E0AA'
]

function RoomForm({ room, onClose, onSave }) {
  const [name, setName] = useState(room?.name || '')
  const [bgColor, setBgColor] = useState(room?.bgColor || '#F5E6D3')
  const [bgImage, setBgImage] = useState(room?.bgImage || null)
  const [bgMode, setBgMode] = useState(room?.bgImage ? 'image' : 'color')
  const fileRef = useRef(null)

  const handleImageUpload = (e) => {
    const file = e.target.files?.[0]
    if (!file) return
    const reader = new FileReader()
    reader.onload = (ev) => {
      setBgImage(ev.target.result)
      setBgMode('image')
    }
    reader.readAsDataURL(file)
  }

  const handleSave = () => {
    if (!name.trim()) return
    onSave({
      id: room?.id || `room-${Date.now()}`,
      name: name.trim(),
      bgColor,
      bgImage: bgMode === 'image' ? bgImage : null,
      tables: room?.tables || [],
      decorations: room?.decorations || [],
    })
    onClose()
  }

  return (
    <div className="fp-popup-overlay" onClick={onClose}>
      <div className="fp-popup" onClick={e => e.stopPropagation()} style={{ maxWidth: 520 }}>
        <div className="fp-popup-header">
          <h3>{room ? 'Modifier la salle' : 'Ajouter une nouvelle salle'}</h3>
          <button className="fp-popup-close" onClick={onClose}><X size={20} /></button>
        </div>
        <div className="fp-popup-body">
          <label className="fp-field">
            <span>Nom</span>
            <input value={name} onChange={e => setName(e.target.value)} placeholder="Ex: Terasse" />
          </label>

          <div className="fp-field">
            <span>Couleurs de fond de la salle</span>
            <p className="fp-field-hint">Sélectionnez une couleur disponible</p>
            <div className="room-bg-mode">
              <label className="room-bg-radio">
                <input type="radio" checked={bgMode === 'color'} onChange={() => setBgMode('color')} />
                <span>Couleur</span>
              </label>
            </div>
            <div className="room-color-presets">
              {PRESET_COLORS.map(c => (
                <button
                  key={c}
                  className={`room-color-swatch ${bgColor === c && bgMode === 'color' ? 'active' : ''}`}
                  style={{ background: c }}
                  onClick={() => { setBgColor(c); setBgMode('color') }}
                />
              ))}
              <div className="room-color-custom">
                <input
                  type="color"
                  value={bgColor}
                  onChange={e => { setBgColor(e.target.value); setBgMode('color') }}
                  className="room-color-input-native"
                />
              </div>
            </div>
          </div>

          <div className="fp-field">
            <span>Image de fond du plan</span>
            <div className="room-bg-mode">
              <label className="room-bg-radio">
                <input type="radio" checked={bgMode === 'image'} onChange={() => setBgMode('image')} />
                <span>Image</span>
              </label>
            </div>
            <div
              className="room-image-upload"
              onClick={() => fileRef.current?.click()}
            >
              {bgImage ? (
                <div className="room-image-preview">
                  <img src={bgImage} alt="Fond" />
                  <button className="room-image-remove" onClick={(e) => { e.stopPropagation(); setBgImage(null); setBgMode('color') }}>
                    <Trash2 size={14} />
                  </button>
                </div>
              ) : (
                <div className="room-image-placeholder">
                  <Upload size={24} />
                  <span>Cliquez pour télécharger</span>
                </div>
              )}
            </div>
            <input
              ref={fileRef}
              type="file"
              accept="image/*"
              style={{ display: 'none' }}
              onChange={handleImageUpload}
            />
          </div>
        </div>
        <div className="fp-popup-footer">
          <button className="fp-btn-cancel" onClick={onClose}>Annuler</button>
          <button className="fp-btn-primary" onClick={handleSave} disabled={!name.trim()}>Enregistrer</button>
        </div>
      </div>
    </div>
  )
}

export default RoomForm
