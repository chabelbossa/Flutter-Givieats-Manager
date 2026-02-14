import React from 'react'
import OrderCard from './OrderCard'
import DriverCard from './DriverCard'
import './OrderList.css'

function OrderList({ orders, column, onOrderClick }) {
  if (!column) return null

  const parseServiceDate = (order) => {
    if (order.dateService) {
      const ds = order.dateService.replace(' ', 'T')
      const d = new Date(ds)
      if (!isNaN(d.getTime())) return d
    }
    const fallback = `${order.date}T${order.heure || '00:00'}`
    return new Date(fallback)
  }

  const parseSaisieDate = (order) => {
    if (order.dateSaisie) {
      const ds = order.dateSaisie.replace(' ', 'T')
      const d = new Date(ds)
      if (!isNaN(d.getTime())) return d
    }
    return new Date(order.date)
  }

  const getActionPriority = (order) => {
    const etat = (order.etat || '').toLowerCase()
    const ef = (order.etatFacture || '').toLowerCase()
    const isCancelled = ef.includes('annul') && !etat.includes('traité')
    if (order.emergency) return 0
    if (isCancelled) return 1
    if (etat.includes('nouvelle')) return 2
    if (etat.includes('en attente de préparation')) return 3
    if (etat.includes('traiter')) return 4
    return 5
  }

  const sortedOrders = [...orders].sort((a, b) => {
    const aPriority = getActionPriority(a)
    const bPriority = getActionPriority(b)
    if (aPriority !== bPriority) return aPriority - bPriority

    const aService = parseServiceDate(a)
    const bService = parseServiceDate(b)
    if (aService.getTime() !== bService.getTime()) return aService - bService

    const aSaisie = parseSaisieDate(a)
    const bSaisie = parseSaisieDate(b)
    return aSaisie - bSaisie
  })

  const renderOrderCard = (order) => {
    const isDelivery = order.type.toLowerCase().includes('livraison')
    const hasDriver = isDelivery && order.livreur && column.key === 'service'

    if (hasDriver) {
      return (
        <div className="order-with-driver" key={order.id}>
          <OrderCard
            order={order}
            statusColor={column.color}
            onClick={() => onOrderClick(order)}
          />
          <DriverCard
            driver={order.livreur}
            serviceStatus={order.serviceStatus}
            onAction={() => onOrderClick(order)}
          />
        </div>
      )
    }

    return (
      <OrderCard
        key={order.id}
        order={order}
        statusColor={column.color}
        onClick={() => onOrderClick(order)}
      />
    )
  }

  return (
    <div className="order-list-container">
      {orders.length === 0 ? (
        <div className="order-list-empty">
          <div className="empty-icon" style={{ color: column.color }}>
            {column.key === 'upcoming' && '\u{1F4CB}'}
            {column.key === 'pending' && '\u{23F3}'}
            {column.key === 'service' && '\u{1F468}\u{200D}\u{1F373}'}
            {column.key === 'completed' && '\u{2705}'}
          </div>
          <p className="empty-title">Aucune commande</p>
          <p className="empty-text">Aucune commande dans cette catégorie pour le moment</p>
        </div>
      ) : (
        <div className="order-list-grid">
          {sortedOrders.map(renderOrderCard)}
        </div>
      )}
    </div>
  )
}

export default OrderList
