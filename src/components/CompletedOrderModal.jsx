import React, { useState } from 'react'
import { X, Users, Printer } from 'lucide-react'
import ReceiptPopup from './ReceiptPopup'
import './CompletedOrderModal.css'

function formatDate(dateStr, heure) {
  if (!dateStr) return ''
  try {
    const days = ['dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi']
    const months = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre']
    const d = new Date(dateStr)
    if (isNaN(d.getTime())) return dateStr
    return `${days[d.getDay()]} ${d.getDate()} ${months[d.getMonth()]} ${d.getFullYear()}, ${heure || ''}`
  } catch {
    return dateStr
  }
}

function getDeliveryStatusLabel(order) {
  const ds = order.deliveryStatus
  if (ds) return ds.toLowerCase()
  const ef = (order.etatFacture || '').toLowerCase()
  const er = (order.etatReel || '').toLowerCase()
  if (ef.includes('annul') || er.includes('annul')) return 'annulée'
  if (er.includes('refus')) return 'refusée'
  if (er.includes('livré') || er.includes('servi') || er.includes('clôturé')) return 'livrée'
  return er
}

function CompletedOrderModal({ order, onClose, allOrders, onSwitchOrder }) {
  const [showReceipt, setShowReceipt] = useState(false)
  if (!order) return null

  const status = getDeliveryStatusLabel(order)
  const isRefusedOrCancelled = status.includes('annul') || status.includes('refus')
  const isGrouped = order.commandeGroupee
  const groupMembers = isGrouped && order.groupId && allOrders
    ? allOrders.filter(o => o.groupId === order.groupId && o.id !== order.id && (o.etat.toLowerCase().includes('traité') || o.deliveryStatus || o.etatReel.toLowerCase().includes('livré') || o.etatReel.toLowerCase().includes('servi') || o.etatReel.toLowerCase().includes('annul') || o.etatReel.toLowerCase().includes('refus')))
    : []

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="completed-modal-container" onClick={e => e.stopPropagation()}>
        <div className="completed-modal-header">
          <h2 className="completed-modal-title">
            Commande {order.numeroCommande || order.id}
            {isGrouped && <Users size={18} style={{ marginLeft: 8, color: '#700CBF', verticalAlign: 'middle' }} />}
          </h2>
          <button className="completed-modal-close" onClick={onClose}>
            <X size={24} />
          </button>
        </div>

        <div className="completed-modal-body">
          <div className="completed-modal-left">
            <h3 className="completed-client-name">
              {order.client}
              {isGrouped && order.groupRole && (
                <span className={`completed-role-badge ${order.groupRole === 'hote' ? 'role-hote' : 'role-guest'}`}>
                  ({order.groupRole === 'hote' ? 'Hôte' : 'Guest'})
                </span>
              )}
            </h3>
            <p className="completed-client-phone">{order.telephone}</p>

            <div className="completed-info-fields">
              <div className="completed-info-field">
                <span className="completed-info-label">Date</span>
                <span className="completed-info-value">{formatDate(order.date, order.heure)}</span>
              </div>
              <div className="completed-info-field">
                <span className="completed-info-label">ID client</span>
                <span className="completed-info-value">{order.clientId || '—'}</span>
              </div>
              <div className="completed-info-field">
                <span className="completed-info-label">Total</span>
                <span className="completed-info-value">{order.prix} €</span>
              </div>
              <div className="completed-info-field">
                <span className="completed-info-label">Type de commande</span>
                <span className="completed-info-value">
                  {order.type.toLowerCase()}
                  {isGrouped && ' groupée'}
                </span>
              </div>
              <div className="completed-info-field">
                <span className="completed-info-label">Statut</span>
                <span className="completed-info-value">{status}</span>
              </div>
            </div>

            {isGrouped && groupMembers.length > 0 && (
              <div className="completed-group-nav">
                <div className="completed-group-current">
                  <span>{order.client}</span>
                  <span className={`completed-role-badge ${order.groupRole === 'hote' ? 'role-hote' : 'role-guest'}`}>
                    ({order.groupRole === 'hote' ? 'Hôte' : 'Guest'})
                  </span>
                </div>
                {groupMembers.map(member => (
                  <div className="completed-group-member" key={member.id}>
                    <span>{member.client}</span>
                    <span className={`completed-role-badge ${member.groupRole === 'hote' ? 'role-hote' : 'role-guest'}`}>
                      ({member.groupRole === 'hote' ? 'Hôte' : 'Guest'})
                    </span>
                    <button
                      className="completed-group-switch"
                      onClick={() => onSwitchOrder && onSwitchOrder(member)}
                    >
                      Réservation: {member.id}
                    </button>
                  </div>
                ))}
              </div>
            )}
          </div>

          <div className="completed-modal-divider" />

          <div className="completed-modal-right">
            <div className="completed-meals-header">
              <span className="meals-col-plats">Plats</span>
              <span className="meals-col-qty">Quantité</span>
              <span className="meals-col-subtotal">Sous-total</span>
            </div>

            <div className="completed-meals-list">
              {order.repas && order.repas.map((meal, idx) => {
                let toppingsTotal = 0
                if (meal.toppings) {
                  meal.toppings.forEach(t => {
                    toppingsTotal += parseFloat(t.prix) || 0
                    if (t.sousToppings) {
                      t.sousToppings.forEach(st => {
                        toppingsTotal += parseFloat(st.prix) || 0
                      })
                    }
                  })
                }
                const subtotal = ((parseFloat(meal.prix) + toppingsTotal) * parseInt(meal.quantite || 1)).toFixed(2)
                return (
                  <div className="completed-meal-row" key={idx}>
                    <div className="completed-meal-info">
                      <div className="completed-meal-img-wrapper">
                        {meal.image ? (
                          <img src={meal.image} alt={meal.nom} className="completed-meal-img" />
                        ) : (
                          <div className="completed-meal-img-placeholder" />
                        )}
                        <span className="completed-meal-price-badge">{parseFloat(meal.prix).toFixed(2).replace('.', ',')}€</span>
                      </div>
                      <div className="completed-meal-details">
                        <span className="completed-meal-name">{meal.nom}</span>
                        {meal.infos && <span className="completed-meal-desc">{meal.infos}</span>}
                        {meal.toppings && meal.toppings.length > 0 && (
                          <div className="completed-meal-toppings">
                            {meal.toppings.map((t, tIdx) => (
                              <div key={tIdx}>
                                <div className="completed-topping-item">
                                  <span className="completed-topping-name">+ {t.nom}</span>
                                  {parseFloat(t.prix) > 0 && <span className="completed-topping-price">(+{parseFloat(t.prix).toFixed(2)}€)</span>}
                                </div>
                                {t.sousToppings && t.sousToppings.map((st, stIdx) => (
                                  <div className="completed-sous-topping-item" key={stIdx}>
                                    <span className="completed-topping-name">- {st.nom}</span>
                                    {parseFloat(st.prix) > 0 && <span className="completed-topping-price">(+{parseFloat(st.prix).toFixed(2)}€)</span>}
                                  </div>
                                ))}
                              </div>
                            ))}
                          </div>
                        )}
                        {meal.commentaire && (
                          <div className="completed-meal-comment">
                            <span className="completed-meal-comment-label">Note :</span>
                            <span className="completed-meal-comment-text">{meal.commentaire}</span>
                          </div>
                        )}
                      </div>
                    </div>
                    <span className="completed-meal-qty">x{meal.quantite || 1}</span>
                    <span className="completed-meal-subtotal">{subtotal.replace('.', ',')} €</span>
                  </div>
                )
              })}
            </div>

            {order.commentaire && (
              <div className="completed-comment-box">
                <span className="completed-comment-label">Commentaire client :</span>
                <span className="completed-comment-text">• {order.commentaire}</span>
              </div>
            )}

            {!isRefusedOrCancelled && (
              <div className="completed-print-row">
                <button className="completed-print-btn" onClick={() => setShowReceipt(true)}>
                  <Printer size={18} />
                  Imprimer le ticket de caisse
                </button>
              </div>
            )}
          </div>
        </div>
      </div>
      {showReceipt && (
        <ReceiptPopup order={order} onClose={() => setShowReceipt(false)} />
      )}
    </div>
  )
}

export default CompletedOrderModal
