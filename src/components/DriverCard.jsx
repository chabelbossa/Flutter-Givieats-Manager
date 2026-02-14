import React from 'react'
import { Users } from 'lucide-react'
import './DriverCard.css'

function DriverCard({ driver, serviceStatus, onAction }) {
  if (!driver) return null

  const getStatusColor = (status) => {
    const s = (status || '').toLowerCase()
    if (s.includes('arrivé') || s.includes('arrive')) return '#4CAF50'
    if (s.includes('route')) return '#FF9800'
    if (s.includes('livraison')) return '#700CBF'
    return '#9E9E9E'
  }

  const getStatusBg = (status) => {
    const s = (status || '').toLowerCase()
    if (s.includes('arrivé') || s.includes('arrive')) return '#E8F5E9'
    if (s.includes('route')) return '#FFF3E0'
    if (s.includes('livraison')) return '#F3E5F5'
    return '#F5F5F5'
  }

  const getCTAForServiceStatus = (ss) => {
    if (ss === 'attente_livreur') return { label: 'Remise au livreur ?', color: '#FF9800' }
    if (ss === 'en_livraison') return { label: 'Suivre la commande', color: '#4CAF50' }
    return { label: "C'est prêt ?", color: '#FF9800' }
  }

  const statusColor = getStatusColor(driver.status)
  const statusBg = getStatusBg(driver.status)
  const cta = getCTAForServiceStatus(serviceStatus)

  return (
    <div className="driver-card">
      <div className="driver-avatar">
        <Users size={22} />
      </div>
      <div className="driver-info">
        {driver.status && (
          <span className="driver-status" style={{ color: statusColor, background: statusBg }}>
            {driver.status}
          </span>
        )}
        <span className="driver-name">{driver.nom}</span>
      </div>
      {driver.numero && (
        <span className="driver-number">N° {driver.numero}</span>
      )}
      {onAction && (
        <button
          className="driver-cta"
          style={{ borderColor: cta.color, color: cta.color }}
          onClick={(e) => { e.stopPropagation(); onAction(driver) }}
        >
          {cta.label}
        </button>
      )}
    </div>
  )
}

export default DriverCard
