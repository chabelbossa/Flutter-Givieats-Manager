import { apiGet, apiPost, apiPatch, apiDelete, RESTAURANT_ID } from './apiClient'

export async function fetchMenus() {
  return apiGet(`/details-restaurants/${RESTAURANT_ID}/menus-restaurant`, { accept: 'application/ld+json' })
}

export async function createMenu(data) {
  const payload = { ...data, restaurant: `/api/details-restaurants/${RESTAURANT_ID}` }
  return apiPost('/menus-restaurant/new', payload)
}

export async function updateMenu(id, data) {
  const payload = { ...data, restaurant: `/api/details-restaurants/${RESTAURANT_ID}` }
  const createRes = await apiPost('/menus-restaurant/new', payload)
  if (createRes.ok && id) {
    try { await apiDelete(`/menus-restaurant/${id}/delete`) } catch {}
  }
  return createRes
}

export async function deleteMenu(id) {
  return apiDelete(`/menus-restaurant/${id}/delete`)
}

export async function fetchCategories() {
  return apiGet(`/details-restaurants/${RESTAURANT_ID}/categories-menus-restaurant`, { accept: 'application/ld+json' })
}

export async function createCategory(data) {
  const payload = { ...data, restaurant: `/api/details-restaurants/${RESTAURANT_ID}` }
  return apiPost('/categories-menus-restaurant/new', payload)
}

export async function updateCategory(id, data) {
  const payload = { ...data, restaurant: `/api/details-restaurants/${RESTAURANT_ID}` }
  const createRes = await apiPost('/categories-menus-restaurant/new', payload)
  if (createRes.ok && id) {
    try { await apiDelete(`/categories-menus-restaurant/${id}/delete`) } catch {}
  }
  return createRes
}

export async function deleteCategory(id) {
  return apiDelete(`/categories-menus-restaurant/${id}/delete`)
}

export async function fetchDishes() {
  return apiGet(`/details-restaurants/${RESTAURANT_ID}/plats-categories-menus-restaurant`, { accept: 'application/ld+json' })
    .then(res => {
      if (!res.ok || !res.data) {
        return apiGet(`/details-restaurants/${RESTAURANT_ID}/plats-menus-restaurant`, { accept: 'application/ld+json' })
      }
      return res
    })
}

export async function createDish(data) {
  const payload = { ...data, restaurant: `/api/details-restaurants/${RESTAURANT_ID}` }
  return apiPost('/plats-categories-menus-restaurant/new', payload)
    .then(res => {
      if (!res.ok) return apiPost('/plats-menus-restaurant/new', payload)
      return res
    })
}

export async function updateDish(id, data) {
  return createDish(data)
}

export async function deleteDish(id) {
  return apiDelete(`/plats-categories-menus-restaurant/${id}/delete`)
    .then(res => {
      if (!res.ok) return apiDelete(`/plats-menus-restaurant/${id}/delete`)
      return res
    })
}

export async function uploadDishImage(id, file) {
  const formData = new FormData()
  formData.append('image', file)
  return apiPost(`/plats-categories-menus-restaurant/${id}/image`, formData)
    .then(res => {
      if (!res.ok) return apiPost(`/plats/${id}/image`, formData)
      return res
    })
}

export async function fetchSupplements() {
  return apiGet(`/details-restaurants/${RESTAURANT_ID}/supplements-plats-restaurant`, { accept: 'application/ld+json' })
    .then(res => {
      if (!res.ok || !res.data) {
        return apiGet(`/details-restaurants/${RESTAURANT_ID}/supplement-plats-restaurant`, { accept: 'application/ld+json' })
      }
      return res
    })
}

export async function createSupplement(data) {
  const payload = { ...data, restaurant: `/api/details-restaurants/${RESTAURANT_ID}` }
  return apiPost('/supplements-plats-restaurant/new', payload)
    .then(res => {
      if (!res.ok) return apiPost('/supplement-plats-restaurant/new', payload)
      return res
    })
}

export async function updateSupplement(id, data) {
  return createSupplement(data)
}

export async function deleteSupplement(id) {
  return apiDelete(`/supplements-plats-restaurant/${id}/delete`)
    .then(res => {
      if (!res.ok) return apiDelete(`/supplement-plats-restaurant/${id}/delete`)
      return res
    })
}

export async function fetchSupplementGroups() {
  return apiGet(`/details-restaurants/${RESTAURANT_ID}/groupes-supplements-restaurant`, { accept: 'application/ld+json' })
    .then(res => {
      if (!res.ok || !res.data) {
        return apiGet(`/details-restaurants/${RESTAURANT_ID}/groupe-supplements-restaurant`, { accept: 'application/ld+json' })
      }
      return res
    })
}

export async function createSupplementGroup(data) {
  const payload = { ...data, restaurant: `/api/details-restaurants/${RESTAURANT_ID}` }
  return apiPost('/groupes-supplements-restaurant/new', payload)
    .then(res => {
      if (!res.ok) return apiPost('/groupe-supplements-restaurant/new', payload)
      return res
    })
}

export async function updateSupplementGroup(id, data) {
  return createSupplementGroup(data)
}

export async function deleteSupplementGroup(id) {
  return apiDelete(`/groupes-supplements-restaurant/${id}/delete`)
    .then(res => {
      if (!res.ok) return apiDelete(`/groupe-supplements-restaurant/${id}/delete`)
      return res
    })
}

function extractList(res) {
  if (!res.ok || !res.data) return []
  if (Array.isArray(res.data)) return res.data
  return res.data['hydra:member'] || res.data.member || []
}

export function mapApiMenu(m) {
  const horaires = m.horaires || {}
  const ete = horaires.ete || null

  const types = []
  if (m.forDeliveryOrTakeAway) types.push('livraison_emporter')
  if (m.forOnSite) types.push('sur_place')

  const jours = []
  const DAYS_MAP = { Monday: 'Lundi', Tuesday: 'Mardi', Wednesday: 'Mercredi', Thursday: 'Jeudi', Friday: 'Vendredi', Saturday: 'Samedi', Sunday: 'Dimanche' }
  Object.entries(DAYS_MAP).forEach(([en, fr]) => {
    if (m[`availableOn${en}`]) jours.push(fr)
  })

  return {
    id: m.id || m['@id'],
    apiId: m.id || (m['@id'] ? m['@id'].split('/').pop() : null),
    nom: m.titreMenu || m.nom || m.name || '',
    description: m.description || '',
    actif: m.isVisibleOnClientWebSite ?? m.online ?? m.actif ?? m.active ?? true,
    categorieIds: (m.categories || []).map(c => typeof c === 'string' ? c.split('/').pop() : c.id || c),
    image: m.image || m.imageUrl || null,
    horaires: m.horaires || null,
    jours: jours.length > 0 ? jours : (horaires.jours || ['Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche']),
    heureDebut: m.hourForOpenning || horaires.heureDebut || '12:00',
    heureFin: m.hourForClose || horaires.heureFin || '15:00',
    types: types.length > 0 ? types : (m.types || horaires.types || ['livraison_emporter', 'sur_place']),
    showSummerHours: !!m.availableOnSummer || !!ete,
    summerJours: ete?.jours || ['Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche'],
    summerHeureDebut: m.summerOpeningHour || ete?.heureDebut || '12:00',
    summerHeureFin: m.summerCloseHour || ete?.heureFin || '19:00',
    dateDebut: m.dateDebut || null,
    dateFin: m.dateFin || null,
    ordre: m.ordre ?? m.position ?? 0,
    plats: m.plats || [],
    _source: 'api',
  }
}

export function mapApiCategory(c) {
  const singleMenuId = c.menu ? (typeof c.menu === 'string' ? c.menu.split('/').pop() : c.menu.id || c.menu) : null
  const menuIds = c.menuIds || (singleMenuId ? [singleMenuId] : [])
  return {
    id: c.id || c['@id'],
    apiId: c.id || (c['@id'] ? c['@id'].split('/').pop() : null),
    nom: c.nom || c.name || '',
    description: c.description || '',
    actif: c.actif ?? c.active ?? true,
    platIds: (c.plats || []).map(p => typeof p === 'string' ? p.split('/').pop() : p.id || p),
    ordre: c.ordre ?? c.position ?? 0,
    menuId: singleMenuId,
    menuIds: menuIds,
    channel: c.channel || 'sur_place',
    _default: c._default || false,
    _source: 'api',
  }
}

export function mapApiDish(d) {
  return {
    id: d.id || d['@id'],
    apiId: d.id || (d['@id'] ? d['@id'].split('/').pop() : null),
    nom: d.nom || d.name || '',
    description: d.description || '',
    prix: parseFloat(d.prix || d.price || 0),
    image: d.image || d.imageUrl || null,
    actif: d.actif ?? d.active ?? true,
    allergenes: d.allergenes || d.allergens || [],
    disponible: d.disponible ?? d.available ?? true,
    categorieId: d.categorie ? (typeof d.categorie === 'string' ? d.categorie.split('/').pop() : d.categorie.id || d.categorie) : null,
    supplementGroupIds: (d.groupeSupplements || d.supplementGroups || []).map(s => typeof s === 'string' ? s.split('/').pop() : s.id || s),
    ordre: d.ordre ?? d.position ?? 0,
    tempsPreparation: d.tempsPreparation || null,
    tags: d.tags || [],
    _source: 'api',
  }
}

export function mapApiSupplement(s) {
  return {
    id: s.id || s['@id'],
    apiId: s.id || (s['@id'] ? s['@id'].split('/').pop() : null),
    nom: s.nom || s.name || '',
    description: s.description || '',
    prix: parseFloat(s.prix || s.price || 0),
    actif: s.actif ?? s.active ?? true,
    image: s.image || s.imageUrl || null,
    groupeId: s.groupeSupplement ? (typeof s.groupeSupplement === 'string' ? s.groupeSupplement.split('/').pop() : s.groupeSupplement.id || s.groupeSupplement) : null,
    ordre: s.ordre ?? s.position ?? 0,
    _source: 'api',
  }
}

export function mapApiSupplementGroup(g) {
  return {
    id: g.id || g['@id'],
    apiId: g.id || (g['@id'] ? g['@id'].split('/').pop() : null),
    nom: g.nom || g.name || '',
    description: g.description || '',
    type: g.type || 'multiple',
    obligatoire: g.obligatoire ?? g.required ?? false,
    min: g.min ?? g.minimum ?? 0,
    max: g.max ?? g.maximum ?? null,
    actif: g.actif ?? g.active ?? true,
    supplementIds: (g.supplements || []).map(s => typeof s === 'string' ? s.split('/').pop() : s.id || s),
    platIds: (g.plats || []).map(p => typeof p === 'string' ? p.split('/').pop() : p.id || p),
    ordre: g.ordre ?? g.position ?? 0,
    _source: 'api',
  }
}

export function buildMenuPayload(menu) {
  const DAYS_FR_TO_EN = { Lundi: 'Monday', Mardi: 'Tuesday', Mercredi: 'Wednesday', Jeudi: 'Thursday', Vendredi: 'Friday', Samedi: 'Saturday', Dimanche: 'Sunday' }
  const jours = menu.jours || ['Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche']
  const types = menu.types || []

  const payload = {
    titreMenu: menu.nom,
    description: menu.description || '',
    isVisibleOnClientWebSite: menu.actif ?? true,
    online: menu.actif ?? true,
    forDeliveryOrTakeAway: types.includes('livraison_emporter'),
    forOnSite: types.includes('sur_place'),
    hourForOpenning: menu.heureDebut || '12:00',
    hourForClose: menu.heureFin || '15:00',
  }

  Object.entries(DAYS_FR_TO_EN).forEach(([fr, en]) => {
    payload[`availableOn${en}`] = jours.includes(fr)
  })

  if (menu.showSummerHours) {
    payload.availableOnSummer = true
    payload.summerOpeningHour = menu.summerHeureDebut || '12:00'
    payload.summerCloseHour = menu.summerHeureFin || '19:00'
  }

  if (menu.categorieIds?.length) {
    payload.categories = menu.categorieIds.map(id => `/api/categories-menus-restaurant/${id}`)
  }

  return payload
}

export function buildCategoryPayload(cat) {
  const payload = {
    nom: cat.nom,
    description: cat.description || '',
    actif: cat.actif ?? true,
    ordre: cat.ordre ?? 0,
  }
  const menuIds = cat.menuIds || (cat.menuId ? [cat.menuId] : [])
  if (menuIds.length > 0) payload.menu = menuIds[0]
  if (cat.channel) payload.channel = cat.channel
  return payload
}

export function buildDishPayload(dish) {
  const payload = {
    nom: dish.nom,
    description: dish.description || '',
    prix: dish.prix || 0,
    actif: dish.actif ?? true,
    disponible: dish.disponible ?? true,
    allergenes: dish.allergenes || [],
    tempsPreparation: dish.tempsPreparation || null,
    tags: dish.tags || [],
    ordre: dish.ordre ?? 0,
  }
  if (dish.categorieId) payload.categorie = dish.categorieId
  if (dish.supplementGroupIds?.length) payload.groupeSupplements = dish.supplementGroupIds
  return payload
}

export function buildSupplementPayload(supp) {
  const payload = {
    nom: supp.nom,
    description: supp.description || '',
    prix: supp.prix || 0,
    actif: supp.actif ?? true,
    ordre: supp.ordre ?? 0,
  }
  if (supp.groupeId) payload.groupeSupplement = supp.groupeId
  return payload
}

export function buildSupplementGroupPayload(group) {
  return {
    nom: group.nom,
    description: group.description || '',
    type: group.type || 'multiple',
    obligatoire: group.obligatoire ?? false,
    min: group.min ?? 0,
    max: group.max || null,
    actif: group.actif ?? true,
    supplements: group.supplementIds || [],
    plats: group.platIds || [],
    ordre: group.ordre ?? 0,
  }
}

export { extractList }
