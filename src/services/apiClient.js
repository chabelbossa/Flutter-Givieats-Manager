const API_BASE = '/giveats-api'
const RESTAURANT_ID = 1

let currentToken = null
let refreshToken = null
let refreshTokenExpiration = null
let refreshPromise = null
let onAuthError = null

const STORAGE_KEY = 'giveats_auth'

function saveAuthToStorage() {
  if (currentToken) {
    localStorage.setItem(STORAGE_KEY, JSON.stringify({
      token: currentToken,
      refreshToken,
      refreshTokenExpiration,
    }))
  }
}

function loadAuthFromStorage() {
  try {
    const stored = localStorage.getItem(STORAGE_KEY)
    if (stored) {
      const data = JSON.parse(stored)
      currentToken = data.token
      refreshToken = data.refreshToken
      refreshTokenExpiration = data.refreshTokenExpiration
      return true
    }
  } catch {}
  return false
}

function clearAuthStorage() {
  localStorage.removeItem(STORAGE_KEY)
  currentToken = null
  refreshToken = null
  refreshTokenExpiration = null
}

export function setAuthErrorHandler(handler) {
  onAuthError = handler
}

export function getAuthState() {
  if (!currentToken) loadAuthFromStorage()
  return {
    isAuthenticated: !!currentToken,
    restaurantId: RESTAURANT_ID,
  }
}

export function logout() {
  clearAuthStorage()
}

export async function loginWithCredentials(email, password) {
  try {
    const res = await fetch(`${API_BASE}/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password }),
    })

    if (!res.ok) {
      let errorMsg = 'Identifiants incorrects'
      try {
        const errData = await res.json()
        errorMsg = errData.message || errData.detail || errorMsg
      } catch {}
      return { ok: false, error: errorMsg }
    }

    const data = await res.json()
    currentToken = data.token
    refreshToken = data.refresh_token
    refreshTokenExpiration = data.refresh_token_expiration
    saveAuthToStorage()
    console.log('[API] Login successful')
    return { ok: true }
  } catch (err) {
    console.error('[API] Login error:', err.message)
    return { ok: false, error: 'Erreur de connexion au serveur' }
  }
}

export async function login() {
  const email = (import.meta.env.VITE_GIVEATS_API_EMAIL || '').trim()
  const password = (import.meta.env.VITE_GIVEATS_API_PASSWORD || '').trim()

  if (!email || !password) {
    if (loadAuthFromStorage()) {
      try {
        const payload = JSON.parse(atob(currentToken.split('.')[1]))
        if (payload.exp * 1000 > Date.now()) return true
      } catch {}
      return doRefreshToken()
    }
    console.warn('[API] Missing credentials')
    return false
  }

  try {
    const res = await fetch(`${API_BASE}/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password }),
    })

    if (!res.ok) {
      console.error('[API] Login failed:', res.status)
      return false
    }

    const data = await res.json()
    currentToken = data.token
    refreshToken = data.refresh_token
    refreshTokenExpiration = data.refresh_token_expiration
    saveAuthToStorage()
    console.log('[API] Login successful')
    return true
  } catch (err) {
    console.error('[API] Login error:', err.message)
    return false
  }
}

async function doRefreshToken() {
  if (!refreshToken) {
    return login()
  }

  try {
    const res = await fetch(`${API_BASE}/token/refresh`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refresh_token: refreshToken }),
    })

    if (!res.ok) {
      console.warn('[API] Token refresh failed, re-logging in')
      return login()
    }

    const data = await res.json()
    currentToken = data.token
    refreshToken = data.refresh_token
    refreshTokenExpiration = data.refresh_token_expiration
    saveAuthToStorage()
    return true
  } catch (err) {
    console.error('[API] Token refresh error:', err.message)
    return login()
  }
}

async function ensureToken() {
  if (!currentToken) {
    if (refreshPromise) return refreshPromise
    refreshPromise = login()
    const result = await refreshPromise
    refreshPromise = null
    return result
  }

  try {
    const payload = JSON.parse(atob(currentToken.split('.')[1]))
    const expiresAt = payload.exp * 1000
    const now = Date.now()
    if (expiresAt - now < 60000) {
      if (refreshPromise) return refreshPromise
      refreshPromise = doRefreshToken()
      const result = await refreshPromise
      refreshPromise = null
      return result
    }
  } catch {
    if (refreshPromise) return refreshPromise
    refreshPromise = login()
    const result = await refreshPromise
    refreshPromise = null
    return result
  }

  return true
}

const ACCEPT_MAP = {
  'listing-restaurants': 'application/json',
  'commandes-recues': 'application/json',
  'commandes': 'application/json',
  'livraison-commandes': 'application/json',
  'reservation-clients': 'application/json',
  'salles': 'application/json',
  'tables': 'application/json',
  'decorations': 'application/json',
  'charte-plan-tables': 'application/json',
  'table-disponibilite': 'application/json',
  'promotions': 'application/json',
  'programme-fidelite': 'application/json',
  'menus': 'application/json',
  'categories': 'application/json',
  'plats': 'application/json',
  'supplements': 'application/json',
  'groupe-supplements': 'application/json',
}

function getAcceptHeader(url) {
  for (const [key, value] of Object.entries(ACCEPT_MAP)) {
    if (url.includes(key)) return value
  }
  if (url.includes('details-restaurants')) return 'application/ld+json'
  return 'application/json'
}

export async function apiGet(path, options = {}) {
  const authenticated = await ensureToken()
  if (!authenticated) {
    if (onAuthError) onAuthError('Authentication failed')
    return { ok: false, data: null, error: 'Authentication failed' }
  }

  const url = path.startsWith('http') ? path : `${API_BASE}${path}`
  const accept = options.accept || getAcceptHeader(url)

  try {
    const res = await fetch(url, {
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${currentToken}`,
        'Accept': accept,
        ...options.headers,
      },
    })

    if (res.status === 401) {
      const refreshed = await doRefreshToken()
      if (!refreshed) {
        if (onAuthError) onAuthError('Session expired')
        return { ok: false, data: null, error: 'Session expired' }
      }
      const retry = await fetch(url, {
        method: 'GET',
        headers: {
          'Authorization': `Bearer ${currentToken}`,
          'Accept': accept,
          ...options.headers,
        },
      })
      if (!retry.ok) return { ok: false, data: null, error: `HTTP ${retry.status}` }
      const data = await retry.json()
      return { ok: true, data }
    }

    if (!res.ok) {
      return { ok: false, data: null, error: `HTTP ${res.status}` }
    }

    const data = await res.json()
    return { ok: true, data }
  } catch (err) {
    console.error('[API] GET error:', err.message)
    return { ok: false, data: null, error: err.message }
  }
}

export async function apiPost(path, body = null, options = {}) {
  const authenticated = await ensureToken()
  if (!authenticated) {
    if (onAuthError) onAuthError('Authentication failed')
    return { ok: false, data: null, error: 'Authentication failed' }
  }

  const url = path.startsWith('http') ? path : `${API_BASE}${path}`

  try {
    const headers = {
      'Authorization': `Bearer ${currentToken}`,
      'Accept': 'application/json',
      ...options.headers,
    }

    let fetchBody = body
    if (body && !(body instanceof FormData)) {
      headers['Content-Type'] = 'application/json'
      fetchBody = JSON.stringify(body)
    }

    const res = await fetch(url, {
      method: options.method || 'POST',
      headers,
      body: fetchBody,
    })

    if (res.status === 401) {
      const refreshed = await doRefreshToken()
      if (!refreshed) {
        if (onAuthError) onAuthError('Session expired')
        return { ok: false, data: null, error: 'Session expired' }
      }
      headers['Authorization'] = `Bearer ${currentToken}`
      const retry = await fetch(url, {
        method: options.method || 'POST',
        headers,
        body: fetchBody,
      })
      if (!retry.ok) return { ok: false, data: null, error: `HTTP ${retry.status}` }
      try { const data = await retry.json(); return { ok: true, data } } catch { return { ok: true, data: null } }
    }

    if (!res.ok) {
      let errorDetail = `HTTP ${res.status}`
      try { const errData = await res.json(); errorDetail = errData.detail || errData.message || errorDetail } catch {}
      return { ok: false, data: null, error: errorDetail }
    }

    try { const data = await res.json(); return { ok: true, data } } catch { return { ok: true, data: null } }
  } catch (err) {
    console.error('[API] POST error:', err.message)
    return { ok: false, data: null, error: err.message }
  }
}

export async function apiPatch(path, body, options = {}) {
  return apiPost(path, body, { ...options, method: 'PATCH', headers: { 'Content-Type': 'application/merge-patch+json', ...options.headers } })
}

export async function apiDelete(path, options = {}) {
  const authenticated = await ensureToken()
  if (!authenticated) return { ok: false, error: 'Authentication failed' }

  const url = path.startsWith('http') ? path : `${API_BASE}${path}`

  try {
    const res = await fetch(url, {
      method: 'DELETE',
      headers: {
        'Authorization': `Bearer ${currentToken}`,
        'Accept': 'application/json',
        ...options.headers,
      },
    })

    if (res.status === 401) {
      const refreshed = await doRefreshToken()
      if (!refreshed) return { ok: false, error: 'Session expired' }
      const retry = await fetch(url, {
        method: 'DELETE',
        headers: { 'Authorization': `Bearer ${currentToken}`, 'Accept': 'application/json' },
      })
      return { ok: retry.ok, error: retry.ok ? null : `HTTP ${retry.status}` }
    }

    return { ok: res.ok || res.status === 204, error: res.ok || res.status === 204 ? null : `HTTP ${res.status}` }
  } catch (err) {
    return { ok: false, error: err.message }
  }
}

export function getToken() {
  return currentToken
}

export function getCurrentUser() {
  if (!currentToken) loadAuthFromStorage()
  if (!currentToken) return null
  try {
    const payload = JSON.parse(atob(currentToken.split('.')[1]))
    return {
      id: payload.id || payload.sub || null,
      email: payload.email || payload.username || '',
      prenom: payload.prenom || payload.firstName || payload.given_name || '',
      nom: payload.nom || payload.lastName || payload.family_name || '',
      role: payload.role || payload.roles?.[0] || '',
      roles: payload.roles || [],
      restaurantId: payload.restaurantId || RESTAURANT_ID,
    }
  } catch {
    return null
  }
}

export { API_BASE, RESTAURANT_ID }
