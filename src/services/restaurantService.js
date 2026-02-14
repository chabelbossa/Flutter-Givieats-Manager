import { apiGet, apiPost, RESTAURANT_ID } from './apiClient'

export async function fetchRestaurantProfile() {
  return apiGet(`/details-restaurants/${RESTAURANT_ID}`, { accept: 'application/ld+json' })
}

export async function fetchFeedbackClients() {
  return apiGet('/feedback-clients')
}

export async function fetchFaqRestaurant() {
  return apiGet('/faq-restaurants')
}

export async function fetchTagRestaurants() {
  return apiGet('/tag-restaurants')
}

export async function fetchCuisineTypes() {
  return apiGet('/type-cuisines')
}

export async function fetchTagsByCuisine(cuisineTypeId) {
  if (!cuisineTypeId) return apiGet('/tag-restaurants')
  return apiGet(`/tag-restaurants?typeCuisine=${cuisineTypeId}`)
}

const DAYS_MAP = {
  Monday: 'Lundi',
  Tuesday: 'Mardi',
  Wednesday: 'Mercredi',
  Thursday: 'Jeudi',
  Friday: 'Vendredi',
  Saturday: 'Samedi',
  Sunday: 'Dimanche',
}

function parseTime(isoStr) {
  if (!isoStr) return null
  try {
    const d = new Date(isoStr)
    const h = String(d.getUTCHours()).padStart(2, '0')
    const m = String(d.getUTCMinutes()).padStart(2, '0')
    return `${h}:${m}`
  } catch {
    return null
  }
}

export function mapApiRestaurant(data) {
  if (!data) return null

  const DAYS_EN = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']

  const horaires = DAYS_EN.map(dayEn => {
    const dayFr = DAYS_MAP[dayEn]
    const enabled = data[`isAvailableOn${dayEn}`] ?? true

    const resBreakOpen = parseTime(data[`reservationOpenedHourForBreakFastOn${dayEn}`])
    const resBreakClose = parseTime(data[`reservationClosedHourForBreakfastOn${dayEn}`] || data[`reservationClosedHourForBreakFastOn${dayEn}`])
    const resLunchOpen = parseTime(data[`reservationOpenedHourForLaunchOn${dayEn}`] || data[`reservationOpenedHourForLunchOn${dayEn}`])
    const resLunchClose = parseTime(data[`reservationClosedHourForLaunchOn${dayEn}`] || data[`reservationClosedHourForLunchOn${dayEn}`])
    const resDinnerOpen = parseTime(data[`reservationOpenedHourForDinnerOn${dayEn}`])
    const resDinnerClose = parseTime(data[`reservationClosedHourForDinnerOn${dayEn}`])

    return {
      jour: dayFr,
      enabled,
      reservation: {
        petitDejeuner: { enabled: !!(resBreakOpen && resBreakClose), debut: resBreakOpen || '07:00', fin: resBreakClose || '10:00' },
        dejeuner: { enabled: !!(resLunchOpen && resLunchClose), debut: resLunchOpen || '12:00', fin: resLunchClose || '14:30' },
        diner: { enabled: !!(resDinnerOpen && resDinnerClose), debut: resDinnerOpen || '19:00', fin: resDinnerClose || '22:30' },
      },
      emporterLivraison: {
        petitDejeuner: { enabled: false, debut: '07:00', fin: '10:00' },
        dejeuner: { enabled: data.supporteEmporter || data.supporteLivraison, debut: '11:30', fin: '14:30' },
        diner: { enabled: data.supporteEmporter || data.supporteLivraison, debut: '18:30', fin: '22:00' },
      },
    }
  })

  const dishPhotos = [
    data.contentUrlPhotoPlatBanniere1 || null,
    data.contentUrlPhotoPlatBanniere2 || null,
    data.contentUrlPhotoPlatBanniere3 || null,
    data.contentUrlPhotoPlatBanniere4 || null,
  ]

  const interiorPhotos = []
  for (let i = 1; i <= 10; i++) {
    const url = data[`contentUrlPhotoInterieur${i}`]
    if (url) interiorPhotos.push(url)
  }

  const tags = (data.tags || []).map(t => {
    if (typeof t === 'string') return t
    return t.titre || t.nom || t.name || ''
  }).filter(Boolean)

  const modeCommande = data.modeCommandeProposee || []

  return {
    nom: data.nomRestaurant || '',
    adresse: data.adressePostale || '',
    telephone: data.numeroTelephoneRestaurant || '',
    telephoneReservation: data.numeroTelephoneReservation || '',
    email: data.emailRestaurant || '',
    siret: data.numeroSiret !== 'null' ? data.numeroSiret || '' : '',
    tva: data.numeroTVA !== 'null' ? data.numeroTVA || '' : '',
    coverImage: data.contentUrlPhotoRestaurant || null,
    logo: data.contentUrlLogoRestaurant || null,
    dishPhotos,
    interiorPhotos,
    dishMediaTab: 'photos',
    interiorMediaTab: 'photos',
    horaires,
    closedDays: data.unavailableDates || [],
    commandes: {
      reservation: modeCommande.includes('Sur Place') || data.supporteSurPlace,
      emporter: modeCommande.includes('Emporter') || data.supporteEmporter,
      livraison: modeCommande.includes('Livraison') || data.supporteLivraison,
    },
    ticketsRestaurant: (data.restaurantTicketsAccepted || []).map(t => typeof t === 'string' ? t : t.key || '').filter(Boolean),
    categorie: data.type?.['@type'] || 'Cuisine française',
    tags,
    details: { toilettes: true, terrasse: true, handicape: true },
    precisions: '',
    equipe: (data.personnels || []).map((p, i) => ({
      id: p.id || i + 1,
      nom: p.nom || p.name || `Membre ${i + 1}`,
      role: p.role || p.poste || '',
      photo: p.photo || p.contentUrl || null,
    })),
    histoire: '',
    _apiData: data,
  }
}
