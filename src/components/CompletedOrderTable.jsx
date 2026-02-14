import React from 'react'
import './CompletedOrderTable.css'

function formatDateShort(dateStr) {
  if (!dateStr) return '—'
  try {
    const d = new Date(dateStr.replace(' ', 'T'))
    if (isNaN(d.getTime())) return dateStr
    const months = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.']
    const h = String(d.getHours()).padStart(2, '0')
    const m = String(d.getMinutes()).padStart(2, '0')
    return `le ${d.getDate()} ${months[d.getMonth()]} ${d.getFullYear()}, à ${h}:${m}`
  } catch {
    return dateStr
  }
}

function formatOrderDate(dateStr, heure) {
  if (!dateStr) return '—'
  try {
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    const d = new Date(dateStr)
    d.setHours(0, 0, 0, 0)
    const diffDays = Math.floor((today - d) / (1000 * 60 * 60 * 24))
    if (diffDays === 0) return `Aujourd'hui, ${heure}`
    if (diffDays === 1) return `Hier, ${heure}`
    const months = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.']
    return `${d.getDate()} ${months[d.getMonth()]}, ${heure}`
  } catch {
    return `${dateStr}, ${heure}`
  }
}

function getDeliveryStatusLabel(order) {
  const ds = order.deliveryStatus
  if (ds) return ds
  const ef = (order.etatFacture || '').toLowerCase()
  const er = (order.etatReel || '').toLowerCase()
  if (ef.includes('no-show') || er.includes('absent')) return 'Client absent'
  if (ef.includes('annul') || er.includes('annul')) return 'Annulée'
  if (er.includes('refus')) return 'Refusée'
  if (er.includes('livré') || er.includes('servi') || er.includes('clôturé')) return 'Livrée'
  return ''
}

function getStatusClass(status) {
  const s = status.toLowerCase()
  if (s.includes('absent')) return 'status-annulee'
  if (s.includes('annul')) return 'status-annulee'
  if (s.includes('refus')) return 'status-refusee'
  if (s.includes('livr')) return 'status-livree'
  return ''
}

function CompletedOrderTable({ orders, onOrderClick }) {
  if (orders.length === 0) {
    return (
      <div className="completed-table-container">
        <div className="completed-table-empty">
          <div className="empty-icon">✅</div>
          <p className="empty-title">Aucune commande</p>
          <p className="empty-text">Aucune commande dans cette catégorie pour le moment</p>
        </div>
      </div>
    )
  }

  return (
    <div className="completed-table-container">
      <div className="completed-table-wrapper">
        <table className="completed-table">
          <tbody>
            {orders.map(order => {
              const status = getDeliveryStatusLabel(order)
              const statusClass = getStatusClass(status)

              return (
                <tr key={order.id} className="completed-table-row">
                  <td className="completed-cell cell-id">
                    <button
                      className="order-id-link"
                      onClick={() => onOrderClick(order)}
                    >
                      #{order.numeroCommande || order.id}
                    </button>
                  </td>
                  <td className="completed-cell cell-date">
                    {formatOrderDate(order.date, order.heure)}
                  </td>
                  <td className="completed-cell cell-status">
                    <span className={`delivery-status-text ${statusClass}`}>
                      {status}
                    </span>
                  </td>
                  <td className="completed-cell cell-service-date">
                    {formatDateShort(order.dateService)}
                  </td>
                  <td className="completed-cell cell-price">
                    {parseFloat(order.prix).toFixed(2).replace('.', ',')} €
                  </td>
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>
    </div>
  )
}

export default CompletedOrderTable
