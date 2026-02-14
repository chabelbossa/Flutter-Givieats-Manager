import React, { useState, useEffect, useCallback } from 'react'
import { X, Trash2, RotateCcw, RotateCw } from 'lucide-react'
import { DECORATION_TYPES } from '../../data/tables'

const DECO_SHAPES = { circle: 'Cercle', square: 'Carré', rect: 'Rectangle' }

function AddDecoPopup({ onClose, onAdd, existingDeco, onLiveUpdate }) {
  const isEdit = !!existingDeco
  const [type, setType] = useState(existingDeco?.type || DECORATION_TYPES[0].key)
  const [label, setLabel] = useState(existingDeco?.label || '')
  const [shape, setShape] = useState(existingDeco?.shape || 'rect')
  const [width, setWidth] = useState(existingDeco?.width || 80)
  const [height, setHeight] = useState(existingDeco?.height || 120)
  const [color, setColor] = useState(existingDeco?.color || '#0CC054')
  const [rotation, setRotation] = useState(existingDeco?.rotation || 0)
  const [posX, setPosX] = useState(existingDeco?.x || Math.floor(100 + Math.random() * 300))
  const [posY, setPosY] = useState(existingDeco?.y || Math.floor(100 + Math.random() * 200))

  const selectedType = DECORATION_TYPES.find(d => d.key === type)

  const buildDeco = useCallback(() => {
    const w = shape === 'circle' ? width : parseInt(width) || 80
    const h = shape === 'circle' ? width : parseInt(height) || 120
    return {
      id: existingDeco?.id || `d-${Date.now()}`,
      type,
      label: label.trim() || selectedType?.label || 'Élément',
      shape,
      width: w,
      height: h,
      color,
      rotation: parseInt(rotation) || 0,
      x: parseInt(posX) || 200,
      y: parseInt(posY) || 200,
    }
  }, [type, label, shape, width, height, color, rotation, posX, posY, existingDeco, selectedType])

  useEffect(() => {
    if (isEdit && onLiveUpdate) {
      onLiveUpdate(buildDeco())
    }
  }, [type, label, shape, width, height, color, rotation, posX, posY])

  const handleSave = () => {
    onAdd(buildDeco())
    onClose()
  }

  const rawW = shape === 'circle' ? width : parseInt(width) || 80
  const rawH = shape === 'circle' ? width : shape === 'square' ? rawW : parseInt(height) || 120
  const previewW = Math.min(rawW, 200)
  const previewH = shape === 'square' ? previewW : Math.min(rawH, 150)
  const previewRadius = shape === 'circle' ? '50%' : shape === 'square' ? 8 : 6

  return (
    <div className="fp-popup-overlay" onClick={onClose}>
      <div className="fp-popup table-edit-popup" onClick={e => e.stopPropagation()} style={{ maxWidth: 540 }}>
        <div className="fp-popup-header">
          <h3>{isEdit ? 'Modifier la décoration' : 'Ajouter un élément décoratif'}</h3>
          <button className="fp-popup-close" onClick={onClose}><X size={20} /></button>
        </div>
        <div className="fp-popup-body" style={{ maxHeight: '65vh', overflowY: 'auto' }}>
          <div className="fp-field">
            <span>Type d'élément</span>
            <div className="deco-type-grid">
              {DECORATION_TYPES.map(d => (
                <button
                  key={d.key}
                  className={`deco-type-btn ${type === d.key ? 'active' : ''}`}
                  onClick={() => { setType(d.key); if (!label) setLabel(d.label) }}
                >
                  <span className="deco-type-emoji">{d.emoji}</span>
                  <span className="deco-type-label">{d.label}</span>
                </button>
              ))}
            </div>
          </div>

          <label className="fp-field">
            <span>Nom / Label</span>
            <input value={label} onChange={e => setLabel(e.target.value)} placeholder="Ex: Entrée principale, Mur séparation..." />
          </label>

          <div className="fp-field">
            <span>Forme :</span>
            <div className="table-shape-row orange-chips">
              {Object.entries(DECO_SHAPES).map(([key, lbl]) => (
                <button
                  key={key}
                  className={`shape-chip-orange ${shape === key ? 'active' : ''}`}
                  onClick={() => setShape(key)}
                >
                  {lbl}
                </button>
              ))}
            </div>
          </div>

          <div className="fp-field">
            <span>Dimensions :</span>
            {shape === 'circle' || shape === 'square' ? (
              <div>
                <div className="dim-label-row">
                  <span className="dim-label">{shape === 'circle' ? 'Diamètre (px)' : 'Taille (px)'}</span>
                  <span className="dim-value">{width}</span>
                </div>
                <input
                  type="range"
                  value={width}
                  onChange={e => { const v = parseInt(e.target.value); setWidth(v); setHeight(v) }}
                  min="20"
                  max="300"
                  className="slider-purple"
                />
              </div>
            ) : (
              <div className="deco-dimensions-row">
                <div style={{ flex: 1 }}>
                  <div className="dim-label-row">
                    <span className="dim-label">Largeur (px)</span>
                    <span className="dim-value">{width}</span>
                  </div>
                  <input
                    type="range"
                    value={width}
                    onChange={e => setWidth(parseInt(e.target.value))}
                    min="20"
                    max="500"
                    className="slider-purple"
                  />
                </div>
                <div style={{ flex: 1 }}>
                  <div className="dim-label-row">
                    <span className="dim-label">Hauteur (px)</span>
                    <span className="dim-value">{height}</span>
                  </div>
                  <input
                    type="range"
                    value={height}
                    onChange={e => setHeight(parseInt(e.target.value))}
                    min="20"
                    max="500"
                    className="slider-purple"
                  />
                </div>
              </div>
            )}
          </div>

          <label className="fp-field">
            <span>Couleur (optionnel)</span>
            <div className="deco-color-row">
              <input type="color" value={color} onChange={e => setColor(e.target.value)} className="color-input" />
              <input
                type="text"
                value={color}
                onChange={e => setColor(e.target.value)}
                className="deco-color-hex"
                placeholder="#0CC054"
              />
            </div>
            <span className="fp-field-hint">Laissez vide pour utiliser le style par défaut selon le type</span>
          </label>

          <div className="fp-field">
            <div className="rotation-header">
              <span>Rotation : {rotation}°</span>
              <div className="rotation-btns">
                <button className="rotation-btn" onClick={() => setRotation(Math.max(0, rotation - 45))} title="-45°">
                  <RotateCcw size={16} />
                </button>
                <button className="rotation-btn" onClick={() => setRotation((rotation + 45) % 360)} title="+45°">
                  <RotateCw size={16} />
                </button>
              </div>
            </div>
            <input
              type="range"
              value={rotation}
              onChange={e => setRotation(parseInt(e.target.value))}
              min="0"
              max="360"
              className="slider-purple"
            />
          </div>

          <div className="fp-field">
            <div className="dim-label-row">
              <span className="dim-label">Position X : {posX}px</span>
            </div>
            <input
              type="range"
              value={posX}
              onChange={e => setPosX(parseInt(e.target.value))}
              min="0"
              max="800"
              className="slider-purple"
            />
          </div>

          <div className="fp-field">
            <div className="dim-label-row">
              <span className="dim-label">Position Y : {posY}px</span>
            </div>
            <input
              type="range"
              value={posY}
              onChange={e => setPosY(parseInt(e.target.value))}
              min="0"
              max="600"
              className="slider-purple"
            />
          </div>

          <div className="fp-field">
            <span>Aperçu</span>
            <div className="deco-preview-box">
              <div
                className="deco-preview-item"
                style={{
                  width: previewW,
                  height: previewH,
                  background: color || '#0CC054',
                  borderRadius: previewRadius,
                  transform: `rotate(${rotation}deg)`,
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  color: 'white',
                  fontWeight: 600,
                  fontSize: 13,
                }}
              >
                <span>{selectedType?.emoji} {label || selectedType?.label || 'Élément'}</span>
              </div>
            </div>
          </div>
        </div>
        <div className="fp-popup-footer">
          {isEdit && (
            <button className="fp-btn-danger" onClick={() => { onAdd(null); onClose() }}>
              <Trash2 size={14} /> Supprimer
            </button>
          )}
          <div style={{ flex: 1 }} />
          <button className="fp-btn-primary" onClick={handleSave}>Enregistrer</button>
        </div>
      </div>
    </div>
  )
}

export default AddDecoPopup
