import React from 'react'
import { Edit2, Trash2 } from 'lucide-react'

const COLOR_MAP = {
  orange: { bg: 'linear-gradient(135deg, #FF9800, #FF5722)', badge: '#e65100' },
  green: { bg: 'linear-gradient(135deg, #66BB6A, #43A047)', badge: '#2E7D32' },
  purple: { bg: 'linear-gradient(135deg, #9C27B0, #7B1FA2)', badge: '#4A148C' },
  yellow: { bg: 'linear-gradient(135deg, #FFC107, #FF9800)', badge: '#E65100' },
}

const CATEGORY_LABELS = {
  entrees: 'Entrées',
  plats: 'Plats',
  desserts: 'Desserts',
  boissons: 'Boissons',
}

function OfferCard({ offer, onEdit, onDelete, confirmDelete }) {
  const colors = COLOR_MAP[offer.color] || COLOR_MAP.orange
  const valueStr = offer.type === 'pourcentage'
    ? `-${offer.value}%`
    : `-${offer.value}€`

  const catLabels = (offer.categories || [])
    .map(c => CATEGORY_LABELS[c] || c)
    .join(', ')

  const statusLabel = offer.active ? 'Active' : 'Inactive'

  return (
    <div className="offer-card">
      <div className="offer-card-visual" style={{ background: colors.bg }}>
        <div className="offer-card-badge" style={{ background: colors.badge }}>
          {valueStr}
        </div>
        <div className="offer-card-categories">
          {catLabels || 'Toutes catégories'}
        </div>
        {offer.minOrder && (
          <div className="offer-card-details">
            <span>≥{offer.minOrder}€</span>
            {offer.maxDiscount && <span>max -{offer.maxDiscount}€</span>}
          </div>
        )}
      </div>
      <div className="offer-card-footer">
        <div className="offer-card-info">
          <span className={`offer-status ${offer.active ? 'active' : 'inactive'}`}>
            {statusLabel}
          </span>
          {offer.allTime ? (
            <span className="offer-period">Permanente</span>
          ) : (
            <span className="offer-period">
              {offer.startDate && `Du ${formatDate(offer.startDate)}`}
              {offer.endDate && ` au ${formatDate(offer.endDate)}`}
            </span>
          )}
        </div>
        <div className="offer-card-actions">
          <button className="offer-action-btn edit" onClick={onEdit} title="Modifier">
            <Edit2 size={15} />
          </button>
          <button
            className={`offer-action-btn delete ${confirmDelete ? 'confirming' : ''}`}
            onClick={onDelete}
            title="Supprimer"
          >
            <Trash2 size={15} />
          </button>
        </div>
      </div>
    </div>
  )
}

function formatDate(d) {
  if (!d) return ''
  try {
    const date = new Date(d)
    return date.toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit', year: 'numeric' })
  } catch { return d }
}

export default OfferCard
