import { apiGet, apiPost, RESTAURANT_ID } from './apiClient'
import { mapApiOrderToFrontend, mapApiReservationToFrontend } from './dataMappers'

export async function fetchOrders() {
  const result = await apiGet(`/restaurants/${RESTAURANT_ID}/commandes-recues`)

  if (!result.ok) {
    console.warn('[OrdersService] Failed to fetch orders:', result.error)
    return { ok: false, orders: [], error: result.error }
  }

  const rawOrders = Array.isArray(result.data) ? result.data : (result.data?.['hydra:member'] || [])
  const orders = rawOrders.map(mapApiOrderToFrontend).filter(Boolean)

  return { ok: true, orders, count: orders.length }
}

export async function fetchReservations() {
  const result = await apiGet('/reservation-clients')

  if (!result.ok) {
    console.warn('[OrdersService] Failed to fetch reservations:', result.error)
    return { ok: false, reservations: [], error: result.error }
  }

  const rawReservations = Array.isArray(result.data) ? result.data : (result.data?.['hydra:member'] || [])
  const reservations = rawReservations.map(mapApiReservationToFrontend).filter(Boolean)

  return { ok: true, reservations, count: reservations.length }
}

export async function acceptOrder(apiOrderId) {
  return apiPost(`/restaurants/commandes/${apiOrderId}/accepter`)
}

export async function refuseOrder(apiOrderId, reason = '') {
  return apiPost(`/restaurants/commandes/${apiOrderId}/refuser`, reason ? { motif: reason } : null)
}

export async function startPreparation(apiOrderId) {
  return apiPost(`/restaurants/commandes/${apiOrderId}/demarrer-preparation`)
}

export async function markReady(apiOrderId) {
  return apiPost(`/restaurants/commandes/${apiOrderId}/marquer-prete`)
}

export async function startDelivery(apiOrderId) {
  return apiPost(`/restaurants/commandes/${apiOrderId}/demarrer-livraison`)
}

export async function markDelivered(apiOrderId) {
  return apiPost(`/restaurants/commandes/${apiOrderId}/marquer-livree`)
}

export async function markConsumed(apiOrderId) {
  return apiPost(`/restaurants/commandes/${apiOrderId}/marquer-consommee`)
}

export async function cancelOrder(apiOrderId) {
  return apiPost(`/clients/commandes/${apiOrderId}/annuler`)
}

export async function startService(apiOrderId) {
  return apiPost(`/commandes-clients/${apiOrderId}/start-service`)
}

export async function endOrExtendService(apiOrderId, action = 'end', extraMinutes = 0) {
  return apiPost(`/commandes-clients/${apiOrderId}/end-or-extend-service`, {
    action,
    ...(extraMinutes ? { extraMinutes } : {}),
  })
}

export async function createManualReservation(data) {
  return apiPost('/reservations-presentielles/creer', {
    restaurant: `/api/details-restaurants/${RESTAURANT_ID}`,
    ...data,
  })
}

export async function createReservationWithoutMeals(data) {
  return apiPost('/reservations-clients/creer-sans-plats', {
    restaurant: `/api/details-restaurants/${RESTAURANT_ID}`,
    ...data,
  })
}

export async function checkTableAvailabilityByDate(date) {
  return apiGet(`/restaurants/${RESTAURANT_ID}/table-disponibilite-date?date=${encodeURIComponent(date)}`)
}

export async function checkTableAvailabilityByGuests(convives) {
  return apiGet(`/restaurants/${RESTAURANT_ID}/table-disponibilite-convives?convives=${convives}`)
}

export async function sendOrderConfirmationEmail(apiOrderId) {
  return apiPost(`/restaurants/commandes/${apiOrderId}/envoyer-confirmation-email`)
}
