import React, { useState, useRef, useEffect, useCallback } from 'react'
import { Truck, ShoppingBag, CalendarDays, ChevronRight, ChevronDown, Check } from 'lucide-react'
import './FloatingPauseButton.css'

const TYPE_CONFIG = {
  livraison: { label: 'Commandes Livraison', Icon: Truck },
  emporter: { label: 'Commandes à emporter', Icon: ShoppingBag },
  reservation: { label: 'Réservations sur place', Icon: CalendarDays },
}

function FloatingPauseButton({ activeType, pauseStates, onPauseChange }) {
  const [isOpen, setIsOpen] = useState(false)
  const [posY, setPosY] = useState(null)
  const [dragging, setDragging] = useState(false)
  const wrapperRef = useRef(null)
  const dragStartY = useRef(0)
  const dragStartPos = useRef(0)
  const hasMoved = useRef(false)

  const config = TYPE_CONFIG[activeType]
  if (!config) return null

  const pauseState = pauseStates[activeType]
  const isPaused = pauseState === '2h' || pauseState === 'indefinite'

  useEffect(() => {
    function handleClickOutside(e) {
      if (wrapperRef.current && !wrapperRef.current.contains(e.target)) {
        setIsOpen(false)
      }
    }
    if (isOpen) {
      document.addEventListener('mousedown', handleClickOutside)
      document.addEventListener('touchstart', handleClickOutside)
    }
    return () => {
      document.removeEventListener('mousedown', handleClickOutside)
      document.removeEventListener('touchstart', handleClickOutside)
    }
  }, [isOpen])

  useEffect(() => {
    setIsOpen(false)
  }, [activeType])

  const getClientY = (e) => {
    if (e.touches && e.touches.length > 0) return e.touches[0].clientY
    return e.clientY
  }

  const handleDragStart = useCallback((e) => {
    if (isOpen) return
    const clientY = getClientY(e)
    dragStartY.current = clientY
    dragStartPos.current = posY ?? (window.innerHeight - 80)
    hasMoved.current = false
    setDragging(true)

    const handleMove = (ev) => {
      ev.preventDefault()
      const cy = getClientY(ev)
      const delta = cy - dragStartY.current
      if (Math.abs(delta) > 5) hasMoved.current = true
      const newY = Math.max(60, Math.min(window.innerHeight - 80, dragStartPos.current + delta))
      setPosY(newY)
    }

    const handleEnd = () => {
      setDragging(false)
      document.removeEventListener('mousemove', handleMove)
      document.removeEventListener('mouseup', handleEnd)
      document.removeEventListener('touchmove', handleMove)
      document.removeEventListener('touchend', handleEnd)
    }

    document.addEventListener('mousemove', handleMove, { passive: false })
    document.addEventListener('mouseup', handleEnd)
    document.addEventListener('touchmove', handleMove, { passive: false })
    document.addEventListener('touchend', handleEnd)
  }, [isOpen, posY])

  const handleClick = () => {
    if (!hasMoved.current) {
      setIsOpen(prev => !prev)
    }
  }

  const handleToggle = (type) => {
    if (pauseState === type) {
      onPauseChange(activeType, null)
    } else {
      onPauseChange(activeType, type)
    }
  }

  const Icon = config.Icon
  const topVal = posY ?? undefined
  const style = {}
  if (topVal !== undefined) {
    style.top = `${topVal}px`
    style.bottom = 'auto'
  }

  return (
    <div
      className={`floating-pause-wrapper ${isPaused ? 'active-pause' : 'idle'} ${dragging ? 'dragging' : ''}`}
      ref={wrapperRef}
      style={style}
    >
      {isOpen && (
        <div className="floating-pause-popup">
          <div className="pause-popup-header">
            <div className={`pause-popup-indicator ${isPaused ? 'paused' : 'active'}`} />
            <span className="pause-popup-title">{config.label}</span>
            <ChevronDown size={18} className="pause-popup-chevron" onClick={() => setIsOpen(false)} />
          </div>
          <div className="pause-popup-options">
            <label className="pause-option" onClick={() => handleToggle('2h')}>
              <div className={`pause-checkbox ${pauseState === '2h' ? 'checked rush' : ''}`}>
                {pauseState === '2h' && <Check size={12} />}
              </div>
              <span className={`pause-option-text ${pauseState === '2h' ? 'rush' : ''}`}>
                Indisponible 2h (période de Rush)
              </span>
            </label>
            <label className="pause-option" onClick={() => handleToggle('indefinite')}>
              <div className={`pause-checkbox ${pauseState === 'indefinite' ? 'checked indefinite' : ''}`}>
                {pauseState === 'indefinite' && <Check size={12} />}
              </div>
              <span className="pause-option-text">
                Indisponible jusqu'à nouvel ordre
              </span>
            </label>
          </div>
        </div>
      )}
      <button
        className={`floating-pause-btn ${isPaused ? 'paused' : ''}`}
        onMouseDown={handleDragStart}
        onTouchStart={handleDragStart}
        onClick={handleClick}
      >
        <div className={`floating-pause-indicator ${isPaused ? 'paused' : 'active'}`} />
        <Icon size={18} />
        <span className="floating-pause-label">{config.label}</span>
        <ChevronRight size={16} />
      </button>
    </div>
  )
}

export default FloatingPauseButton
