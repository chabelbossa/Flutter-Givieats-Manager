import React, { useEffect, useState, useCallback, useRef } from 'react'
import { X } from 'lucide-react'
import './NotificationPopup.css'

function playNotificationSound(type) {
  try {
    const ctx = new (window.AudioContext || window.webkitAudioContext)()
    const osc = ctx.createOscillator()
    const gain = ctx.createGain()
    osc.connect(gain)
    gain.connect(ctx.destination)
    gain.gain.value = 0.15

    if (type === 'cancel') {
      osc.type = 'sine'
      osc.frequency.value = 440
      osc.start()
      osc.frequency.setValueAtTime(440, ctx.currentTime)
      osc.frequency.setValueAtTime(330, ctx.currentTime + 0.15)
      osc.frequency.setValueAtTime(220, ctx.currentTime + 0.3)
      gain.gain.setValueAtTime(0.15, ctx.currentTime + 0.4)
      gain.gain.linearRampToValueAtTime(0, ctx.currentTime + 0.5)
      osc.stop(ctx.currentTime + 0.5)
    } else {
      osc.type = 'sine'
      osc.frequency.value = 523
      osc.start()
      osc.frequency.setValueAtTime(523, ctx.currentTime)
      osc.frequency.setValueAtTime(659, ctx.currentTime + 0.12)
      osc.frequency.setValueAtTime(784, ctx.currentTime + 0.24)
      gain.gain.setValueAtTime(0.15, ctx.currentTime + 0.35)
      gain.gain.linearRampToValueAtTime(0, ctx.currentTime + 0.5)
      osc.stop(ctx.currentTime + 0.5)
    }
  } catch (e) {}
}

function triggerVibration(type) {
  try {
    if (navigator.vibrate) {
      if (type === 'cancel') {
        navigator.vibrate([100, 50, 100, 50, 200])
      } else {
        navigator.vibrate([150, 100, 150])
      }
    }
  } catch (e) {}
}

function NotificationToast({ notification, index, onDismiss, onOrderClick }) {
  const [state, setState] = useState('entering')

  useEffect(() => {
    const enterTimer = setTimeout(() => setState('visible'), 50)
    const dismissTimer = setTimeout(() => {
      setState('exiting')
      setTimeout(() => onDismiss(notification.id), 400)
    }, 6000)
    return () => {
      clearTimeout(enterTimer)
      clearTimeout(dismissTimer)
    }
  }, [notification.id, onDismiss])

  const handleClose = () => {
    setState('exiting')
    setTimeout(() => onDismiss(notification.id), 400)
  }

  const isCancelled = notification.notifType === 'cancel'
  const bgColor = isCancelled ? '#700CBF' : '#FF9800'

  let message = ''
  let subMessage = ''
  const orderType = notification.order?.type || ''
  const table = notification.order?.tableNumber
  const orderId = notification.order?.id || notification.order?.numeroCommande || ''

  if (isCancelled) {
    const timeStr = notification.order?.heure || ''
    if (orderType.toLowerCase().includes('réservation') || table) {
      message = `Vous avez une réservation de table annulée sur place (table ${table || '?'}). La table ${table || '?'} est libre pour ${timeStr}`
    } else if (orderType.toLowerCase().includes('emporter')) {
      message = `La commande à Emporter ${orderId} a été annulée par le client.`
    } else {
      message = `La commande Livraison ${orderId} a été annulée par le client.`
    }
  } else {
    if (orderType.toLowerCase().includes('réservation') || table) {
      message = `Vous avez une nouvelle commande sur place (table ${table || '?'}) en attente d'acceptation !`
    } else if (orderType.toLowerCase().includes('emporter')) {
      message = `Vous avez une nouvelle commande à Emporter en attente d'acceptation !`
    } else {
      message = `Vous avez une nouvelle commande Livraison en attente d'acceptation !`
    }
  }

  return (
    <div
      className={`notif-toast notif-toast-${state}`}
      style={{
        '--toast-index': index,
        '--toast-bg': bgColor,
        '--toast-shadow': isCancelled ? 'rgba(112, 12, 191, 0.35)' : 'rgba(255, 152, 0, 0.35)',
      }}
    >
      <button className="notif-toast-close" onClick={handleClose}>
        <X size={16} />
      </button>
      <p className="notif-toast-message" dangerouslySetInnerHTML={{
        __html: formatMessage(message, orderType, isCancelled, table)
      }} />
      <button
        className="notif-toast-link"
        style={{ color: bgColor }}
        onClick={() => {
          if (onOrderClick) onOrderClick(notification.order)
          handleClose()
        }}
      >
        voir la commande {orderId}
      </button>
    </div>
  )
}

function formatMessage(message, type, isCancelled, table) {
  if (isCancelled) {
    if (type.toLowerCase().includes('réservation') || table) {
      return message.replace(
        /sur place \(table \d+\)/,
        match => `<strong style="color: #FFD54F">${match}</strong>`
      )
    }
    return message
  }
  if (type.toLowerCase().includes('réservation') || table) {
    return message.replace(
      /sur place \(table \d+\)/,
      match => `<strong style="color: #700CBF">${match}</strong>`
    )
  }
  if (type.toLowerCase().includes('emporter')) {
    return message.replace(
      /à Emporter/,
      '<strong style="color: #700CBF">à Emporter</strong>'
    )
  }
  return message.replace(
    /Livraison/,
    '<strong style="color: #700CBF">Livraison</strong>'
  )
}

function NotificationPopup({ notifications, onDismissNotification, onOrderClick }) {
  if (!notifications || notifications.length === 0) return null

  return (
    <div className="notif-toast-container">
      {notifications.slice(0, 5).map((notif, i) => (
        <NotificationToast
          key={notif.id}
          notification={notif}
          index={i}
          onDismiss={onDismissNotification}
          onOrderClick={onOrderClick}
        />
      ))}
    </div>
  )
}

export { playNotificationSound, triggerVibration }
export default NotificationPopup
