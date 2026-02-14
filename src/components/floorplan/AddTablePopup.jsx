import React, { useState, useEffect, useCallback } from 'react'
import { X, Trash2, Users, QrCode, Copy, Accessibility, RotateCcw, RotateCw } from 'lucide-react'
import { TABLE_SHAPES, TABLE_STATES, PIN_STATUSES } from '../../data/tables'

function AddTablePopup({ onClose, onAdd, existingTable, tableColors, pinColors, allTableNumbers, allRooms, onLiveUpdate, onOpenQR }) {
  const isEdit = !!existingTable
  const [number, setNumber] = useState(String(existingTable?.number || ''))
  const [capacity, setCapacity] = useState(String(existingTable?.capacity || '4'))
  const [shape, setShape] = useState(existingTable?.shape || 'circle')
  const [width, setWidth] = useState(existingTable?.width || 80)
  const [height, setHeight] = useState(existingTable?.height || 80)
  const [rotation, setRotation] = useState(existingTable?.rotation || 0)
  const [posX, setPosX] = useState(existingTable?.x || Math.floor(100 + Math.random() * 300))
  const [posY, setPosY] = useState(existingTable?.y || Math.floor(100 + Math.random() * 200))
  const [tableState, setTableState] = useState(existingTable?.tableState || 'disponible')
  const [pinStatus, setPinStatus] = useState(existingTable?.pinStatus || 'libre')
  const [pmr, setPmr] = useState(existingTable?.pmr || false)
  const [numberError, setNumberError] = useState('')

  const resolvedTableColors = tableColors || {}
  const resolvedPinColors = pinColors || {}

  const getTableColor = (state) => resolvedTableColors[state] || TABLE_STATES[state]?.color || '#9E9E9E'
  const getPinColor = (status) => resolvedPinColors[status] || PIN_STATUSES[status]?.color || '#9E9E9E'

  const tableName = number ? `Table ${number}` : 'Table'

  const buildTable = useCallback(() => {
    const w = shape === 'circle' ? width : parseInt(width) || 80
    const h = shape === 'circle' ? width : parseInt(height) || 80
    return {
      id: existingTable?.id || `t-${Date.now()}`,
      name: tableName,
      number: parseInt(number) || 0,
      capacity: parseInt(capacity) || 4,
      shape,
      x: posX,
      y: posY,
      tableState,
      pinStatus,
      size: Math.max(w, h),
      width: w,
      height: h,
      rotation,
      pmr,
    }
  }, [number, capacity, shape, width, height, rotation, posX, posY, tableState, pinStatus, pmr, existingTable, tableName])

  useEffect(() => {
    if (isEdit && onLiveUpdate) {
      onLiveUpdate(buildTable())
    }
  }, [number, capacity, shape, width, height, rotation, posX, posY, tableState, pinStatus, pmr])

  const validateNumber = (num) => {
    const n = parseInt(num)
    if (!n) { setNumberError(''); return }
    const usedNumbers = (allTableNumbers || []).filter(x => isEdit ? x !== existingTable.number : true)
    if (usedNumbers.includes(n)) {
      setNumberError(`Le numéro ${n} est déjà utilisé`)
    } else {
      setNumberError('')
    }
  }

  const handleNumberChange = (val) => {
    setNumber(val)
    validateNumber(val)
  }

  const handleSubmit = () => {
    if (!number || numberError) return
    onAdd(buildTable())
    onClose()
  }

  const handleDuplicate = () => {
    const usedNumbers = allTableNumbers || []
    let nextNum = 1
    while (usedNumbers.includes(nextNum)) nextNum++
    const dup = {
      ...buildTable(),
      id: `t-${Date.now()}`,
      name: `Table ${nextNum}`,
      number: nextNum,
      x: posX + 30,
      y: posY + 30,
      tableState: 'disponible',
      pinStatus: 'libre',
    }
    onAdd(dup)
  }

  const shapePreview = {
    circle: { borderRadius: '50%', width: 40, height: 40 },
    square: { borderRadius: 6, width: 40, height: 40 },
    rect: { borderRadius: 6, width: 56, height: 36 },
    losange: { borderRadius: 4, width: 32, height: 32, transform: 'rotate(45deg)' },
  }

  const previewW = shape === 'circle' ? Math.min(width, 200) : Math.min(parseInt(width) || 80, 200)
  const previewH = shape === 'circle' ? Math.min(width, 200) : Math.min(parseInt(height) || 80, 150)
  const previewRadius = shape === 'circle' ? '50%' : shape === 'losange' ? 4 : 8
  const previewTransform = shape === 'losange' ? `rotate(${rotation}deg) rotate(45deg)` : `rotate(${rotation}deg)`

  return (
    <div className="fp-popup-overlay" onClick={onClose}>
      <div className="fp-popup table-edit-popup" onClick={e => e.stopPropagation()} style={{ maxWidth: 540 }}>
        <div className="fp-popup-header">
          <h3>{isEdit ? 'Modifier la table' : 'Ajouter une table'}</h3>
          <button className="fp-popup-close" onClick={onClose}><X size={20} /></button>
        </div>
        <div className="fp-popup-body" style={{ maxHeight: '65vh', overflowY: 'auto' }}>

          <label className="fp-field">
            <span>Numéro de la table</span>
            <input
              type="number"
              value={number}
              onChange={e => handleNumberChange(e.target.value)}
              placeholder="Numéro de la table"
              min="1"
              className={numberError ? 'input-error' : ''}
            />
            {numberError && <span className="field-error">{numberError}</span>}
          </label>

          <label className="fp-field">
            <span>Nombre de places</span>
            <input type="number" value={capacity} onChange={e => setCapacity(e.target.value)} min="1" max="30" />
          </label>

          <div className="fp-field">
            <span>Forme :</span>
            <div className="table-shape-row orange-chips">
              {Object.entries(TABLE_SHAPES).map(([key, label]) => (
                <button
                  key={key}
                  className={`shape-chip-orange ${shape === key ? 'active' : ''}`}
                  onClick={() => setShape(key)}
                >
                  {label}
                </button>
              ))}
            </div>
          </div>

          <div className="fp-field">
            <span>Dimensions :</span>
            {shape === 'circle' ? (
              <div>
                <div className="dim-label-row">
                  <span className="dim-label">Diamètre (px)</span>
                  <span className="dim-value">{width}</span>
                </div>
                <input
                  type="range"
                  value={width}
                  onChange={e => { const v = parseInt(e.target.value); setWidth(v); setHeight(v) }}
                  min="30"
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
                    min="30"
                    max="400"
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
                    min="30"
                    max="400"
                    className="slider-purple"
                  />
                </div>
              </div>
            )}
          </div>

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

          <div className="fp-field checkbox-row">
            <label className="fp-checkbox-label">
              <input type="checkbox" checked={pmr} onChange={e => setPmr(e.target.checked)} />
              <Accessibility size={16} />
              <span>Accès PMR</span>
              <span className="pmr-desc">(Accessible aux Personnes à Mobilité Réduite)</span>
            </label>
          </div>

          <div className="fp-field">
            <span>Aperçu</span>
            <div className="deco-preview-box" style={{ position: 'relative' }}>
              <div style={{
                width: previewW,
                height: previewH,
                background: getTableColor(tableState),
                borderRadius: previewRadius,
                transform: previewTransform,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                border: '3px solid #700CBF',
                color: 'white', fontWeight: 700, fontSize: 16,
                flexDirection: 'column', gap: 2,
                position: 'relative',
              }}>
                <div style={shape === 'losange' ? { transform: 'rotate(-45deg)' } : {}}>
                  <div style={{ textDecoration: 'underline', textAlign: 'center' }}>{tableName}</div>
                  <div style={{ fontSize: 11, opacity: 0.9, display: 'flex', alignItems: 'center', gap: 3, justifyContent: 'center' }}>
                    <Users size={11} /> {capacity || 4} places
                  </div>
                </div>
                <div style={{
                  position: 'absolute', top: -5, right: -5,
                  width: 12, height: 12, borderRadius: '50%',
                  background: getPinColor(pinStatus),
                  border: '2px solid white',
                  boxShadow: '0 1px 3px rgba(0,0,0,0.25)',
                }} />
                {pmr && (
                  <div style={{
                    position: 'absolute', bottom: -5, left: -5,
                    width: 16, height: 16, borderRadius: '50%',
                    background: '#3B82F6', border: '2px solid white',
                    display: 'flex', alignItems: 'center', justifyContent: 'center',
                  }}>
                    <Accessibility size={8} color="white" />
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>

        <div className="fp-popup-footer table-popup-footer">
          {isEdit && (
            <button
              className="fp-btn-danger"
              disabled={isEdit && (existingTable.tableState !== 'disponible' || existingTable.pinStatus !== 'libre')}
              title={isEdit && (existingTable.tableState !== 'disponible' || existingTable.pinStatus !== 'libre') ? 'Impossible de supprimer une table qui n\'est pas disponible et libre' : ''}
              onClick={() => {
                if (existingTable.tableState !== 'disponible' || existingTable.pinStatus !== 'libre') return
                onAdd(null); onClose()
              }}
            >
              <Trash2 size={14} /> Supprimer
            </button>
          )}
          {isEdit && onOpenQR && (
            <button className="fp-btn-qr" onClick={() => onOpenQR(buildTable())}>
              <QrCode size={14} /> Générer le QR code
            </button>
          )}
          {isEdit && (
            <button className="fp-btn-duplicate" onClick={() => { handleDuplicate(); onClose() }} title="Dupliquer cette table">
              <Copy size={14} /> Dupliquer
            </button>
          )}
          <div style={{ flex: 1 }} />
          <button className="fp-btn-primary" onClick={handleSubmit} disabled={!number || !!numberError}>
            {isEdit ? 'Enregistrer' : 'Ajouter'}
          </button>
        </div>
      </div>
    </div>
  )
}

export default AddTablePopup
