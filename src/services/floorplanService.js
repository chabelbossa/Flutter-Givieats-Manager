import { apiGet, apiPost, apiPatch, apiDelete, RESTAURANT_ID } from './apiClient'
import { mapApiRoomToFrontend, mapApiCharteToFrontend, mapFrontendRoomToApi, mapFrontendTableToApi, mapFrontendDecorationToApi } from './dataMappers'

export async function fetchRooms() {
  const result = await apiGet(`/details-restaurants/${RESTAURANT_ID}/salles`)

  if (!result.ok) {
    console.warn('[FloorplanService] Failed to fetch rooms:', result.error)
    return { ok: false, rooms: [], error: result.error }
  }

  const rawRooms = Array.isArray(result.data) ? result.data : (result.data?.['hydra:member'] || [])

  const rooms = []
  for (const rawRoom of rawRooms) {
    const room = mapApiRoomToFrontend(rawRoom)
    if (!room) continue

    if (!rawRoom.tables || rawRoom.tables.length === 0) {
      const tablesResult = await apiGet(`/salles-restaurants/${rawRoom.id}/tables`)
      if (tablesResult.ok) {
        const rawTables = Array.isArray(tablesResult.data) ? tablesResult.data : (tablesResult.data?.['hydra:member'] || [])
        const { mapApiTableToFrontend } = await import('./dataMappers')
        room.tables = rawTables.map(mapApiTableToFrontend).filter(Boolean)
      }
    }

    if (!rawRoom.decorations || rawRoom.decorations.length === 0) {
      const decosResult = await apiGet(`/salles-restaurants/${rawRoom.id}/decorations`)
      if (decosResult.ok) {
        const rawDecos = Array.isArray(decosResult.data) ? decosResult.data : (decosResult.data?.['hydra:member'] || [])
        const { mapApiDecorationToFrontend } = await import('./dataMappers')
        room.decorations = rawDecos.map(mapApiDecorationToFrontend).filter(Boolean)
      }
    }

    rooms.push(room)
  }

  return { ok: true, rooms, count: rooms.length }
}

export async function fetchCharte() {
  const result = await apiGet(`/details-restaurants/${RESTAURANT_ID}/charte-plan-tables`)

  if (!result.ok) {
    console.warn('[FloorplanService] Failed to fetch charte:', result.error)
    return { ok: false, charte: null, error: result.error }
  }

  const rawCharte = Array.isArray(result.data) ? result.data[0] : result.data
  return { ok: true, charte: mapApiCharteToFrontend(rawCharte) }
}

export async function createRoom(roomData) {
  const apiData = mapFrontendRoomToApi(roomData)
  apiData.restaurant = `/api/details-restaurants/${RESTAURANT_ID}`
  return apiPost('/salles-restaurant/new', apiData)
}

export async function updateRoom(apiRoomId, roomData) {
  const apiData = mapFrontendRoomToApi(roomData)
  return apiPatch(`/salles-restaurant/${apiRoomId}/update-patch`, apiData)
}

export async function updateRoomWithImage(apiRoomId, formData) {
  return apiPost(`/salles-restaurant/${apiRoomId}/update-file`, formData)
}

export async function deleteRoom(apiRoomId) {
  return apiDelete(`/salles-restaurant/${apiRoomId}/delete`)
}

export async function createTable(tableData, apiSalleId) {
  const apiData = mapFrontendTableToApi(tableData, apiSalleId)
  return apiPost('/tables-restaurant/new', apiData)
}

export async function updateTable(apiTableId, tableData, apiSalleId) {
  const apiData = mapFrontendTableToApi(tableData, apiSalleId)
  return apiPatch(`/tables-restaurant/${apiTableId}/update`, apiData)
}

export async function deleteTable(apiTableId) {
  return apiDelete(`/tables-restaurant/${apiTableId}/delete`)
}

export async function createDecoration(decoData, apiSalleId) {
  const apiData = mapFrontendDecorationToApi(decoData, apiSalleId)
  return apiPost('/decoration-salles-restaurant/new', apiData)
}

export async function updateDecoration(apiDecoId, decoData, apiSalleId) {
  const apiData = mapFrontendDecorationToApi(decoData, apiSalleId)
  return apiPatch(`/decoration-salles-restaurant/${apiDecoId}/update`, apiData)
}

export async function deleteDecoration(apiDecoId) {
  return apiDelete(`/decoration-salles-restaurant/${apiDecoId}/delete`)
}

export async function createCharte(charteData) {
  return apiPost('/charte-graphique-plan-table/new', {
    restaurant: `/api/details-restaurants/${RESTAURANT_ID}`,
    ...charteData,
  })
}

export async function updateCharte(apiCharteId, charteData) {
  return apiPatch(`/charte-graphique-plan-table/${apiCharteId}/update`, charteData)
}

export async function generateQrCode(tableId, options = {}) {
  return apiPost('/qrcodes/generer', {
    table: `/api/tables-restaurants/${tableId}`,
    ...options,
  })
}
