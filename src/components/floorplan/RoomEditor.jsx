import React, { useState, useRef, useCallback, useEffect } from 'react'
import { ArrowLeft, Plus, Trash2, RotateCw, Maximize2, QrCode, Users, X, Square, ChevronLeft, ChevronRight, Copy, Accessibility, ZoomIn, ZoomOut } from 'lucide-react'
import { TABLE_SHAPES, TABLE_STATES, PIN_STATUSES, DECORATION_TYPES } from '../../data/tables'
import AddTablePopup from './AddTablePopup'
import AddDecoPopup from './AddDecoPopup'
import QRCodeGenerator from './QRCodeGenerator'

function TableShape({ table, selected, onClick, onDoubleClick, onDragStart, tableColors, pinColors, onAction }) {
  const color = tableColors[table.tableState] || TABLE_STATES[table.tableState]?.color || '#9E9E9E'
  const pinColor = pinColors[table.pinStatus] || PIN_STATUSES[table.pinStatus]?.color || '#9E9E9E'
  const pinLabel = PIN_STATUSES[table.pinStatus]?.label || ''
  const w = table.width || table.size || 80
  const h = table.height || table.size || 80

  const getBorderRadius = () => {
    if (table.shape === 'circle') return '50%'
    if (table.shape === 'losange') return 0
    return 8
  }

  const getTransform = () => {
    let t = `rotate(${table.rotation || 0}deg)`
    if (table.shape === 'losange') t += ' rotate(45deg)'
    return t
  }

  const handleActionClick = (e, action) => {
    e.stopPropagation()
    e.preventDefault()
    if (onAction) onAction(action, table)
  }

  return (
    <div
      className={`floor-table ${selected ? 'selected' : ''}`}
      style={{
        position: 'absolute',
        left: table.x,
        top: table.y,
        width: w,
        height: h,
        transform: getTransform(),
        zIndex: selected ? 10 : 1,
      }}
      onClick={(e) => { e.stopPropagation(); onClick(table) }}
      onDoubleClick={(e) => { e.stopPropagation(); if (onDoubleClick) onDoubleClick(table) }}
      onMouseDown={(e) => {
        const target = e.target
        if (target.closest('.table-action-handle')) return
        onDragStart(e, table, 'table')
      }}
      onTouchStart={(e) => {
        const target = e.target
        if (target.closest('.table-action-handle')) return
        onDragStart(e, table, 'table')
      }}
    >
      <div
        className="floor-table-shape"
        style={{
          background: color,
          borderRadius: getBorderRadius(),
          width: '100%',
          height: '100%',
          border: selected ? '3px solid #700CBF' : '2px solid rgba(0,0,0,0.15)',
          position: 'relative',
          overflow: 'visible',
        }}
      >
        <div className="table-inner-content" style={table.shape === 'losange' ? { transform: 'rotate(-45deg)' } : {}}>
          <span className="floor-table-name-label" style={{ textDecoration: 'underline', color: 'white', fontWeight: 700, fontSize: 14 }}>
            {table.name}
          </span>
          {table.clientName && (table.tableState === 'indisponible' || table.pinStatus === 'reservee' || table.pinStatus === 'occupee') ? (
            <>
              <span style={{ color: 'white', fontSize: 11, fontWeight: 600 }}>
                {table.convives || 0}/{table.capacity}
              </span>
              <span style={{ color: 'rgba(255,255,255,0.9)', fontSize: 10, maxWidth: w - 10, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap', textAlign: 'center' }}>
                {table.clientName}
              </span>
            </>
          ) : (
            <>
              <span style={{ display: 'flex', alignItems: 'center', gap: 3, color: 'white', fontSize: 11 }}>
                <Users size={12} /> {table.capacity} places
              </span>
              <span style={{ color: 'rgba(255,255,255,0.7)', fontSize: 10 }}>
                {table.rotation || 0}° | {w}×{h}
              </span>
            </>
          )}
        </div>
      </div>

      <div className="table-pin-badge" style={{
        position: 'absolute',
        top: -7,
        right: -7,
        width: 20,
        height: 20,
        borderRadius: '50%',
        background: pinColor,
        border: '2.5px solid white',
        boxShadow: '0 1px 4px rgba(0,0,0,0.3)',
        zIndex: 20,
      }} title={pinLabel} />

      {table.pmr && (
        <div style={{
          position: 'absolute',
          bottom: -6,
          left: -6,
          width: 18,
          height: 18,
          borderRadius: '50%',
          background: '#3B82F6',
          border: '2px solid white',
          boxShadow: '0 1px 3px rgba(0,0,0,0.25)',
          zIndex: 20,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
        }} title="Accès PMR">
          <Accessibility size={10} color="white" />
        </div>
      )}

      {selected && (
        <>
          <div
            className="table-action-handle delete"
            style={{ position: 'absolute', top: -18, left: -18 }}
            title="Supprimer"
            onClick={(e) => handleActionClick(e, 'delete')}
          >
            <Trash2 size={14} />
          </div>
          <div
            className="table-action-handle rotate"
            style={{ position: 'absolute', top: -18, left: '50%', transform: 'translateX(-50%)' }}
            title="Rotation +45°"
            onClick={(e) => handleActionClick(e, 'rotate')}
          >
            <RotateCw size={14} />
          </div>
          <div
            className="table-action-handle stop-btn"
            style={{ position: 'absolute', top: -18, right: -18 }}
            title="Bloquer/Débloquer"
            onClick={(e) => handleActionClick(e, 'toggle_block')}
          >
            <Square size={12} fill="white" />
          </div>
          <div
            className="table-action-handle qrcode"
            style={{ position: 'absolute', bottom: -18, left: -18 }}
            title="QR Code"
            onClick={(e) => handleActionClick(e, 'qr')}
          >
            <QrCode size={14} />
          </div>
          <div
            className="table-action-handle resize"
            style={{ position: 'absolute', bottom: -18, right: -18, cursor: 'nwse-resize' }}
            title="Redimensionner"
            onMouseDown={(e) => { e.stopPropagation(); e.preventDefault(); if (onAction) onAction('resize_start', table, e) }}
            onTouchStart={(e) => { e.stopPropagation(); if (onAction) onAction('resize_start', table, e) }}
          >
            <Maximize2 size={14} />
          </div>
        </>
      )}
    </div>
  )
}

function DecorationShape({ deco, selected, onClick, onDragStart, onDoubleClick, onAction }) {
  const decoType = DECORATION_TYPES.find(d => d.key === deco.type)
  const w = deco.width || 40
  const h = deco.height || 40
  const decoShape = deco.shape || 'rect'
  const borderRadius = decoShape === 'circle' ? '50%' : decoShape === 'square' ? 8 : 6

  const handleActionClick = (e, action) => {
    e.stopPropagation()
    e.preventDefault()
    if (onAction) onAction(action, deco)
  }

  return (
    <div
      className={`floor-decoration ${selected ? 'selected' : ''}`}
      style={{
        position: 'absolute',
        left: deco.x,
        top: deco.y,
        width: w,
        height: h,
        transform: `rotate(${deco.rotation || 0}deg)`,
        zIndex: selected ? 10 : 2,
      }}
      onClick={(e) => { e.stopPropagation(); onClick(deco) }}
      onDoubleClick={(e) => { e.stopPropagation(); onDoubleClick(deco) }}
      onMouseDown={(e) => {
        if (e.target.closest('.deco-action-handle')) return
        onDragStart(e, deco, 'deco')
      }}
      onTouchStart={(e) => {
        if (e.target.closest('.deco-action-handle')) return
        onDragStart(e, deco, 'deco')
      }}
    >
      <div className="deco-shape" style={{
        width: '100%',
        height: '100%',
        background: deco.color || '#8B7355',
        borderRadius,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexDirection: 'column',
        gap: 2,
        border: selected ? '2px solid #700CBF' : '1px solid rgba(0,0,0,0.1)',
        opacity: 0.85,
      }}>
        <span style={{ fontSize: Math.min(w, h) * 0.4 }}>{decoType?.emoji || '📦'}</span>
        {w > 50 && <span style={{ fontSize: 9, color: 'white', fontWeight: 500, textShadow: '0 1px 2px rgba(0,0,0,0.3)' }}>{deco.label}</span>}
      </div>

      {selected && (
        <>
          <div
            className="deco-action-handle delete"
            style={{ position: 'absolute', top: -18, left: -18 }}
            title="Supprimer"
            onClick={(e) => handleActionClick(e, 'delete')}
          >
            <Trash2 size={14} />
          </div>
          <div
            className="deco-action-handle rotate"
            style={{ position: 'absolute', top: -18, right: -18 }}
            title="Rotation +45°"
            onClick={(e) => handleActionClick(e, 'rotate')}
          >
            <RotateCw size={14} />
          </div>
          <div
            className="deco-action-handle resize"
            style={{ position: 'absolute', bottom: -18, right: -18, cursor: 'nwse-resize' }}
            title="Redimensionner"
            onMouseDown={(e) => { e.stopPropagation(); e.preventDefault(); if (onAction) onAction('resize_start', deco, e) }}
            onTouchStart={(e) => { e.stopPropagation(); if (onAction) onAction('resize_start', deco, e) }}
          >
            <Maximize2 size={14} />
          </div>
        </>
      )}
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

function ChairsAroundTable({ table, tableColors }) {
  const { chairs, chairW, chairH } = computeChairPositions(table)
  if (!chairs.length) return null

  return (
    <>
      {chairs.map((c, i) => (
        <div
          key={i}
          className="table-chair"
          style={{
            position: 'absolute',
            left: c.x,
            top: c.y,
            width: chairW,
            height: chairH,
            borderRadius: `${chairW / 2}px ${chairW / 2}px 0 0`,
            background: '#8B6914',
            border: '1.5px solid #6B5210',
            borderBottom: 'none',
            transform: `rotate(${c.rot}deg)`,
            transformOrigin: 'center bottom',
            pointerEvents: 'none',
          }}
        />
      ))}
    </>
  )
}

function RoomEditor({ room, rooms, onBack, onUpdateRoom, onNavigateRoom, tableColors, pinColors }) {
  const [selectedItem, setSelectedItem] = useState(null)
  const [selectedType, setSelectedType] = useState(null)
  const [showAddTable, setShowAddTable] = useState(false)
  const [showAddDeco, setShowAddDeco] = useState(false)
  const [showEditTable, setShowEditTable] = useState(null)
  const [showEditDeco, setShowEditDeco] = useState(null)
  const [showQR, setShowQR] = useState(null)
  const [zoom, setZoom] = useState(1)
  const floorRef = useRef(null)
  const canvasRef = useRef(null)

  useEffect(() => {
    const el = floorRef.current
    if (!el) return
    const handleWheel = (e) => {
      if (e.ctrlKey || e.metaKey) {
        e.preventDefault()
        setZoom(z => Math.min(3, Math.max(0.3, z + (e.deltaY > 0 ? -0.1 : 0.1))))
      }
    }
    el.addEventListener('wheel', handleWheel, { passive: false })

    let lastDist = 0
    const handleTouchStart = (e) => {
      if (e.touches.length === 2) {
        const dx = e.touches[0].clientX - e.touches[1].clientX
        const dy = e.touches[0].clientY - e.touches[1].clientY
        lastDist = Math.sqrt(dx * dx + dy * dy)
      }
    }
    const handleTouchMove = (e) => {
      if (e.touches.length === 2) {
        e.preventDefault()
        const dx = e.touches[0].clientX - e.touches[1].clientX
        const dy = e.touches[0].clientY - e.touches[1].clientY
        const dist = Math.sqrt(dx * dx + dy * dy)
        if (lastDist > 0) {
          const scale = dist / lastDist
          setZoom(z => Math.min(3, Math.max(0.3, z * scale)))
        }
        lastDist = dist
      }
    }
    el.addEventListener('touchstart', handleTouchStart, { passive: false })
    el.addEventListener('touchmove', handleTouchMove, { passive: false })
    return () => {
      el.removeEventListener('wheel', handleWheel)
      el.removeEventListener('touchstart', handleTouchStart)
      el.removeEventListener('touchmove', handleTouchMove)
    }
  }, [])

  const allRooms = rooms || [room]
  const currentIndex = allRooms.findIndex(r => r.id === room.id)
  const canGoPrev = currentIndex > 0
  const canGoNext = currentIndex < allRooms.length - 1

  const allTableNumbers = allRooms.flatMap(r => r.tables.map(t => t.number))

  const getTableCountsByCapacity = () => {
    const counts = {}
    room.tables.forEach(t => {
      const cap = t.capacity || 1
      if (cap <= 2) counts['solo'] = (counts['solo'] || 0) + 1
      else if (cap <= 4) counts['double'] = (counts['double'] || 0) + 1
      else {
        counts[`${cap} places`] = (counts[`${cap} places`] || 0) + 1
      }
    })
    const base = [
      { key: 'solo', label: 'solo', count: counts['solo'] || 0 },
      { key: 'double', label: 'double', count: counts['double'] || 0 },
    ]
    const extras = Object.entries(counts)
      .filter(([k]) => !['solo', 'double'].includes(k))
      .sort((a, b) => parseInt(a[0]) - parseInt(b[0]))
      .map(([k, v]) => ({ key: k, label: k, count: v }))
    return [...base, ...extras]
  }
  const tableCounts = getTableCountsByCapacity()

  const zoomRef = useRef(zoom)
  zoomRef.current = zoom

  const handleDragStart = useCallback((e, item, type) => {
    e.preventDefault()
    const isTouch = e.type === 'touchstart'
    const startX = isTouch ? e.touches[0].clientX : e.clientX
    const startY = isTouch ? e.touches[0].clientY : e.clientY
    const startItemX = item.x
    const startItemY = item.y

    const handleMove = (ev) => {
      ev.preventDefault()
      const cx = isTouch ? ev.touches[0].clientX : ev.clientX
      const cy = isTouch ? ev.touches[0].clientY : ev.clientY
      const dx = (cx - startX) / zoomRef.current
      const dy = (cy - startY) / zoomRef.current
      const newX = Math.max(0, startItemX + dx)
      const newY = Math.max(0, startItemY + dy)

      if (type === 'table') {
        const newTables = room.tables.map(t => t.id === item.id ? { ...t, x: newX, y: newY } : t)
        onUpdateRoom({ ...room, tables: newTables })
      } else {
        const newDecos = room.decorations.map(d => d.id === item.id ? { ...d, x: newX, y: newY } : d)
        onUpdateRoom({ ...room, decorations: newDecos })
      }
    }

    const handleEnd = () => {
      document.removeEventListener('mousemove', handleMove)
      document.removeEventListener('mouseup', handleEnd)
      document.removeEventListener('touchmove', handleMove)
      document.removeEventListener('touchend', handleEnd)
    }

    document.addEventListener('mousemove', handleMove, { passive: false })
    document.addEventListener('mouseup', handleEnd)
    document.addEventListener('touchmove', handleMove, { passive: false })
    document.addEventListener('touchend', handleEnd)
  }, [room, onUpdateRoom])

  const handleResizeStart = useCallback((table, e) => {
    e.preventDefault()
    const isTouch = e.type === 'touchstart'
    const startX = isTouch ? e.touches[0].clientX : e.clientX
    const startY = isTouch ? e.touches[0].clientY : e.clientY
    const startW = table.width || table.size || 80
    const startH = table.height || table.size || 80

    const handleMove = (ev) => {
      ev.preventDefault()
      const cx = isTouch ? ev.touches[0].clientX : ev.clientX
      const cy = isTouch ? ev.touches[0].clientY : ev.clientY
      const dx = (cx - startX) / zoomRef.current
      const dy = (cy - startY) / zoomRef.current
      const newW = Math.max(40, startW + dx)
      const newH = Math.max(40, startH + dy)

      const newTables = room.tables.map(t =>
        t.id === table.id ? { ...t, width: Math.round(newW), height: Math.round(newH), size: Math.max(Math.round(newW), Math.round(newH)) } : t
      )
      onUpdateRoom({ ...room, tables: newTables })
      setSelectedItem(prev => prev && prev.id === table.id ? { ...prev, width: Math.round(newW), height: Math.round(newH) } : prev)
    }

    const handleEnd = () => {
      document.removeEventListener('mousemove', handleMove)
      document.removeEventListener('mouseup', handleEnd)
      document.removeEventListener('touchmove', handleMove)
      document.removeEventListener('touchend', handleEnd)
    }

    document.addEventListener('mousemove', handleMove, { passive: false })
    document.addEventListener('mouseup', handleEnd)
    document.addEventListener('touchmove', handleMove, { passive: false })
    document.addEventListener('touchend', handleEnd)
  }, [room, onUpdateRoom])

  const getNextAvailableNumber = () => {
    let num = 1
    while (allTableNumbers.includes(num)) num++
    return num
  }

  const handleTableAction = useCallback((action, tableFromHandle, event) => {
    const table = tableFromHandle || (selectedItem && selectedType === 'table' ? room.tables.find(t => t.id === selectedItem.id) : null)
    if (!table) return

    if (action === 'delete') {
      if (table.tableState !== 'disponible' || table.pinStatus !== 'libre') {
        alert('Impossible de supprimer une table qui n\'est pas disponible et libre.')
        return
      }
      if (window.confirm(`Supprimer "${table.name}" ?`)) {
        onUpdateRoom({ ...room, tables: room.tables.filter(t => t.id !== table.id) })
        setSelectedItem(null)
        setSelectedType(null)
      }
    } else if (action === 'rotate') {
      const newRotation = ((table.rotation || 0) + 45) % 360
      onUpdateRoom({ ...room, tables: room.tables.map(t => t.id === table.id ? { ...t, rotation: newRotation } : t) })
      setSelectedItem({ ...table, rotation: newRotation })
    } else if (action === 'qr') {
      setShowQR(table)
    } else if (action === 'edit') {
      setShowEditTable(table)
    } else if (action === 'toggle_block') {
      const newState = table.tableState === 'bloquee' ? 'disponible' : 'bloquee'
      const newPin = newState === 'bloquee' ? 'bloquee' : 'libre'
      onUpdateRoom({ ...room, tables: room.tables.map(t => t.id === table.id ? { ...t, tableState: newState, pinStatus: newPin } : t) })
      setSelectedItem({ ...table, tableState: newState, pinStatus: newPin })
    } else if (action === 'resize_start' && event) {
      handleResizeStart(table, event)
    } else if (action === 'duplicate') {
      const nextNum = getNextAvailableNumber()
      const dup = {
        ...table,
        id: `t-${Date.now()}`,
        name: `Table ${nextNum}`,
        number: nextNum,
        x: table.x + 30,
        y: table.y + 30,
        tableState: 'disponible',
        pinStatus: 'libre',
      }
      onUpdateRoom({ ...room, tables: [...room.tables, dup] })
    }
  }, [selectedItem, selectedType, room, onUpdateRoom, handleResizeStart, allTableNumbers])

  const handleDoubleClickTable = (table) => {
    setShowEditTable(table)
    setSelectedItem(table)
    setSelectedType('table')
  }

  const handleAddTable = (newTable) => {
    if (!newTable) return
    onUpdateRoom({ ...room, tables: [...room.tables, newTable] })
  }

  const handleEditTable = (updatedTable) => {
    if (!updatedTable) {
      onUpdateRoom({ ...room, tables: room.tables.filter(t => t.id !== showEditTable.id) })
      setSelectedItem(null)
      return
    }
    onUpdateRoom({ ...room, tables: room.tables.map(t => t.id === updatedTable.id ? updatedTable : t) })
    setSelectedItem(updatedTable)
  }

  const handleLiveUpdate = (updatedTable) => {
    onUpdateRoom({ ...room, tables: room.tables.map(t => t.id === updatedTable.id ? updatedTable : t) })
    setSelectedItem(updatedTable)
  }

  const handleAddDeco = (newDeco) => {
    if (!newDeco) return
    onUpdateRoom({ ...room, decorations: [...room.decorations, newDeco] })
  }

  const handleEditDeco = (updatedDeco) => {
    if (!updatedDeco) {
      onUpdateRoom({ ...room, decorations: room.decorations.filter(d => d.id !== showEditDeco.id) })
      setSelectedItem(null)
      return
    }
    onUpdateRoom({ ...room, decorations: room.decorations.map(d => d.id === updatedDeco.id ? updatedDeco : d) })
  }

  const handleDecoLiveUpdate = (updatedDeco) => {
    onUpdateRoom({ ...room, decorations: room.decorations.map(d => d.id === updatedDeco.id ? updatedDeco : d) })
    setSelectedItem(updatedDeco)
  }

  const handleDoubleClickDeco = (deco) => {
    setShowEditDeco(deco)
    setSelectedItem(deco)
    setSelectedType('deco')
  }

  const handleDecoResizeStart = useCallback((deco, e) => {
    e.preventDefault()
    const isTouch = e.type === 'touchstart'
    const startX = isTouch ? e.touches[0].clientX : e.clientX
    const startY = isTouch ? e.touches[0].clientY : e.clientY
    const startW = deco.width || 80
    const startH = deco.height || 120

    const handleMove = (ev) => {
      ev.preventDefault()
      const cx = isTouch ? ev.touches[0].clientX : ev.clientX
      const cy = isTouch ? ev.touches[0].clientY : ev.clientY
      const dx = (cx - startX) / zoomRef.current
      const dy = (cy - startY) / zoomRef.current
      const newW = Math.max(20, startW + dx)
      const newH = Math.max(20, startH + dy)

      const newDecos = room.decorations.map(d =>
        d.id === deco.id ? { ...d, width: Math.round(newW), height: Math.round(newH) } : d
      )
      onUpdateRoom({ ...room, decorations: newDecos })
      setSelectedItem(prev => prev && prev.id === deco.id ? { ...prev, width: Math.round(newW), height: Math.round(newH) } : prev)
    }

    const handleEnd = () => {
      document.removeEventListener('mousemove', handleMove)
      document.removeEventListener('mouseup', handleEnd)
      document.removeEventListener('touchmove', handleMove)
      document.removeEventListener('touchend', handleEnd)
    }

    document.addEventListener('mousemove', handleMove, { passive: false })
    document.addEventListener('mouseup', handleEnd)
    document.addEventListener('touchmove', handleMove, { passive: false })
    document.addEventListener('touchend', handleEnd)
  }, [room, onUpdateRoom])

  const handleDecoAction = useCallback((action, deco, event) => {
    if (!deco) return
    if (action === 'delete') {
      if (window.confirm(`Supprimer "${deco.label || 'Décoration'}" ?`)) {
        onUpdateRoom({ ...room, decorations: room.decorations.filter(d => d.id !== deco.id) })
        setSelectedItem(null)
        setSelectedType(null)
      }
    } else if (action === 'rotate') {
      const newRotation = ((deco.rotation || 0) + 45) % 360
      onUpdateRoom({ ...room, decorations: room.decorations.map(d => d.id === deco.id ? { ...d, rotation: newRotation } : d) })
      setSelectedItem({ ...deco, rotation: newRotation })
    } else if (action === 'resize_start' && event) {
      handleDecoResizeStart(deco, event)
    }
  }, [room, onUpdateRoom, handleDecoResizeStart])

  return (
    <div className="room-editor">
      <div className="room-editor-header">
        <button className="room-back-btn" onClick={onBack}>
          <ArrowLeft size={18} />
        </button>
        <div className="room-nav-section">
          <button
            className="room-nav-arrow"
            disabled={!canGoPrev}
            onClick={() => canGoPrev && onNavigateRoom(allRooms[currentIndex - 1].id)}
          >
            <ChevronLeft size={20} />
          </button>
          <span className="room-editor-name">
            <strong>{room.name}</strong>
            <span className="room-nav-indicator">{currentIndex + 1}/{allRooms.length}</span>
          </span>
          <button
            className="room-nav-arrow"
            disabled={!canGoNext}
            onClick={() => canGoNext && onNavigateRoom(allRooms[currentIndex + 1].id)}
          >
            <ChevronRight size={20} />
          </button>
        </div>
        <button className="room-close-btn" onClick={onBack}><X size={20} /></button>
      </div>

      <div className="room-editor-toolbar">
        <div className="room-counts">
          {tableCounts.map(tc => (
            <span key={tc.key} className="room-count-chip">{tc.label}: {tc.count}</span>
          ))}
        </div>
        <div className="room-toolbar-actions">
          <button className="fp-btn-add" onClick={() => setShowAddTable(true)}>
            <Plus size={14} /> Ajouter une table
          </button>
          <button className="fp-btn-add secondary" onClick={() => setShowAddDeco(true)}>
            <Plus size={14} /> Ajouter une décoration
          </button>
        </div>
      </div>

      {selectedItem && selectedType === 'table' && (
        <div className="room-selection-bar">
          <span className="room-sel-name">{selectedItem.name}</span>
          <div className="room-sel-actions">
            <button className="room-sel-btn" onClick={() => handleTableAction('rotate', selectedItem)} title="Rotation +45°">
              <RotateCw size={16} />
            </button>
            <button className="room-sel-btn" onClick={() => handleTableAction('edit', selectedItem)} title="Modifier">
              Modifier
            </button>
            <button className="room-sel-btn" onClick={() => handleTableAction('duplicate', selectedItem)} title="Dupliquer">
              <Copy size={16} /> Dupliquer
            </button>
            <button className="room-sel-btn qr" onClick={() => handleTableAction('qr', selectedItem)} title="QR Code">
              <QrCode size={16} /> QR Code
            </button>
            <button className="room-sel-btn danger" onClick={() => handleTableAction('delete', selectedItem)} title="Supprimer">
              <Trash2 size={16} />
            </button>
          </div>
        </div>
      )}

      {selectedItem && selectedType === 'deco' && (
        <div className="room-selection-bar">
          <span className="room-sel-name">{selectedItem.label || 'Décoration'}</span>
          <div className="room-sel-actions">
            <button className="room-sel-btn" onClick={() => handleDecoAction('rotate', selectedItem)} title="Rotation +45°">
              <RotateCw size={16} />
            </button>
            <button className="room-sel-btn" onClick={() => handleDoubleClickDeco(selectedItem)} title="Modifier">
              Modifier
            </button>
            <button className="room-sel-btn danger" onClick={() => handleDecoAction('delete', selectedItem)} title="Supprimer">
              <Trash2 size={16} />
            </button>
          </div>
        </div>
      )}

      <div className="room-canvas-container" ref={floorRef}>
        <div className="room-zoom-controls">
          <button className="zoom-btn" onClick={() => setZoom(z => Math.min(3, z + 0.2))} title="Zoom +">
            <ZoomIn size={18} />
          </button>
          <span className="zoom-level">{Math.round(zoom * 100)}%</span>
          <button className="zoom-btn" onClick={() => setZoom(z => Math.max(0.3, z - 0.2))} title="Zoom -">
            <ZoomOut size={18} />
          </button>
          <button className="zoom-btn zoom-reset" onClick={() => setZoom(1)} title="Réinitialiser">
            1:1
          </button>
        </div>
        <div
          className="room-canvas"
          ref={canvasRef}
          style={{
            background: room.bgImage
              ? `url(${room.bgImage}) center/cover no-repeat`
              : room.bgColor || '#F5E6D3',
            transform: `scale(${zoom})`,
            transformOrigin: 'top left',
          }}
          onClick={() => { setSelectedItem(null); setSelectedType(null) }}
        >
          {room.decorations.map(d => (
            <DecorationShape
              key={d.id}
              deco={d}
              selected={selectedItem?.id === d.id && selectedType === 'deco'}
              onClick={(dec) => { setSelectedItem(dec); setSelectedType('deco') }}
              onDoubleClick={handleDoubleClickDeco}
              onDragStart={handleDragStart}
              onAction={handleDecoAction}
            />
          ))}
          {room.tables.map(t => (
            <React.Fragment key={t.id}>
              <div style={{
                position: 'absolute',
                left: t.x,
                top: t.y,
                width: t.width || t.size || 80,
                height: t.height || t.size || 80,
                transform: `rotate(${t.rotation || 0}deg)${t.shape === 'losange' ? ' rotate(45deg)' : ''}`,
                pointerEvents: 'none',
                zIndex: 0,
              }}>
                <ChairsAroundTable table={t} tableColors={tableColors} />
              </div>
              <TableShape
                table={t}
                selected={selectedItem?.id === t.id && selectedType === 'table'}
                onClick={(tbl) => { setSelectedItem(tbl); setSelectedType('table') }}
                onDoubleClick={handleDoubleClickTable}
                onDragStart={handleDragStart}
                tableColors={tableColors}
                pinColors={pinColors}
                onAction={handleTableAction}
              />
            </React.Fragment>
          ))}
        </div>
      </div>

      {showAddTable && (
        <AddTablePopup
          onClose={() => setShowAddTable(false)}
          onAdd={handleAddTable}
          tableColors={tableColors}
          pinColors={pinColors}
          allTableNumbers={allTableNumbers}
        />
      )}

      {showEditTable && (
        <AddTablePopup
          existingTable={showEditTable}
          onClose={() => setShowEditTable(null)}
          onAdd={handleEditTable}
          onLiveUpdate={handleLiveUpdate}
          onOpenQR={(table) => { setShowEditTable(null); setShowQR(table) }}
          tableColors={tableColors}
          pinColors={pinColors}
          allTableNumbers={allTableNumbers}
          allRooms={allRooms}
        />
      )}

      {showAddDeco && (
        <AddDecoPopup
          onClose={() => setShowAddDeco(false)}
          onAdd={handleAddDeco}
        />
      )}

      {showEditDeco && (
        <AddDecoPopup
          existingDeco={showEditDeco}
          onClose={() => setShowEditDeco(null)}
          onAdd={handleEditDeco}
          onLiveUpdate={handleDecoLiveUpdate}
        />
      )}

      {showQR && (
        <QRCodeGenerator
          table={showQR}
          onClose={() => setShowQR(null)}
        />
      )}
    </div>
  )
}

export default RoomEditor
