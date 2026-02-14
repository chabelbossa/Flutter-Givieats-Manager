import { apiGet, RESTAURANT_ID } from './apiClient'

export async function fetchDashboardStats(params = {}) {
  const query = new URLSearchParams()
  if (params.dateFrom) query.set('dateFrom', params.dateFrom)
  if (params.dateTo) query.set('dateTo', params.dateTo)
  if (params.type) query.set('type', params.type)
  if (params.service) query.set('service', params.service)

  const qs = query.toString()
  const result = await apiGet(`/restaurants/${RESTAURANT_ID}/statistiques${qs ? `?${qs}` : ''}`)

  if (result.ok && result.data) {
    return { ok: true, stats: result.data }
  }
  return { ok: false, stats: null, error: result.error }
}

const CATEGORY_KEYWORDS = {
  entree: [
    'salade', 'tartare', 'soupe', 'velouté', 'bruschetta', 'carpaccio',
    'ceviche', 'terrine', 'rillettes', 'caponata', 'rouleaux', 'rouleaux de',
    'samoussa', 'nems', 'nem', 'spring roll', 'entrée', 'foie gras',
    'houmous', 'hummus', 'guacamole', 'tapas', 'mezze', 'antipasti',
    'gaspacho', 'minestrone', 'bouillon', 'assiette de', 'planche',
  ],
  plat: [
    'burger', 'pizza', 'tagliatelle', 'pâtes', 'pasta', 'poulet', 'boeuf',
    'bœuf', 'saumon', 'steak', 'entrecôte', 'côte', 'filet', 'magret',
    'risotto', 'tacos', 'wrap', 'sandwich', 'plat', 'gratin', 'parmentier',
    'curry', 'wok', 'pad thai', 'couscous', 'tajine', 'lasagne',
    'carbonara', 'bolognaise', 'frites', 'gnocchi', 'ravioli', 'canard',
    'agneau', 'porc', 'thon', 'cabillaud', 'dorade', 'loup', 'bar',
    'paella', 'chili', 'blanquette', 'bourguignon', 'pot-au-feu',
    'quiche', 'croque', 'club', 'bowl', 'poke',
  ],
  dessert: [
    'crème', 'crème brûlée', 'tiramisu', 'mousse', 'tarte', 'fondant',
    'gâteau', 'cake', 'brownie', 'cookie', 'glace', 'sorbet', 'panna cotta',
    'profiterole', 'éclair', 'macaron', 'mille-feuille', 'crêpe', 'pancake',
    'waffle', 'cheesecake', 'dessert', 'chocolat', 'fruit', 'sabaillon',
    'pain perdu', 'île flottante', 'clafoutis', 'compote', 'crumble',
    'moelleux', 'financier', 'madeleine',
  ],
  boisson: [
    'coca', 'cola', 'eau', 'jus', 'limonade', 'orangina', 'sprite', 'fanta',
    'bière', 'vin', 'champagne', 'cocktail', 'mojito', 'spritz', 'café',
    'thé', 'infusion', 'smoothie', 'milkshake', 'soda', 'boisson', 'perrier',
    'evian', 'san pellegrino', 'schweppes', 'ice tea', 'kombucha',
    'citronnade', 'diabolo', 'sirop', 'apéritif', 'digestif', 'rhum',
    'whisky', 'vodka', 'gin', 'pastis', 'sangria', 'thé glacé',
  ],
}

export function classifyRepas(nom) {
  const lower = (nom || '').toLowerCase().trim()
  if (!lower) return 'plat'

  for (const [category, keywords] of Object.entries(CATEGORY_KEYWORDS)) {
    for (const kw of keywords) {
      if (lower.includes(kw)) return category
    }
  }
  return 'plat'
}

export function computeTopMenuItems(orders) {
  const counts = { entree: {}, plat: {}, dessert: {}, boisson: {} }

  const categoryNormalize = {
    'entrée': 'entree', 'entree': 'entree', 'entrées': 'entree', 'entrees': 'entree', 'starter': 'entree',
    'plat': 'plat', 'plats': 'plat', 'main': 'plat', 'principal': 'plat',
    'dessert': 'dessert', 'desserts': 'dessert',
    'boisson': 'boisson', 'boissons': 'boisson', 'drink': 'boisson', 'drinks': 'boisson', 'beverage': 'boisson',
  }

  orders.forEach(o => {
    if (!o.repas) return
    o.repas.forEach(r => {
      const name = r.nom || r.name || ''
      if (!name) return
      let cat = 'plat'
      if (r.categorie || r.category) {
        const rawCat = (r.categorie || r.category || '').toLowerCase().trim()
        cat = categoryNormalize[rawCat] || classifyRepas(name)
      } else {
        cat = classifyRepas(name)
      }
      const qty = parseInt(r.quantite) || 1
      if (!counts[cat]) counts[cat] = {}
      counts[cat][name] = (counts[cat][name] || 0) + qty
    })
  })

  const tops = {}
  for (const [cat, items] of Object.entries(counts)) {
    tops[cat] = Object.entries(items)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 5)
      .map(([name, count]) => ({ name, count }))
  }
  return tops
}

export function computeStatsFromOrders(orders, filters = {}) {
  let filtered = [...orders]

  if (filters.type && filters.type !== 'all') {
    filtered = filtered.filter(o => {
      const t = o.type?.toLowerCase() || ''
      if (filters.type === 'livraison') return t.includes('livraison')
      if (filters.type === 'emporter') return t.includes('emporter')
      if (filters.type === 'reservation') return t.includes('réservation') || t.includes('reservation')
      if (filters.type === 'sur_place') return t.includes('sur place') || t.includes('sur_place')
      return true
    })
  }

  if (filters.dateFrom) {
    filtered = filtered.filter(o => {
      const d = o.dateService?.split(' ')[0] || o.date
      return d >= filters.dateFrom
    })
  }
  if (filters.dateTo) {
    filtered = filtered.filter(o => {
      const d = o.dateService?.split(' ')[0] || o.date
      return d <= filters.dateTo
    })
  }

  if (filters.service && filters.service !== 'all') {
    filtered = filtered.filter(o => {
      const h = o.dateService?.split(' ')[1] || o.heure || ''
      const hour = parseInt(h.split(':')[0], 10)
      if (isNaN(hour)) return true
      switch (filters.service) {
        case 'petit_dejeuner': return hour >= 9 && hour < 11
        case 'dejeuner': return hour >= 11 && hour < 16
        case 'happy_hour': return hour >= 16 && hour < 18
        case 'diner': return hour >= 18 && hour <= 23
        default: return true
      }
    })
  }

  const totalOrders = filtered.length
  const completedOrders = filtered.filter(o => {
    const e = (o.etat || '').toLowerCase()
    return e.includes('livr') || e.includes('termin') || e.includes('consomm') || e.includes('archiv')
  })
  const cancelledOrders = filtered.filter(o => {
    const e = (o.etat || '').toLowerCase()
    return e.includes('annul')
  })
  const refusedOrders = filtered.filter(o => {
    const e = (o.etat || '').toLowerCase()
    return e.includes('refus')
  })

  const paidOrders = filtered.filter(o => {
    const prix = parseFloat(o.prix)
    return !isNaN(prix) && prix > 0
  })

  const totalRevenue = paidOrders.reduce((sum, o) => sum + parseFloat(o.prix || 0), 0)
  const avgOrderValue = paidOrders.length > 0 ? totalRevenue / paidOrders.length : 0

  let avgPrepTimeMin = 0
  const ordersWithTimes = filtered.filter(o => o.dateSaisie && o.dateService)
  if (ordersWithTimes.length > 0) {
    const totalMs = ordersWithTimes.reduce((sum, o) => {
      try {
        const saisie = new Date(o.dateSaisie.replace(' ', 'T'))
        const service = new Date(o.dateService.replace(' ', 'T'))
        const diff = Math.abs(service.getTime() - saisie.getTime())
        return sum + diff
      } catch { return sum }
    }, 0)
    avgPrepTimeMin = (totalMs / ordersWithTimes.length) / 60000
  }

  const ratings = filtered.filter(o => o.rating && !isNaN(parseFloat(o.rating)))
  const avgRating = ratings.length > 0
    ? ratings.reduce((sum, o) => sum + parseFloat(o.rating), 0) / ratings.length
    : null

  const byType = {
    livraison: filtered.filter(o => (o.type || '').toLowerCase().includes('livraison')).length,
    emporter: filtered.filter(o => (o.type || '').toLowerCase().includes('emporter')).length,
    reservation: filtered.filter(o => {
      const t = (o.type || '').toLowerCase()
      return t.includes('réservation') || t.includes('reservation')
    }).length,
    sur_place: filtered.filter(o => {
      const t = (o.type || '').toLowerCase()
      return t.includes('sur place') || t.includes('sur_place')
    }).length,
  }

  const byService = {
    petit_dejeuner: 0,
    dejeuner: 0,
    happy_hour: 0,
    diner: 0,
  }
  filtered.forEach(o => {
    const h = o.dateService?.split(' ')[1] || o.heure || ''
    const hour = parseInt(h.split(':')[0], 10)
    if (isNaN(hour)) return
    if (hour >= 9 && hour < 11) byService.petit_dejeuner++
    else if (hour >= 11 && hour < 16) byService.dejeuner++
    else if (hour >= 16 && hour < 18) byService.happy_hour++
    else if (hour >= 18 && hour <= 23) byService.diner++
  })

  const totalPersonnes = filtered.reduce((sum, o) => sum + (parseInt(o.nombrePersonnes) || 0), 0)

  const topMenuItems = computeTopMenuItems(filtered)

  return {
    totalOrders,
    completedCount: completedOrders.length,
    cancelledCount: cancelledOrders.length,
    refusedCount: refusedOrders.length,
    totalRevenue,
    avgOrderValue,
    avgPrepTimeMin,
    avgRating,
    totalPersonnes,
    byType,
    byService,
    topMenuItems,
    filteredOrders: filtered,
  }
}

export function formatDuration(minutes) {
  if (minutes < 1) return '< 1 min'
  const h = Math.floor(minutes / 60)
  const m = Math.round(minutes % 60)
  if (h > 0) return `${h}h ${m}min`
  return `${m}min`
}

export function formatCurrency(amount) {
  return new Intl.NumberFormat('fr-FR', {
    style: 'currency',
    currency: 'EUR',
    minimumFractionDigits: 2,
  }).format(amount)
}
