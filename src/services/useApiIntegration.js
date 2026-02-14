import { useState, useEffect, useCallback, useRef } from 'react'
import { login, setAuthErrorHandler, getAuthState, getToken } from './apiClient'
import { fetchOrders, fetchReservations } from './ordersService'
import { fetchRooms, fetchCharte } from './floorplanService'
import { subscribeMercure, closeMercure, isMercureConnected } from './mercureService'
import { sampleOrders } from '../data/orders'
import { sampleRooms } from '../data/tables'

const POLL_INTERVAL = 60000
const MERCURE_TOPICS = [
  'https://demo.admin.giveats.fr/commandes/{id}',
  'https://demo.admin.giveats.fr/reservations/{id}',
  'https://demo.admin.giveats.fr/restaurants/1',
]

export function useApiIntegration(onOrdersUpdate, onRoomsUpdate) {
  const [apiStatus, setApiStatus] = useState('disconnected')
  const [lastSync, setLastSync] = useState(null)
  const [apiError, setApiError] = useState(null)
  const pollRef = useRef(null)
  const mountedRef = useRef(true)
  const callbacksRef = useRef({ onOrdersUpdate, onRoomsUpdate })

  useEffect(() => {
    callbacksRef.current = { onOrdersUpdate, onRoomsUpdate }
  }, [onOrdersUpdate, onRoomsUpdate])

  const hasCredentials = !!(import.meta.env.VITE_GIVEATS_API_EMAIL && import.meta.env.VITE_GIVEATS_API_PASSWORD)

  const loadAndSync = useCallback(async (silent = false) => {
    if (!mountedRef.current) return

    try {
      if (!silent) setApiStatus('syncing')

      const [ordersResult, reservationsResult, roomsResult] = await Promise.all([
        fetchOrders(),
        fetchReservations(),
        fetchRooms(),
      ])

      if (!mountedRef.current) return

      const allApiOrders = []
      if (ordersResult.ok && ordersResult.orders.length > 0) {
        allApiOrders.push(...ordersResult.orders)
      }
      if (reservationsResult.ok && reservationsResult.reservations.length > 0) {
        const orderIds = new Set(allApiOrders.map(o => o.apiId))
        const uniqueRes = reservationsResult.reservations.filter(r => !orderIds.has(r.apiId))
        allApiOrders.push(...uniqueRes)
      }

      if (allApiOrders.length > 0 && callbacksRef.current.onOrdersUpdate) {
        callbacksRef.current.onOrdersUpdate(allApiOrders)
      }

      const apiRooms = roomsResult.ok ? roomsResult.rooms : []
      if (apiRooms.length > 0 && callbacksRef.current.onRoomsUpdate) {
        callbacksRef.current.onRoomsUpdate(apiRooms)
      }

      setLastSync(new Date())
      setApiError(null)
      setApiStatus('connected')

      console.log(`[API] Synced: ${allApiOrders.length} orders, ${apiRooms.length} rooms`)
    } catch (err) {
      if (!mountedRef.current) return
      console.error('[API] Sync error:', err)
      setApiError(err.message)
      if (!silent) setApiStatus('error')
    }
  }, [])

  const handleMercureMessage = useCallback((data) => {
    console.log('[Mercure] Received update:', data)
    loadAndSync(true)
  }, [loadAndSync])

  const initialize = useCallback(async () => {
    if (!hasCredentials) {
      console.log('[API] No credentials configured, using sample data')
      setApiStatus('no_credentials')
      return
    }

    setApiStatus('connecting')

    const loggedIn = await login()
    if (!loggedIn) {
      setApiStatus('auth_failed')
      setApiError('Échec de connexion à l\'API')
      return
    }

    setApiStatus('connected')
    await loadAndSync()

    const token = getToken()
    subscribeMercure(MERCURE_TOPICS, handleMercureMessage, (err) => {
      console.warn('[Mercure] Error, polling fallback active')
    }, token)

    pollRef.current = setInterval(() => {
      loadAndSync(true)
    }, POLL_INTERVAL)
  }, [hasCredentials, loadAndSync, handleMercureMessage])

  useEffect(() => {
    mountedRef.current = true
    setAuthErrorHandler((msg) => {
      setApiStatus('auth_failed')
      setApiError(msg)
    })

    initialize()

    return () => {
      mountedRef.current = false
      if (pollRef.current) clearInterval(pollRef.current)
      closeMercure()
    }
  }, [])

  const refresh = useCallback(() => {
    return loadAndSync()
  }, [loadAndSync])

  return {
    apiStatus,
    apiError,
    lastSync,
    refresh,
    hasCredentials,
    isConnected: apiStatus === 'connected',
    isSyncing: apiStatus === 'syncing',
  }
}
