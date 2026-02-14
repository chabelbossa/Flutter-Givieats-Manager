export function mapApiOrderToFrontend(apiOrder) {
  if (!apiOrder) return null

  const client = apiOrder.commandeClient || apiOrder
  const auteur = apiOrder.auteur || client.auteur || {}
  const reservation = apiOrder.reservationClient || apiOrder.reservation || null
  const repasApi = client.commandeRepas || client.repas || apiOrder.repas || []

  const clientName = auteur.name || `${auteur.prenom || ''} ${auteur.nom || ''}`.trim() || 'Client inconnu'
  const telephone = auteur.telephone || auteur.numeroTelephone || ''

  const typeMap = {
    'livraison': 'Livraison',
    'sur_place': 'Sur place',
    'sur place': 'Sur place',
    'a_emporter': 'À emporter',
    'à emporter': 'À emporter',
    'emporter': 'À emporter',
  }

  const rawType = (client.typeCommande || apiOrder.typeCommande || apiOrder.type || 'livraison').toLowerCase()
  let type = typeMap[rawType] || 'Livraison'
  if ((rawType === 'sur_place' || rawType === 'sur place') && reservation) {
    type = 'Réservation'
  }

  const statusMap = {
    'nouvelle': 'Nouvelle commande',
    'en_attente': 'Nouvelle commande',
    'acceptee': 'En attente de préparation',
    'en_preparation': 'À traiter maintenant',
    'prete': 'En cours de service',
    'en_livraison': 'En cours de service',
    'livree': 'Traité',
    'annulee': 'Traité',
    'refusee': 'Traité',
    'consommee': 'Traité',
    'terminee': 'Traité',
  }

  const rawStatus = (client.statut || apiOrder.statut || apiOrder.status || 'nouvelle').toLowerCase()
  const etat = statusMap[rawStatus] || 'Nouvelle commande'

  const etatReelMap = {
    'livree': 'Livré',
    'annulee': 'Annulé',
    'refusee': 'Refusé',
    'consommee': 'Servi au restaurant',
    'terminee': 'Clôturé',
  }

  const serviceStatusMap = {
    'en_preparation': 'en_cuisine',
    'prete': type.includes('emporter') ? 'pret_a_recuperer' : 'attente_livreur',
    'en_livraison': 'en_livraison',
  }

  const etatFactureMap = {
    'payee': 'payée',
    'non_payee': 'non payée',
    'annulee': 'annulée',
    'remboursee': 'remboursée',
  }

  const rawEtatFacture = (client.etatFacture || apiOrder.etatFacture || 'non_payee').toLowerCase()

  const id = `GE-API-${apiOrder.id || client.id}`
  const prix = client.montantTotal || client.prix || apiOrder.prix || apiOrder.montantTotal || '0.00'
  const dateCreated = client.createdAt || apiOrder.createdAt
  const dateService = client.dateService || apiOrder.dateService || client.dateLivraison || apiOrder.dateLivraison

  let dateSaisie = ''
  let date = ''
  let heure = ''
  if (dateCreated) {
    const d = new Date(dateCreated)
    dateSaisie = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')} ${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`
    date = dateSaisie.split(' ')[0]
    heure = dateSaisie.split(' ')[1]
  }

  let dateServiceStr = ''
  if (dateService) {
    const ds = new Date(dateService)
    dateServiceStr = `${ds.getFullYear()}-${String(ds.getMonth() + 1).padStart(2, '0')}-${String(ds.getDate()).padStart(2, '0')} ${String(ds.getHours()).padStart(2, '0')}:${String(ds.getMinutes()).padStart(2, '0')}`
  }

  const repas = repasApi.map(r => ({
    nom: r.nomRepas || r.nom || r.name || 'Plat',
    infos: r.description || r.infos || '',
    prix: String(r.prix || r.prixUnitaire || '0.00'),
    quantite: String(r.quantite || r.quantity || 1),
    image: r.image || r.contentUrl || '',
    commentaire: r.commentaire || '',
    categorie: r.categorie || r.categorieRepas || r.category || null,
    toppings: (r.toppings || r.options || []).map(t => ({
      nom: t.nom || t.name || '',
      prix: String(t.prix || '0.00'),
      sousToppings: (t.sousToppings || t.sousOptions || []).map(st => ({
        nom: st.nom || st.name || '',
        prix: String(st.prix || '0.00'),
      })),
    })),
  }))

  const nombrePersonnes = reservation?.nombreCouverts || apiOrder.nombreCouverts || null
  const tableChoices = reservation?.tableReservationChoisies || apiOrder.tableReservationChoisies || []
  const tableNumber = tableChoices.length > 0 ? String(tableChoices[0].numero || tableChoices[0].id || '') : null

  const groupId = client.commandeGroupeId || apiOrder.commandeGroupeId || null
  const groupRole = client.commandeGroupeRole || apiOrder.commandeGroupeRole || null

  return {
    id,
    apiId: apiOrder.id || client.id,
    clientId: auteur.id ? `Giver-${auteur.id}` : null,
    client: clientName,
    telephone,
    date,
    heure,
    dateSaisie,
    dateService: dateServiceStr,
    prix: String(prix),
    type,
    etat,
    etatReel: etatReelMap[rawStatus] || etat,
    etatFacture: etatFactureMap[rawEtatFacture] || rawEtatFacture,
    badge: id,
    commentaire: client.commentaire || apiOrder.commentaires || reservation?.commentaires || '',
    nombrePersonnes,
    tableNumber,
    qrCode: client.qrCode || apiOrder.qrCode || apiOrder.codeQr || (rawType === 'sur_place' || rawType === 'sur place' ? true : null),
    numeroCommande: id,
    reservationPour: reservation ? clientName : null,
    commandeGroupee: !!groupId,
    groupId,
    groupRole: groupRole || (groupId ? 'hote' : null),
    emergency: false,
    serviceStatus: serviceStatusMap[rawStatus] || null,
    deliveryStatus: null,
    livreur: null,
    repas,
    _source: 'api',
  }
}

export function mapApiReservationToFrontend(apiReservation) {
  if (!apiReservation) return null

  const auteur = apiReservation.auteur || {}
  const clientName = auteur.name || `${auteur.prenom || ''} ${auteur.nom || ''}`.trim() || 'Client inconnu'
  const telephone = auteur.telephone || auteur.numeroTelephone || ''

  const dateCreated = apiReservation.commandeClient?.createdAt || apiReservation.createdAt
  const tableChoices = apiReservation.tableReservationChoisies || []

  let dateSaisie = ''
  let date = ''
  let heure = ''
  if (dateCreated) {
    const d = new Date(dateCreated)
    dateSaisie = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')} ${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`
    date = dateSaisie.split(' ')[0]
    heure = dateSaisie.split(' ')[1]
  }

  const id = `GE-RES-${apiReservation.id}`

  return {
    id,
    apiId: apiReservation.id,
    clientId: auteur.id ? `Giver-${auteur.id}` : null,
    client: clientName,
    telephone,
    date,
    heure,
    dateSaisie,
    dateService: dateSaisie,
    prix: '0.00',
    type: 'Réservation',
    etat: 'Nouvelle commande',
    etatReel: 'Nouvelle commande',
    etatFacture: 'non payée',
    badge: id,
    commentaire: apiReservation.commentaires || '',
    nombrePersonnes: apiReservation.nombreCouverts || 1,
    tableNumber: tableChoices.length > 0 ? String(tableChoices[0].numero || tableChoices[0].id || '') : null,
    qrCode: null,
    numeroCommande: id,
    reservationPour: clientName,
    commandeGroupee: false,
    groupId: null,
    groupRole: null,
    emergency: false,
    serviceStatus: null,
    deliveryStatus: null,
    livreur: null,
    repas: [],
    _source: 'api',
  }
}

export function mapApiRoomToFrontend(apiRoom) {
  if (!apiRoom) return null

  return {
    id: `room-api-${apiRoom.id}`,
    apiId: apiRoom.id,
    name: apiRoom.nom || apiRoom.name || `Salle ${apiRoom.id}`,
    bgColor: apiRoom.couleurFond || apiRoom.backgroundColor || '#F5E6D3',
    bgImage: apiRoom.imageFond || apiRoom.backgroundImage || null,
    tables: (apiRoom.tables || []).map(mapApiTableToFrontend),
    decorations: (apiRoom.decorations || []).map(mapApiDecorationToFrontend),
    _source: 'api',
  }
}

export function mapApiTableToFrontend(apiTable) {
  if (!apiTable) return null

  const shapeMap = {
    'cercle': 'circle',
    'circle': 'circle',
    'carre': 'square',
    'carré': 'square',
    'square': 'square',
    'rectangle': 'rect',
    'rect': 'rect',
    'losange': 'losange',
  }

  const stateMap = {
    'disponible': 'disponible',
    'indisponible': 'indisponible',
    'bloquee': 'bloquee',
    'bloquée': 'bloquee',
  }

  const pinMap = {
    'libre': 'libre',
    'libre_bientot': 'libre_bientot',
    'libre bientôt': 'libre_bientot',
    'reservee': 'reservee',
    'réservée': 'reservee',
    'occupee': 'occupee',
    'occupée': 'occupee',
    'bloquee': 'bloquee',
    'bloquée': 'bloquee',
  }

  const rawShape = (apiTable.forme || apiTable.shape || 'circle').toLowerCase()
  const rawState = (apiTable.etat || apiTable.tableState || 'disponible').toLowerCase()
  const rawPin = (apiTable.statutPin || apiTable.pinStatus || 'libre').toLowerCase()

  return {
    id: `t-api-${apiTable.id}`,
    apiId: apiTable.id,
    name: apiTable.nom || apiTable.name || `Table ${apiTable.numero || apiTable.number || apiTable.id}`,
    number: apiTable.numero || apiTable.number || apiTable.id,
    capacity: apiTable.capacite || apiTable.capacity || 4,
    shape: shapeMap[rawShape] || 'circle',
    x: apiTable.positionX || apiTable.x || 100,
    y: apiTable.positionY || apiTable.y || 100,
    tableState: stateMap[rawState] || 'disponible',
    pinStatus: pinMap[rawPin] || 'libre',
    size: apiTable.taille || 60,
    width: apiTable.largeur || apiTable.width || 60,
    height: apiTable.hauteur || apiTable.height || 60,
    rotation: apiTable.rotation || 0,
    _source: 'api',
  }
}

export function mapApiDecorationToFrontend(apiDeco) {
  if (!apiDeco) return null

  return {
    id: `d-api-${apiDeco.id}`,
    apiId: apiDeco.id,
    type: (apiDeco.type || apiDeco.typeDecoration || 'plante').toLowerCase(),
    x: apiDeco.positionX || apiDeco.x || 100,
    y: apiDeco.positionY || apiDeco.y || 100,
    label: apiDeco.nom || apiDeco.label || apiDeco.name || 'Décoration',
    width: apiDeco.largeur || apiDeco.width || 40,
    height: apiDeco.hauteur || apiDeco.height || 40,
    color: apiDeco.couleur || apiDeco.color || '#22C55E',
    rotation: apiDeco.rotation || 0,
    _source: 'api',
  }
}

export function mapApiCharteToFrontend(apiCharte) {
  if (!apiCharte) return null

  return {
    id: apiCharte.id,
    tableStateColors: {
      disponible: apiCharte.couleurDisponible || '#22C55E',
      indisponible: apiCharte.couleurIndisponible || '#EF4444',
      bloquee: apiCharte.couleurBloquee || '#9E9E9E',
    },
    pinStatusColors: {
      libre: apiCharte.couleurLibre || '#22C55E',
      libre_bientot: apiCharte.couleurLibreBientot || '#FF9800',
      reservee: apiCharte.couleurReservee || '#FF9800',
      occupee: apiCharte.couleurOccupee || '#EF4444',
      bloquee: apiCharte.couleurPinBloquee || '#9E9E9E',
    },
    _source: 'api',
  }
}

export function mapFrontendRoomToApi(room) {
  return {
    nom: room.name,
    couleurFond: room.bgColor || '#F5E6D3',
  }
}

export function mapFrontendTableToApi(table, salleId) {
  const shapeMap = { circle: 'cercle', square: 'carre', rect: 'rectangle', losange: 'losange' }
  return {
    salle: `/api/salles-restaurants/${salleId}`,
    nom: table.name,
    numero: table.number,
    capacite: table.capacity,
    forme: shapeMap[table.shape] || 'cercle',
    positionX: table.x,
    positionY: table.y,
    largeur: table.width,
    hauteur: table.height,
    rotation: table.rotation || 0,
    etat: table.tableState || 'disponible',
    statutPin: table.pinStatus || 'libre',
  }
}

export function mapFrontendDecorationToApi(deco, salleId) {
  return {
    salle: `/api/salles-restaurants/${salleId}`,
    type: deco.type,
    nom: deco.label || deco.type,
    positionX: deco.x,
    positionY: deco.y,
    largeur: deco.width,
    hauteur: deco.height,
    couleur: deco.color || '#22C55E',
    rotation: deco.rotation || 0,
  }
}
