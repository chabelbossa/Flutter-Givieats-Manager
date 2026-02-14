const MERCURE_HUB = '/giveats-mercure'

let eventSource = null
let reconnectTimeout = null
let reconnectAttempts = 0
const MAX_RECONNECT_DELAY = 30000
const BASE_RECONNECT_DELAY = 1000

const listeners = new Map()

export function subscribeMercure(topics, onMessage, onError, jwtToken) {
  if (eventSource) {
    closeMercure()
  }

  const topicParams = (Array.isArray(topics) ? topics : [topics])
    .map(t => `topic=${encodeURIComponent(t)}`)
    .join('&')

  let url = `${MERCURE_HUB}?${topicParams}`
  if (jwtToken) {
    url += `&authorization=${encodeURIComponent(`Bearer ${jwtToken}`)}`
  }

  try {
    eventSource = new EventSource(url, { withCredentials: false })

    eventSource.onopen = () => {
      console.log('[Mercure] Connected')
      reconnectAttempts = 0
    }

    eventSource.onmessage = (event) => {
      try {
        const data = JSON.parse(event.data)
        if (onMessage) onMessage(data, event)

        listeners.forEach((callback) => {
          try { callback(data, event) } catch (e) { console.error('[Mercure] Listener error:', e) }
        })
      } catch (e) {
        console.warn('[Mercure] Failed to parse message:', e)
      }
    }

    eventSource.onerror = (err) => {
      console.warn('[Mercure] Connection error, will retry')
      if (onError) onError(err)

      if (eventSource) {
        eventSource.close()
        eventSource = null
      }

      scheduleReconnect(topics, onMessage, onError, jwtToken)
    }

    return true
  } catch (err) {
    console.error('[Mercure] Failed to connect:', err)
    scheduleReconnect(topics, onMessage, onError, jwtToken)
    return false
  }
}

function scheduleReconnect(topics, onMessage, onError, jwtToken) {
  if (reconnectTimeout) clearTimeout(reconnectTimeout)

  reconnectAttempts++
  const delay = Math.min(BASE_RECONNECT_DELAY * Math.pow(2, reconnectAttempts - 1), MAX_RECONNECT_DELAY)
  console.log(`[Mercure] Reconnecting in ${delay}ms (attempt ${reconnectAttempts})`)

  reconnectTimeout = setTimeout(() => {
    subscribeMercure(topics, onMessage, onError, jwtToken)
  }, delay)
}

export function addMercureListener(key, callback) {
  listeners.set(key, callback)
}

export function removeMercureListener(key) {
  listeners.delete(key)
}

export function closeMercure() {
  if (reconnectTimeout) {
    clearTimeout(reconnectTimeout)
    reconnectTimeout = null
  }
  if (eventSource) {
    eventSource.close()
    eventSource = null
  }
  listeners.clear()
  reconnectAttempts = 0
  console.log('[Mercure] Disconnected')
}

export function isMercureConnected() {
  return eventSource !== null && eventSource.readyState === EventSource.OPEN
}

export function parseMercureOrderEvent(data) {
  if (!data) return null
  const eventType = data.type || data.event || data.action || 'unknown'
  const isCancel = eventType.includes('cancel') || eventType.includes('annul')
  const isNew = eventType.includes('new') || eventType.includes('nouvelle') || eventType.includes('create')

  const order = data.order || data.commande || data
  const orderType = order.type || order.modeCommande || ''
  const table = order.tableNumber || order.table || null
  const orderId = order.numeroCommande || order.id || ''

  return {
    eventType: isCancel ? 'cancel' : isNew ? 'new' : eventType,
    order: {
      id: orderId,
      numeroCommande: orderId,
      type: orderType,
      tableNumber: table,
      client: order.client || order.nomClient || '',
      prix: order.prix || order.total || '0.00',
      heure: order.heure || order.heureService || '',
      ...order,
    },
  }
}

export function requestNotificationPermission() {
  if ('Notification' in window && Notification.permission === 'default') {
    Notification.requestPermission().then(perm => {
      console.log('[Notifications] Permission:', perm)
    })
  }
}

export function sendBrowserNotification(title, body, options = {}) {
  if ('Notification' in window && Notification.permission === 'granted') {
    try {
      const notif = new Notification(title, {
        body,
        icon: '/favicon.ico',
        badge: '/favicon.ico',
        tag: options.tag || 'giveats-order',
        renotify: true,
        ...options,
      })
      notif.onclick = () => {
        window.focus()
        notif.close()
        if (options.onClick) options.onClick()
      }
      return notif
    } catch (e) {
      console.warn('[Notification] Failed:', e)
    }
  }
  return null
}
