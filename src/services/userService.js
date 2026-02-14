import { apiGet, apiPost, apiPatch, apiDelete, RESTAURANT_ID } from './apiClient'

export async function fetchUsers() {
  return apiGet(`/personnels?restaurant=${RESTAURANT_ID}`)
}

export async function fetchUser(id) {
  return apiGet(`/personnels/${id}`)
}

export async function createUser(userData) {
  const body = {
    prenom: userData.prenom,
    nom: userData.nom,
    email: userData.email,
    telephone: userData.telephone,
    role: userData.role,
    password: userData.password,
    restaurant: `/api/restaurants/${RESTAURANT_ID}`,
  }
  return apiPost('/personnels', body)
}

export async function updateUser(id, userData) {
  const body = {}
  if (userData.prenom !== undefined) body.prenom = userData.prenom
  if (userData.nom !== undefined) body.nom = userData.nom
  if (userData.email !== undefined) body.email = userData.email
  if (userData.telephone !== undefined) body.telephone = userData.telephone
  if (userData.role !== undefined) body.role = userData.role
  if (userData.password) body.password = userData.password
  return apiPatch(`/personnels/${id}`, body)
}

export async function deleteUser(id) {
  return apiDelete(`/personnels/${id}`)
}

export async function uploadUserPhoto(id, file) {
  const formData = new FormData()
  formData.append('file', file)
  return apiPost(`/personnels/${id}/photo`, formData)
}

export function mapApiUser(data) {
  if (!data) return null
  return {
    id: data.id || data['@id']?.split('/').pop(),
    apiId: data['@id'] || `/api/personnels/${data.id}`,
    prenom: data.prenom || data.firstName || '',
    nom: data.nom || data.lastName || '',
    email: data.email || '',
    telephone: data.telephone || data.phone || '',
    identifiant: data.identifiant || data.code || `Resto-${String(data.id || '').slice(-5).toUpperCase()}`,
    role: (data.role || data.roles?.[0] || 'serveur').toLowerCase().replace('role_', ''),
    photo: data.contentUrlPhoto || data.photo || null,
    online: data.isOnline || false,
    lastActive: data.lastActivity || 'Jamais connecté',
    password: '',
    _source: 'api',
  }
}
