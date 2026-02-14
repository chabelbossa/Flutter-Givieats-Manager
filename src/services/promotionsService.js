import { apiGet, apiPost, apiPatch, apiDelete, RESTAURANT_ID } from './apiClient'

export async function fetchLoyaltyProgram() {
  return apiGet(`/restaurants/${RESTAURANT_ID}/programme-fidelite`)
}

export async function updateLoyaltyProgram(data) {
  return apiPatch(`/restaurants/${RESTAURANT_ID}/programme-fidelite`, data)
}

export async function fetchPromotions() {
  return apiGet(`/restaurants/${RESTAURANT_ID}/promotions`)
}

export async function createPromotion(data) {
  return apiPost(`/restaurants/${RESTAURANT_ID}/promotions`, data)
}

export async function updatePromotion(id, data) {
  return apiPatch(`/promotions/${id}`, data)
}

export async function deletePromotion(id) {
  return apiDelete(`/promotions/${id}`)
}

export function mapApiPromotion(apiPromo) {
  return {
    id: apiPromo.id || apiPromo['@id'],
    apiId: apiPromo.id || (apiPromo['@id'] ? apiPromo['@id'].split('/').pop() : null),
    type: apiPromo.typeReduction || 'pourcentage',
    value: apiPromo.valeur || apiPromo.valeurReduction || 0,
    categories: apiPromo.categories || [],
    targetAudience: apiPromo.ciblage || 'tous',
    color: apiPromo.couleur || 'orange',
    startDate: apiPromo.dateDebut || null,
    endDate: apiPromo.dateFin || null,
    allTime: apiPromo.toutLeTemps ?? (!apiPromo.dateDebut && !apiPromo.dateFin),
    active: apiPromo.actif ?? apiPromo.active ?? true,
    minOrder: apiPromo.minimumCommande || null,
    maxDiscount: apiPromo.reductionMax || null,
    minItems: apiPromo.minimumArticles || null,
    description: apiPromo.description || '',
    name: apiPromo.nom || '',
    createdAt: apiPromo.createdAt || apiPromo.dateCreation || null,
    _source: 'api',
  }
}

export function buildApiPromotion(promo) {
  const payload = {
    typeReduction: promo.type || 'pourcentage',
    valeur: promo.value,
    categories: promo.categories || [],
    ciblage: promo.targetAudience || 'tous',
    couleur: promo.color || 'orange',
    actif: promo.active ?? true,
    toutLeTemps: promo.allTime ?? true,
    nom: promo.name || '',
    description: promo.description || '',
  }
  if (!promo.allTime) {
    if (promo.startDate) payload.dateDebut = promo.startDate
    if (promo.endDate) payload.dateFin = promo.endDate
  }
  if (promo.minOrder) payload.minimumCommande = promo.minOrder
  if (promo.maxDiscount) payload.reductionMax = promo.maxDiscount
  if (promo.minItems) payload.minimumArticles = promo.minItems
  return payload
}
