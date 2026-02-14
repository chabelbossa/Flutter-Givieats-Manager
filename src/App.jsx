import React, { useState, useEffect, useCallback, useRef } from 'react'
import Sidebar from './components/Sidebar'
import BottomNav from './components/BottomNav'
import StatusTabs from './components/StatusTabs'
import OrderTypeTabs from './components/OrderTypeTabs'
import OrderList from './components/OrderList'
import OrderModal from './components/OrderModal'
import CompletedOrderTable from './components/CompletedOrderTable'
import CompletedOrderModal from './components/CompletedOrderModal'
import ExportPopup from './components/ExportPopup'
import FloatingPauseButton from './components/FloatingPauseButton'
import NotificationPopup, { playNotificationSound, triggerVibration } from './components/NotificationPopup'
import FloorPlanPage from './components/FloorPlanPage'
import DashboardPage from './components/DashboardPage'
import OffresPromotionnellesPage from './components/OffresPromotionnellesPage'
import MenusPage from './components/MenusPage'
import RestaurantPage from './components/RestaurantPage'
import PlaceholderPage from './components/PlaceholderPage'
import UserAccountsPage from './components/UserAccountsPage'
import DonneesClientsPage from './components/DonneesClientsPage'
import AideSupportPage from './components/AideSupportPage'
import MissionGiveatsPage from './components/MissionGiveatsPage'
import CagnotteSolidairePage from './components/CagnotteSolidairePage'
import AideAlimentairePage from './components/AideAlimentairePage'
import ApiStatusIndicator from './components/ApiStatusIndicator'
import { X } from 'lucide-react'
import AuthPage from './components/AuthPage'
import OnboardingPage from './components/OnboardingPage'
import { sampleOrders, statusColumns } from './data/orders'
import { sampleRooms } from './data/tables'
import { useApiIntegration } from './services/useApiIntegration'
import { getAuthState, logout, getCurrentUser } from './services/apiClient'
import { subscribeMercure, closeMercure, parseMercureOrderEvent, requestNotificationPermission, sendBrowserNotification } from './services/mercureService'
import * as ordersApi from './services/ordersService'
import * as floorplanApi from './services/floorplanService'
import './App.css'

let notifIdCounter = 0

function App() {
  const hasEnvCredentials = !!(import.meta.env.VITE_GIVEATS_API_EMAIL && import.meta.env.VITE_GIVEATS_API_PASSWORD)
  const storedAuth = getAuthState()
  const [isAuthenticated, setIsAuthenticated] = useState(hasEnvCredentials || storedAuth.isAuthenticated)
  const [currentUser, setCurrentUser] = useState(() => getCurrentUser())
  const [showOnboarding, setShowOnboarding] = useState(false)

  useEffect(() => {
    setCurrentUser(getCurrentUser())
  }, [isAuthenticated])

  const handleLoginSuccess = () => {
    const isFirstLogin = !localStorage.getItem('giveats_onboarded')
    if (isFirstLogin) {
      setShowOnboarding(true)
    }
    setIsAuthenticated(true)
  }

  const handleOnboardingComplete = () => {
    localStorage.setItem('giveats_onboarded', 'true')
    setShowOnboarding(false)
  }

  const handleLogout = () => {
    logout()
    setIsAuthenticated(false)
    setShowOnboarding(false)
  }

  if (!isAuthenticated) {
    return <AuthPage onLoginSuccess={handleLoginSuccess} />
  }

  if (showOnboarding) {
    return <OnboardingPage onComplete={handleOnboardingComplete} />
  }

  return <AppMain onLogout={handleLogout} currentUser={currentUser} />
}

function AppMain({ onLogout, currentUser }) {
  const [activePage, setActivePage] = useState('commandes')
  const [rooms, setRooms] = useState(sampleRooms)
  const [orders, setOrders] = useState(sampleOrders)
  const [selectedOrder, setSelectedOrder] = useState(null)
  const [modalAction, setModalAction] = useState(null)
  const [activeTab, setActiveTab] = useState('upcoming')
  const [typeFilter, setTypeFilter] = useState('livraison')
  const [sidebarCollapsed, setSidebarCollapsed] = useState(true)
  const [searchQuery, setSearchQuery] = useState('')
  const [subStatusFilter, setSubStatusFilter] = useState('all')
  const [dateFilter, setDateFilter] = useState('all')
  const [customDate, setCustomDate] = useState('')
  const [timeFilter, setTimeFilter] = useState('all')
  const [customTime, setCustomTime] = useState('')
  const [pauseStates, setPauseStates] = useState({ livraison: null, emporter: null, reservation: null })
  const [showExport, setShowExport] = useState(false)
  const [completedDetailOrder, setCompletedDetailOrder] = useState(null)
  const [notifications, setNotifications] = useState([])
  const initialNotifFired = useRef(false)
  const [isScreenActive, setIsScreenActive] = useState(true)
  const [fullScreenNotif, setFullScreenNotif] = useState(null)

  const [planAssignMode, setPlanAssignMode] = useState(false)
  const [planAssignOrder, setPlanAssignOrder] = useState(null)
  const [previousPage, setPreviousPage] = useState(null)
  const getInitialDate = () => {
    const d = new Date()
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
  }
  const getInitialTime = () => {
    const d = new Date()
    const h = d.getHours()
    const m = d.getMinutes() < 30 ? '00' : '30'
    const slot = `${String(h).padStart(2, '0')}:${m}`
    const allSlots = ['09:00','09:30','10:00','10:30','11:00','11:30','12:00','12:30','13:00','13:30','14:00','14:30','15:00','15:30','16:00','16:30','17:00','17:30','18:00','18:30','19:00','19:30','20:00','20:30','21:00','21:30']
    return allSlots.find(s => s >= slot) || allSlots[allSlots.length - 1]
  }
  const [planDateFilter, setPlanDateFilter] = useState(getInitialDate)
  const [planTimeFilter, setPlanTimeFilter] = useState(getInitialTime)
  const [planMode, setPlanMode] = useState('settings')

  const handleApiOrdersUpdate = useCallback((apiOrders) => {
    if (!apiOrders || apiOrders.length === 0) return
    setOrders(prev => {
      const localOnlyOrders = prev.filter(o => !o._source)
      return [...apiOrders, ...localOnlyOrders]
    })
  }, [])

  const handleApiRoomsUpdate = useCallback((apiRooms) => {
    if (!apiRooms || apiRooms.length === 0) return
    setRooms(apiRooms)
  }, [])

  const api = useApiIntegration(handleApiOrdersUpdate, handleApiRoomsUpdate)

  useEffect(() => {
    const interval = setInterval(() => {
      const now = new Date()
      setOrders(prev => {
        let changed = false
        const updated = prev.map(o => {
          if (o.etat.toLowerCase().includes('en attente de préparation') && o.dateService) {
            try {
              const serviceTime = new Date(o.dateService.replace(' ', 'T'))
              const diffMs = serviceTime.getTime() - now.getTime()
              const diffMin = diffMs / (1000 * 60)
              if (diffMin <= 15 && !o.etatFacture?.toLowerCase().includes('annul')) {
                changed = true
                return {
                  ...o,
                  etat: 'À traiter maintenant',
                  etatReel: 'À traiter maintenant',
                }
              }
            } catch {}
          }
          const ef = (o.etatFacture || '').toLowerCase()
          const isCancelled = ef.includes('annul') && !o.etat.toLowerCase().includes('traité')
          if (isCancelled && o.dateService) {
            try {
              const serviceTime = new Date(o.dateService.replace(' ', 'T'))
              if (now.getTime() > serviceTime.getTime()) {
                changed = true
                return {
                  ...o,
                  etat: 'Traité',
                  etatReel: 'Annulé',
                  prix: '0.00',
                  deliveryStatus: 'Annulée',
                }
              }
            } catch {}
          }
          return o
        })
        return changed ? updated : prev
      })
    }, 30000)
    return () => clearInterval(interval)
  }, [])

  const handleApiAction = useCallback(async (order, actionFn, ...args) => {
    if (!order?.apiId || order._source !== 'api') return { ok: false, local: true }
    const result = await actionFn(order.apiId, ...args)
    if (result.ok) {
      setTimeout(() => api.refresh(), 500)
    }
    return result
  }, [api])

  const pushNotification = useCallback((order, notifType = 'new') => {
    const id = `notif-${++notifIdCounter}`
    setNotifications(prev => [...prev, { id, order, notifType, createdAt: Date.now() }])
    playNotificationSound(notifType === 'cancel' ? 'cancel' : 'new')
    triggerVibration(notifType === 'cancel' ? 'cancel' : 'new')
  }, [])

  const dismissNotification = useCallback((notifId) => {
    setNotifications(prev => prev.filter(n => n.id !== notifId))
  }, [])

  useEffect(() => {
    requestNotificationPermission()
  }, [])

  useEffect(() => {
    const handleVisibility = () => setIsScreenActive(!document.hidden)
    document.addEventListener('visibilitychange', handleVisibility)
    return () => document.removeEventListener('visibilitychange', handleVisibility)
  }, [])

  useEffect(() => {
    const topics = ['/orders', '/commandes', '/commandes-recues']
    subscribeMercure(topics, (data) => {
      const parsed = parseMercureOrderEvent(data)
      if (!parsed) return
      if (parsed.eventType === 'new' || parsed.eventType === 'cancel') {
        pushNotification(parsed.order, parsed.eventType === 'cancel' ? 'cancel' : 'new')
        const title = parsed.eventType === 'cancel' ? 'Commande annulée' : 'Nouvelle commande'
        const body = `Commande ${parsed.order.numeroCommande}`
        sendBrowserNotification(title, body)
        if (!isScreenActive || document.hidden) {
          setFullScreenNotif({ ...parsed, timestamp: Date.now() })
        }
      }
      if (parsed.eventType === 'new') {
        setTimeout(() => api.refresh(), 1000)
      }
    })
    return () => closeMercure()
  }, [])

  useEffect(() => {
    if (initialNotifFired.current) return
    initialNotifFired.current = true
    const newOrders = orders.filter(o => o.etat.toLowerCase().includes('nouvelle'))
    newOrders.slice(0, 3).forEach((order, i) => {
      setTimeout(() => {
        pushNotification(order, 'new')
      }, i * 800)
    })
  }, [])

  const getModalAction = (order) => {
    const etat = order.etat.toLowerCase()
    const type = order.type.toLowerCase()
    const isDelivery = type.includes('livraison')
    const isTakeaway = type.includes('emporter')
    const isReservation = type.includes('réservation')

    if (etat.includes('en attente de préparation')) {
      return 'waiting_prep'
    }

    if (order.etatReel.toLowerCase().includes('servi au') || order.etatReel.toLowerCase().includes('clôturé') || order.etatReel.toLowerCase().includes('récupéré') || etat.includes('traité')) {
      return 'served'
    } else if (etat.includes('nouvelle')) {
      return isReservation ? 'accept_reservation' : 'accept_order'
    } else if (etat.includes('service') || etat.includes('prêt')) {
      if (isTakeaway && order.serviceStatus) {
        if (order.serviceStatus === 'en_preparation') return 'takeaway_prep'
        else if (order.serviceStatus === 'pret_a_recuperer') return 'takeaway_ready'
        else return 'ready'
      } else if (isDelivery && order.serviceStatus) {
        if (order.serviceStatus === 'en_cuisine') return 'delivery_ready'
        else if (order.serviceStatus === 'attente_livreur') return 'delivery_handoff'
        else if (order.serviceStatus === 'en_livraison') return 'delivery_tracking'
        else return 'ready'
      } else if (isReservation && order.serviceStatus) {
        if (order.serviceStatus === 'service_demarre') return 'reservation_active_service'
        return 'reservation_service'
      } else {
        return 'ready'
      }
    } else if (etat.includes('traiter') || etat.includes('préparation')) {
      return 'preparation'
    } else {
      return 'accept_order'
    }
  }

  const handleOrderClick = (order) => {
    const action = getModalAction(order)
    setSelectedOrder(order)
    setModalAction(action)
  }

  const handleSwitchOrder = (memberOrder) => {
    const freshOrder = orders.find(o => o.id === memberOrder.id)
    if (freshOrder) {
      const action = getModalAction(freshOrder)
      setSelectedOrder(freshOrder)
      setModalAction(action)
    }
  }

  const handleCompletedOrderClick = (order) => {
    setCompletedDetailOrder(order)
  }

  const handleCloseModal = () => {
    setSelectedOrder(null)
    setModalAction(null)
  }

  const handleUpdateOrder = (orderId, updates, groupId) => {
    const order = orders.find(o => o.id === orderId)

    if (order && order._source === 'api' && order.apiId) {
      const etat = (updates.etat || '').toLowerCase()
      const etatReel = (updates.etatReel || '').toLowerCase()

      if (etat.includes('en attente de préparation') || etat.includes('accepté')) {
        handleApiAction(order, ordersApi.acceptOrder).then(result => {
          if (result && result.ok) {
            ordersApi.sendOrderConfirmationEmail(order.apiId).then(emailResult => {
              if (emailResult && emailResult.ok) console.log('[API] Confirmation email sent for', order.apiId)
            }).catch(err => console.warn('[API] Email confirmation failed:', err))
          }
        })
      } else if (etatReel.includes('refus')) {
        handleApiAction(order, ordersApi.refuseOrder, updates.commentaire || '')
      } else if (etat.includes('traiter maintenant') || updates.serviceStatus === 'en_cuisine' || updates.serviceStatus === 'en_preparation') {
        handleApiAction(order, ordersApi.startPreparation)
      } else if (updates.serviceStatus === 'attente_livreur' || updates.serviceStatus === 'pret_a_recuperer') {
        handleApiAction(order, ordersApi.markReady)
      } else if (updates.serviceStatus === 'en_livraison') {
        handleApiAction(order, ordersApi.startDelivery)
      } else if (etatReel.includes('livr') && etat.includes('traité')) {
        handleApiAction(order, ordersApi.markDelivered)
      } else if (etatReel.includes('annul')) {
        handleApiAction(order, ordersApi.cancelOrder)
      } else if (updates.serviceStatus === 'service_demarre') {
        handleApiAction(order, ordersApi.startService)
      } else if (updates.serviceStatus === 'cloture') {
        handleApiAction(order, ordersApi.endOrExtendService, 'end')
      }
    }

    setOrders(prev => {
      if (groupId && updates.etat && updates.etat.toLowerCase().includes('en attente de préparation')) {
        return prev.map(o => {
          if (o.groupId === groupId && o.etat.toLowerCase().includes('nouvelle')) {
            return { ...o, ...updates }
          }
          return o
        })
      }
      return prev.map(o => o.id === orderId ? { ...o, ...updates } : o)
    })
    handleCloseModal()
  }

  const handleOpenPlanForAssign = (order) => {
    setPreviousPage(activePage)
    setPlanAssignMode(true)
    setPlanAssignOrder(order)
    setActivePage('plan')
    setSelectedOrder(null)
    setModalAction(null)
  }

  const handleBackFromAssign = () => {
    setPlanAssignMode(false)
    setPlanAssignOrder(null)
    setPlanMode('settings')
    setActivePage(previousPage || 'commandes')
    setPreviousPage(null)
  }

  const handleNavigateToReservations = () => {
    setPlanMode('settings')
    setActivePage('commandes')
    setTypeFilter('reservation')
    if (planDateFilter) {
      setDateFilter('custom')
      setCustomDate(planDateFilter)
    } else {
      setDateFilter('all')
      setCustomDate(null)
    }
    if (planTimeFilter) {
      setTimeFilter('custom')
      setCustomTime(planTimeFilter)
    } else {
      setTimeFilter('all')
      setCustomTime(null)
    }
  }

  const handleNavigateToPlan = () => {
    if (dateFilter === 'custom' && customDate) {
      setPlanDateFilter(customDate.includes('|') ? customDate.split('|')[0] : customDate)
    } else {
      setPlanDateFilter(null)
    }
    if (timeFilter === 'custom' && customTime) {
      setPlanTimeFilter(customTime)
    } else {
      setPlanTimeFilter(null)
    }
    setPlanMode('operational')
    setActivePage('plan')
  }

  const handleTableAction = useCallback((action, table, room) => {
    if (action === 'assign' && planAssignOrder) {
      const convives = table.assignConvives || planAssignOrder.nombrePersonnes || 1
      setOrders(prev => prev.map(o => {
        if (o.id !== planAssignOrder.id) return o
        return { ...o, tableNumber: String(table.number), nombrePersonnes: convives }
      }))
      setPlanAssignMode(false)
      setPlanAssignOrder(null)
      setActivePage(previousPage || 'commandes')
      setPreviousPage(null)
    }

    if (action === 'assign_after_close') {
      if (!table.assignedOrderId) return
      setRooms(prev => prev.map(r => {
        if (r.id !== room.id) return r
        return {
          ...r,
          tables: r.tables.map(t =>
            t.id === table.id ? { ...t, pendingAssignOrder: table.pendingAssignData || null } : t
          )
        }
      }))
    }

    if (action === 'block') {
      setRooms(prev => prev.map(r => {
        if (r.id !== room.id) return r
        return {
          ...r,
          tables: r.tables.map(t =>
            t.id === table.id ? { ...t, tableState: 'bloquee', pinStatus: 'bloquee', blockInfo: table.blockInfo || null } : t
          )
        }
      }))
    }

    if (action === 'unblock' || action === 'close_block') {
      setRooms(prev => prev.map(r => {
        if (r.id !== room.id) return r
        return {
          ...r,
          tables: r.tables.map(t =>
            t.id === table.id ? { ...t, tableState: 'disponible', pinStatus: 'libre', blockInfo: null, manualReservation: null } : t
          )
        }
      }))
    }

    if (action === 'reserve_manual') {
      const resData = table.manualReservation || {}
      setRooms(prev => prev.map(r => {
        if (r.id !== room.id) return r
        return {
          ...r,
          tables: r.tables.map(t =>
            t.id === table.id ? {
              ...t,
              tableState: 'indisponible',
              pinStatus: 'reservee',
              assignedClient: resData.clientName || 'Réservation manuelle',
              convives: resData.guests || t.capacity,
              manualReservation: resData,
            } : t
          )
        }
      }))
    }

    if (action === 'start_service') {
      const now = Date.now()
      if (table.assignedOrderId) {
        setOrders(prev => prev.map(o => {
          if (o.id === table.assignedOrderId) {
            return { ...o, etat: 'En cours de service', etatReel: 'En cours de service', serviceStatus: 'service_demarre', serviceStartedAt: now, serviceDurationMin: 45, serviceExtraMin: 0 }
          }
          return o
        }))
      } else if (table.manualReservation) {
        setRooms(prev => prev.map(r => {
          if (r.id !== room.id) return r
          return {
            ...r,
            tables: r.tables.map(t =>
              t.id === table.id ? { ...t, tableState: 'indisponible', pinStatus: 'occupee', serviceStartedAt: now, serviceDurationMin: 45, serviceExtraMin: 0 } : t
            )
          }
        }))
      }
    }

    if (action === 'add_15_min') {
      const newExtra = (table.serviceExtraMin || 0) + 15
      if (table.assignedOrderId) {
        setOrders(prev => prev.map(o => {
          if (o.id === table.assignedOrderId) {
            return { ...o, serviceExtraMin: newExtra }
          }
          return o
        }))
      } else if (table.manualReservation) {
        setRooms(prev => prev.map(r => {
          if (r.id !== room.id) return r
          return {
            ...r,
            tables: r.tables.map(t =>
              t.id === table.id ? { ...t, serviceExtraMin: newExtra } : t
            )
          }
        }))
      }
    }

    if (action === 'close_service') {
      if (table.assignedOrderId) {
        setOrders(prev => prev.map(o => {
          if (o.id === table.assignedOrderId) {
            return {
              ...o,
              etat: 'Traité',
              etatReel: 'Clôturé',
              serviceStatus: 'cloture',
              deliveryStatus: 'Clôturée',
              serviceStartedAt: null,
              serviceDurationMin: null,
              serviceExtraMin: null,
            }
          }
          return o
        }))
      }
      const pendingOrder = table.pendingAssignOrder || null
      setRooms(prev => prev.map(r => {
        if (r.id !== room.id) return r
        return {
          ...r,
          tables: r.tables.map(t => {
            if (t.id !== table.id) return t
            if (pendingOrder) {
              return {
                ...t,
                tableState: 'indisponible',
                pinStatus: 'reservee',
                serviceStartedAt: null,
                serviceDurationMin: null,
                serviceExtraMin: null,
                manualReservation: null,
                pendingAssignOrder: null,
              }
            }
            return {
              ...t,
              tableState: 'disponible',
              pinStatus: 'libre',
              serviceStartedAt: null,
              serviceDurationMin: null,
              serviceExtraMin: null,
              manualReservation: null,
              pendingAssignOrder: null,
            }
          })
        }
      }))
      if (pendingOrder) {
        setOrders(prev => prev.map(o => {
          if (o.id === pendingOrder.id) return { ...o, tableNumber: String(table.number) }
          return o
        }))
      }
    }

    if (action === 'change_table') {
      const orderId = table.assignedOrderId
      const linkedOrder = orderId ? orders.find(o => o.id === orderId) : null
      if (!linkedOrder && !table.manualReservation) return
      if (linkedOrder) {
        setOrders(prev => prev.map(o => {
          if (o.id === orderId) return { ...o, tableNumber: '' }
          return o
        }))
        setPlanAssignMode(true)
        setPlanAssignOrder(linkedOrder)
        setPreviousPage(null)
      } else {
        setRooms(prev => prev.map(r => {
          if (r.id !== room.id) return r
          return {
            ...r,
            tables: r.tables.map(t =>
              t.id === table.id ? { ...t, tableState: 'disponible', pinStatus: 'libre', manualReservation: null, assignedClient: null, convives: null, serviceStartedAt: null } : t
            )
          }
        }))
      }
    }

    if (action === 'open_order_modal') {
      const orderId = table.orderId || table.assignedOrderId
      if (orderId) {
        const order = orders.find(o => o.id === orderId)
        if (order) {
          const modalAct = getModalAction(order)
          setSelectedOrder(order)
          setModalAction(modalAct)
        }
      }
    }
  }, [planAssignOrder, previousPage, orders])

  const handleOpenOrderModalFromPlan = useCallback((orderId) => {
    const order = orders.find(o => o.id === orderId)
    if (order) {
      const modalAct = getModalAction(order)
      setSelectedOrder(order)
      setModalAction(modalAct)
    }
  }, [orders])

  const syncTableFields = ['x', 'y', 'width', 'height', 'rotation', 'name', 'number', 'capacity', 'shape', 'tableState', 'pinStatus']
  const syncDecoFields = ['x', 'y', 'width', 'height', 'rotation', 'type', 'label', 'color']

  const handleRoomsChange = useCallback((newRooms) => {
    const prevRooms = rooms

    if (newRooms.length > prevRooms.length) {
      const addedRoom = newRooms.find(r => !prevRooms.some(pr => pr.id === r.id))
      if (addedRoom && !addedRoom._source) {
        floorplanApi.createRoom(addedRoom).then(result => {
          if (result.ok && result.data?.id) {
            setRooms(prev => prev.map(r => r.id === addedRoom.id ? { ...r, apiId: result.data.id, _source: 'api' } : r))
          }
        })
      }
    } else if (newRooms.length < prevRooms.length) {
      const deletedRoom = prevRooms.find(r => !newRooms.some(nr => nr.id === r.id))
      if (deletedRoom?.apiId) {
        floorplanApi.deleteRoom(deletedRoom.apiId)
      }
    }

    for (const newRoom of newRooms) {
      const oldRoom = prevRooms.find(r => r.id === newRoom.id)
      if (!oldRoom || !newRoom.apiId) continue

      if (oldRoom.name !== newRoom.name || oldRoom.bgColor !== newRoom.bgColor) {
        floorplanApi.updateRoom(newRoom.apiId, newRoom)
      }

      const oldTableIds = new Set(oldRoom.tables.map(t => t.id))
      const newTableIds = new Set(newRoom.tables.map(t => t.id))

      for (const nt of newRoom.tables) {
        if (!oldTableIds.has(nt.id)) {
          if (!nt._source) {
            floorplanApi.createTable(nt, newRoom.apiId).then(result => {
              if (result.ok && result.data?.id) {
                setRooms(prev => prev.map(r => r.id !== newRoom.id ? r : {
                  ...r, tables: r.tables.map(t => t.id === nt.id ? { ...t, apiId: result.data.id, _source: 'api' } : t)
                }))
              }
            })
          }
        } else if (nt.apiId) {
          const ot = oldRoom.tables.find(t => t.id === nt.id)
          if (ot && syncTableFields.some(f => ot[f] !== nt[f])) {
            floorplanApi.updateTable(nt.apiId, nt, newRoom.apiId)
          }
        }
      }

      for (const ot of oldRoom.tables) {
        if (!newTableIds.has(ot.id) && ot.apiId) {
          floorplanApi.deleteTable(ot.apiId)
        }
      }

      const oldDecoIds = new Set(oldRoom.decorations.map(d => d.id))
      const newDecoIds = new Set(newRoom.decorations.map(d => d.id))

      for (const nd of newRoom.decorations) {
        if (!oldDecoIds.has(nd.id)) {
          if (!nd._source) {
            floorplanApi.createDecoration(nd, newRoom.apiId).then(result => {
              if (result.ok && result.data?.id) {
                setRooms(prev => prev.map(r => r.id !== newRoom.id ? r : {
                  ...r, decorations: r.decorations.map(d => d.id === nd.id ? { ...d, apiId: result.data.id, _source: 'api' } : d)
                }))
              }
            })
          }
        } else if (nd.apiId) {
          const od = oldRoom.decorations.find(d => d.id === nd.id)
          if (od && syncDecoFields.some(f => od[f] !== nd[f])) {
            floorplanApi.updateDecoration(nd.apiId, nd, newRoom.apiId)
          }
        }
      }

      for (const od of oldRoom.decorations) {
        if (!newDecoIds.has(od.id) && od.apiId) {
          floorplanApi.deleteDecoration(od.apiId)
        }
      }
    }

    setRooms(newRooms)
  }, [rooms])

  const handleResetFilters = () => {
    setSubStatusFilter('all')
    setDateFilter('all')
    setCustomDate('')
    setTimeFilter('all')
    setCustomTime('')
    setSearchQuery('')
  }

  const activeColumn = statusColumns.find(c => c.key === activeTab)
  const isCompletedTab = activeTab === 'completed'

  let filteredOrders = activeColumn ? orders.filter(activeColumn.match) : []

  if (typeFilter !== 'all') {
    filteredOrders = filteredOrders.filter(o => {
      const t = o.type.toLowerCase()
      if (typeFilter === 'livraison') return t.includes('livraison')
      if (typeFilter === 'emporter') return t.includes('emporter')
      if (typeFilter === 'reservation') return t.includes('réservation')
      return true
    })
  }

  if (subStatusFilter !== 'all') {
    filteredOrders = filteredOrders.filter(o => {
      if (activeTab === 'service') {
        const ss = o.serviceStatus || ''
        if (subStatusFilter === 'en_cuisine') return ss === 'en_cuisine' || ss === 'en_preparation'
        if (subStatusFilter === 'en_service') return ss === 'en_service'
        if (subStatusFilter === 'service_demarre') return ss === 'service_demarre'
        if (subStatusFilter === 'attente_livreur') return ss === 'attente_livreur'
        if (subStatusFilter === 'en_livraison') return ss === 'en_livraison'
        if (subStatusFilter === 'pret_a_recuperer') return ss === 'pret_a_recuperer'
        return true
      }
      if (activeTab === 'completed') {
        const ds = (o.deliveryStatus || '').toLowerCase()
        const ef = (o.etatFacture || '').toLowerCase()
        const er = (o.etatReel || '').toLowerCase()
        if (subStatusFilter === 'annulee') return ef.includes('annul') || er.includes('annul') || ds.includes('annul')
        if (subStatusFilter === 'livree') return ds.includes('livr') || er.includes('livr') || er.includes('servi') || er.includes('clôturé')
        if (subStatusFilter === 'refusee') return er.includes('refus') || ds.includes('refus')
        return true
      }
      if (activeTab === 'pending') {
        if (subStatusFilter === 'urgente') return o.emergency === true
        if (subStatusFilter === 'standard') return !o.emergency
        return true
      }
      const ef = (o.etatFacture || '').toLowerCase()
      if (subStatusFilter === 'en_attente_acceptation') return o.etat.toLowerCase().includes('nouvelle') && !o.listeAttente
      if (subStatusFilter === 'en_attente_preparation') return o.etat.toLowerCase().includes('en attente de préparation')
      if (subStatusFilter === 'en_liste_attente') return o.listeAttente === true
      if (subStatusFilter === 'annule') return ef.includes('annul')
      return true
    })
  }

  if (dateFilter !== 'all') {
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    filteredOrders = filteredOrders.filter(o => {
      const orderDate = new Date(o.date)
      orderDate.setHours(0, 0, 0, 0)
      const diffDays = Math.floor((orderDate - today) / (1000 * 60 * 60 * 24))
      if (dateFilter === 'aujourd_hui') return diffDays === 0
      if (dateFilter === 'demain') return diffDays === 1
      if (dateFilter === 'apres_demain') return diffDays === 2
      if (dateFilter === 'cette_semaine') return diffDays >= 0 && diffDays <= 6
      if (dateFilter === 'ce_mois') return diffDays >= 0 && diffDays <= 30
      if (dateFilter === '3_mois') return diffDays >= 0 && diffDays <= 90
      if (dateFilter === 'custom' && customDate) {
        if (customDate.includes('|')) {
          const [sStr, eStr] = customDate.split('|')
          const sDate = new Date(sStr); sDate.setHours(0, 0, 0, 0)
          const eDate = new Date(eStr); eDate.setHours(23, 59, 59, 999)
          return orderDate >= sDate && orderDate <= eDate
        }
        const cDate = new Date(customDate)
        cDate.setHours(0, 0, 0, 0)
        return orderDate.getTime() === cDate.getTime()
      }
      return true
    })
  }

  if (timeFilter !== 'all') {
    filteredOrders = filteredOrders.filter(o => {
      const parts = o.heure.split(':')
      const h = parseInt(parts[0])
      const m = parseInt(parts[1] || 0)
      const mins = h * 60 + m
      if (timeFilter === 'petit_dejeuner') return mins >= 540 && mins < 660
      if (timeFilter === 'dejeuner') return mins >= 660 && mins < 960
      if (timeFilter === 'happy_hour') return mins >= 960 && mins < 1080
      if (timeFilter === 'diner') return mins >= 1080 && mins <= 1290
      if (timeFilter === 'custom' && customTime) {
        if (customTime.includes('-')) {
          const [fromStr, toStr] = customTime.split('-')
          const [fh, fm] = fromStr.split(':').map(Number)
          const [th, tm] = toStr.split(':').map(Number)
          return mins >= (fh * 60 + fm) && mins < (th * 60 + tm)
        }
        const [ch, cm] = customTime.split(':').map(Number)
        const customMins = ch * 60 + cm
        return mins >= customMins && mins < customMins + 30
      }
      return true
    })
  }

  if (searchQuery.trim()) {
    const q = searchQuery.toLowerCase().trim()
    filteredOrders = filteredOrders.filter(o =>
      o.client.toLowerCase().includes(q) ||
      o.id.toLowerCase().includes(q) ||
      o.numeroCommande.toLowerCase().includes(q) ||
      o.telephone.includes(q)
    )
  }

  const pendingAcceptanceCount = orders.filter(o => o.etat.toLowerCase().includes('nouvelle')).length

  const counts = {}
  statusColumns.forEach(col => {
    let matched = orders.filter(col.match)
    if (typeFilter !== 'all') {
      matched = matched.filter(o => {
        const t = o.type.toLowerCase()
        if (typeFilter === 'livraison') return t.includes('livraison')
        if (typeFilter === 'emporter') return t.includes('emporter')
        if (typeFilter === 'reservation') return t.includes('réservation')
        return true
      })
    }
    counts[col.key] = matched.length
  })

  const newOrderCounts = {
    livraison: orders.filter(o => o.etat.toLowerCase().includes('nouvelle') && o.type.toLowerCase().includes('livraison')).length,
    emporter: orders.filter(o => o.etat.toLowerCase().includes('nouvelle') && o.type.toLowerCase().includes('emporter')).length,
    reservation: orders.filter(o => o.etat.toLowerCase().includes('nouvelle') && o.type.toLowerCase().includes('réservation')).length,
  }

  const typeCounts = {
    all: orders.length,
    livraison: orders.filter(o => o.type.toLowerCase().includes('livraison')).length,
    emporter: orders.filter(o => o.type.toLowerCase().includes('emporter')).length,
    reservation: orders.filter(o => o.type.toLowerCase().includes('réservation')).length,
  }

  return (
    <div className={`app-layout ${sidebarCollapsed ? 'sidebar-hidden' : ''}`}>
      <Sidebar
        totalOrders={orders.length}
        pendingAcceptanceCount={pendingAcceptanceCount}
        collapsed={sidebarCollapsed}
        onToggle={() => setSidebarCollapsed(c => !c)}
        activePage={activePage}
        onPageChange={(page) => {
          setActivePage(page)
          if (page === 'dashboard' || page === 'offres' || page === 'menus') {
            setSidebarCollapsed(true)
          }
        }}
        onLogout={onLogout}
        currentUser={currentUser}
      />

      {activePage === 'dashboard' ? (
        <div className="main-area" style={{ position: 'relative' }}>
          <DashboardPage orders={orders} currentUser={currentUser} />
        </div>
      ) : activePage === 'offres' ? (
        <div className="main-area">
          <OffresPromotionnellesPage />
        </div>
      ) : activePage === 'menus' ? (
        <div className="main-area">
          <MenusPage />
        </div>
      ) : activePage === 'restaurant' ? (
        <div className="main-area">
          <RestaurantPage />
        </div>
      ) : activePage === 'comptes' ? (
        <div className="main-area">
          <UserAccountsPage />
        </div>
      ) : activePage === 'donnees' ? (
        <div className="main-area">
          <DonneesClientsPage />
        </div>
      ) : activePage === 'aide' ? (
        <div className="main-area">
          <AideSupportPage />
        </div>
      ) : activePage === 'mission' ? (
        <div className="main-area">
          <MissionGiveatsPage />
        </div>
      ) : activePage === 'cagnotte' ? (
        <div className="main-area">
          <CagnotteSolidairePage />
        </div>
      ) : activePage === 'aide_alimentaire' ? (
        <div className="main-area">
          <AideAlimentairePage />
        </div>
      ) : activePage === 'plan' ? (
        <div className="main-area">
          <FloorPlanPage
            rooms={rooms}
            onRoomsChange={handleRoomsChange}
            mode={planMode}
            assignMode={planAssignMode}
            assignOrder={planAssignOrder}
            onTableAction={handleTableAction}
            onBackFromAssign={handleBackFromAssign}
            orders={orders}
            onNavigateToReservations={handleNavigateToReservations}
            planDateFilter={planDateFilter}
            planTimeFilter={planTimeFilter}
            onPlanDateChange={setPlanDateFilter}
            onPlanTimeChange={setPlanTimeFilter}
            onOpenOrderModal={handleOpenOrderModalFromPlan}
          />
        </div>
      ) : (
      <div className="main-area">
        <OrderTypeTabs
          activeType={typeFilter}
          onTypeChange={(newType) => {
            setTypeFilter(newType)
            const isShortDateType = newType === 'livraison' || newType === 'emporter'
            if (isShortDateType) {
              const validShortKeys = ['all', 'aujourd_hui', 'demain', 'apres_demain']
              if (!validShortKeys.includes(dateFilter)) {
                setDateFilter('all')
                setCustomDate('')
              }
            }
          }}
          typeCounts={typeCounts}
          newOrderCounts={newOrderCounts}
          searchQuery={searchQuery}
          onSearchChange={setSearchQuery}
          subStatusFilter={subStatusFilter}
          onSubStatusChange={setSubStatusFilter}
          dateFilter={dateFilter}
          onDateChange={setDateFilter}
          customDate={customDate}
          onCustomDateChange={setCustomDate}
          timeFilter={timeFilter}
          onTimeChange={setTimeFilter}
          customTime={customTime}
          onCustomTimeChange={setCustomTime}
          onResetFilters={handleResetFilters}
          activeTab={activeTab}
          onExportClick={() => setShowExport(true)}
          onNavigateToPlan={handleNavigateToPlan}
        />

        <StatusTabs
          activeTab={activeTab}
          onTabChange={(tab) => { setActiveTab(tab); setSubStatusFilter('all'); }}
          counts={counts}
        />

        {isCompletedTab ? (
          <CompletedOrderTable
            orders={filteredOrders}
            onOrderClick={handleCompletedOrderClick}
          />
        ) : (
          <OrderList
            orders={filteredOrders}
            column={activeColumn}
            onOrderClick={handleOrderClick}
          />
        )}
      </div>
      )}

      {activePage === 'commandes' && (
        <>
          <FloatingPauseButton
            activeType={typeFilter}
            pauseStates={pauseStates}
            onPauseChange={(type, val) => setPauseStates(prev => ({ ...prev, [type]: val }))}
          />

          <BottomNav
            activeTab={activeTab}
            onTabChange={(tab) => { setActiveTab(tab); setSubStatusFilter('all'); }}
            counts={counts}
          />
        </>
      )}

      {selectedOrder && (
        <OrderModal
          order={selectedOrder}
          action={modalAction}
          onClose={handleCloseModal}
          onUpdate={handleUpdateOrder}
          allOrders={orders}
          onSwitchOrder={handleSwitchOrder}
          onCancelNotify={(order) => pushNotification(order, 'cancel')}
          onOpenPlanForAssign={handleOpenPlanForAssign}
        />
      )}

      {completedDetailOrder && (
        <CompletedOrderModal
          order={completedDetailOrder}
          onClose={() => setCompletedDetailOrder(null)}
          allOrders={orders}
          onSwitchOrder={(member) => {
            setCompletedDetailOrder(member)
          }}
        />
      )}

      {showExport && (
        <ExportPopup onClose={() => setShowExport(false)} />
      )}

      <NotificationPopup
        notifications={notifications}
        onDismissNotification={dismissNotification}
        onOrderClick={(order) => {
          setSelectedOrder(order)
          setModalAction(getModalAction(order))
        }}
      />

      <div style={{ position: 'fixed', top: 8, right: 8, zIndex: 9999 }}>
        <ApiStatusIndicator
          apiStatus={api.apiStatus}
          apiError={api.apiError}
          lastSync={api.lastSync}
          onRefresh={api.refresh}
          isSyncing={api.isSyncing}
        />
      </div>

      {fullScreenNotif && (
        <div className="fullscreen-notif-overlay" style={{ background: fullScreenNotif.eventType === 'cancel' ? '#700CBF' : '#FF9800' }} onClick={() => setFullScreenNotif(null)}>
          <button className="fullscreen-notif-close" onClick={() => setFullScreenNotif(null)}><X size={28} /></button>
          <div className="fullscreen-notif-circle" style={{ background: fullScreenNotif.eventType === 'cancel' ? 'rgba(255,255,255,0.15)' : 'rgba(255,255,255,0.2)' }}>
            <span className="fullscreen-notif-count">{fullScreenNotif.eventType === 'cancel' ? '-1' : '1'}</span>
          </div>
          <h2 className="fullscreen-notif-title">
            {fullScreenNotif.eventType === 'cancel' 
              ? 'Vous avez une réservation de table annulée.'
              : `Vous avez 1 nouvelle commande`}
          </h2>
          <p className="fullscreen-notif-type" style={{ color: fullScreenNotif.eventType === 'cancel' ? '#FFD54F' : '#700CBF' }}>
            {fullScreenNotif.order?.type || 'Commande'}
          </p>
          <p className="fullscreen-notif-sub">en attente d'acceptation</p>
          <button className="fullscreen-notif-link" onClick={() => { setFullScreenNotif(null); if (fullScreenNotif.order) { handleOrderClick(fullScreenNotif.order) } }}>
            voir la commande {fullScreenNotif.order?.numeroCommande || ''}
          </button>
        </div>
      )}
    </div>
  )
}

export default App
