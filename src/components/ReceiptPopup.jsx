import React, { useRef } from 'react'
import { X, ChevronLeft, Printer } from 'lucide-react'
import './ReceiptPopup.css'

function formatReceiptDate(dateStr) {
  if (!dateStr) return '—'
  try {
    const d = new Date(dateStr.replace(' ', 'T'))
    if (isNaN(d.getTime())) return dateStr
    const dd = String(d.getDate()).padStart(2, '0')
    const mm = String(d.getMonth() + 1).padStart(2, '0')
    const yyyy = d.getFullYear()
    const hh = String(d.getHours()).padStart(2, '0')
    const min = String(d.getMinutes()).padStart(2, '0')
    return `${dd}/${mm}/${yyyy} ${hh}:${min}`
  } catch {
    return dateStr
  }
}

function calcMealTotal(repas) {
  const prix = parseFloat(repas.prix) || 0
  const qty = parseInt(repas.quantite) || 1
  let toppingsTotal = 0
  if (repas.toppings) {
    repas.toppings.forEach(t => {
      toppingsTotal += parseFloat(t.prix) || 0
      if (t.sousToppings) {
        t.sousToppings.forEach(st => {
          toppingsTotal += parseFloat(st.prix) || 0
        })
      }
    })
  }
  return (prix + toppingsTotal) * qty
}

function ReceiptPopup({ order, onClose }) {
  const receiptRef = useRef(null)

  if (!order) return null

  const isAccepted = !order.etat?.toLowerCase().includes('nouvelle')
  const isCancelledOrRefused = (order.etatFacture || '').toLowerCase().includes('annul') || (order.etatReel || '').toLowerCase().includes('annul') || (order.etatReel || '').toLowerCase().includes('refus')
  if (!isAccepted || isCancelledOrRefused) return null

  const repas = order.repas || []
  const total = repas.reduce((sum, r) => sum + calcMealTotal(r), 0)
  const isCancelled = (order.etatFacture || '').toLowerCase().includes('annul')
  const tvaRate = 10
  const tvaAmount = total * tvaRate / (100 + tvaRate)
  const totalHT = total - tvaAmount
  const isGrouped = order.commandeGroupee
  const livreurName = order.livreur ? order.livreur.nom : null
  const isDelivery = order.type.toLowerCase().includes('livraison')
  const isReservation = order.type.toLowerCase().includes('réservation')
  const nbPersonnes = parseInt(order.nombrePersonnes) || 0

  const handlePrint = () => {
    const printContent = receiptRef.current
    if (!printContent) return
    const printWindow = window.open('', '_blank', 'width=400,height=700')
    printWindow.document.write(`
      <!DOCTYPE html>
      <html>
      <head>
        <title>Ticket - ${order.id}</title>
        <style>
          body { font-family: 'Courier New', monospace; padding: 20px; max-width: 320px; margin: 0 auto; font-size: 12px; color: #333; }
          .r-header { text-align: center; padding-bottom: 10px; border-bottom: 1px dashed #999; margin-bottom: 10px; }
          .r-header h2 { margin: 0 0 4px; font-size: 18px; font-weight: 800; }
          .r-header p { margin: 2px 0; font-size: 11px; color: #555; }
          .r-order-badge { background: #FF9800; color: white; padding: 4px 10px; border-radius: 6px; display: inline-block; font-size: 11px; font-weight: 700; margin: 6px 0; }
          .r-giveats-badge { background: #FF9800; color: white; padding: 6px 14px; border-radius: 20px; display: inline-block; font-size: 13px; font-weight: 800; margin: 6px 0; }
          .r-client { text-align: center; margin: 10px 0; }
          .r-client-name { font-size: 20px; font-weight: 800; }
          .r-client-date { font-size: 12px; font-style: italic; color: #555; }
          .r-items { border-top: 1px dashed #999; border-bottom: 1px dashed #999; padding: 10px 0; margin: 10px 0; }
          .r-item-line { display: flex; justify-content: space-between; padding: 2px 0; font-size: 12px; }
          .r-item-name { font-weight: 600; }
          .r-topping { padding-left: 12px; font-size: 11px; color: #666; }
          .r-sous-topping { padding-left: 24px; font-size: 10px; color: #888; }
          .r-comment { padding-left: 12px; font-size: 10px; color: #888; font-style: italic; }
          .r-total { text-align: center; font-size: 16px; font-weight: 800; margin: 10px 0; }
          .r-tva { border-top: 1px dashed #999; padding-top: 8px; margin-top: 8px; }
          .r-tva-row { display: flex; justify-content: space-between; font-size: 11px; padding: 2px 0; }
          .r-tva-header { font-weight: 700; border-bottom: 1px solid #ddd; padding-bottom: 4px; margin-bottom: 4px; }
          .r-payment { border-top: 1px dashed #999; padding-top: 8px; margin-top: 8px; }
          .r-payment-title { font-weight: 700; font-size: 12px; margin-bottom: 4px; }
          .r-payment-row { display: flex; justify-content: space-between; font-size: 12px; }
          .r-geeds { text-align: center; border-top: 1px dashed #999; padding-top: 10px; margin-top: 10px; }
          .r-geeds-badge { background: #FF9800; color: white; padding: 4px 12px; border-radius: 16px; font-weight: 700; display: inline-block; margin: 4px 0; }
          .r-footer { text-align: center; margin-top: 8px; font-size: 10px; color: #888; }
          .r-group-label { text-align: center; font-size: 11px; color: #700CBF; font-weight: 600; margin: 4px 0; }
          .r-reservation-info { text-align: center; font-size: 11px; color: #555; margin: 4px 0; }
        </style>
      </head>
      <body>${printContent.innerHTML}</body>
      </html>
    `)
    printWindow.document.close()
    printWindow.focus()
    setTimeout(() => {
      printWindow.print()
      printWindow.close()
    }, 300)
  }

  return (
    <div className="receipt-overlay" onClick={onClose}>
      <div className="receipt-container" onClick={e => e.stopPropagation()}>
        <div className="receipt-top-bar">
          <button className="receipt-top-print" onClick={handlePrint}>Imprimer</button>
        </div>

        <div className="receipt-nav-bar">
          <button className="receipt-nav-btn" onClick={onClose}><ChevronLeft size={20} /></button>
          <button className="receipt-nav-btn" onClick={onClose}><X size={20} /></button>
        </div>

        <div className="receipt-content" ref={receiptRef}>
          <div className="receipt-restaurant-header">
            <h2 className="receipt-restaurant-name">Bagel Corner</h2>
            <p>Bagel Corner - Gobelins 5eme</p>
            <p>54 rue Jeanne D'arc</p>
            <p>75005 Paris</p>
            <p className="receipt-siret">N° Siret 83749055600011</p>
            <p>Tél 01 88 32 01 32</p>
          </div>

          <div className="receipt-order-info">
            <span className="receipt-order-badge">
              commande N° {order.numeroCommande || order.id} - {order.type}
            </span>
          </div>

          <div className="receipt-giveats-row">
            <span className="receipt-giveats-badge">
              <span className="receipt-giveats-icon">G</span> Giveats {isReservation && order.tableNumber ? `- Table n° ${order.tableNumber}` : order.id}
            </span>
          </div>

          <div className="receipt-traite-info">
            <p>Traité par (serveur): {order.client}</p>
            {isDelivery && livreurName && <p>Livré Par : {livreurName}</p>}
            {isReservation && order.tableNumber && <p>Table : {order.tableNumber}</p>}
            {isReservation && nbPersonnes > 0 && <p>{nbPersonnes} convive{nbPersonnes > 1 ? 's' : ''}</p>}
          </div>

          {isGrouped && (
            <div className="receipt-group-label">
              Commande Groupée - {order.groupRole === 'hote' ? 'Hôte' : 'Guest'}
            </div>
          )}

          <div className="receipt-client-section">
            <span className="receipt-client-name">{order.client}</span>
            <span className="receipt-client-date">
              Prévue pour le
            </span>
            <span className="receipt-client-date">
              {formatReceiptDate(order.dateService || order.dateSaisie)}
            </span>
          </div>

          <div className="receipt-items-section">
            {repas.map((r, idx) => {
              const p = parseFloat(r.prix) || 0
              const q = parseInt(r.quantite) || 0
              const mealBase = p * q
              return (
                <div className="receipt-meal-block" key={idx}>
                  <div className="receipt-meal-line">
                    <span>{q}  {r.nom}</span>
                    <span>{mealBase.toFixed(2)}</span>
                  </div>
                  {r.toppings && r.toppings.map((t, tIdx) => (
                    <div key={tIdx}>
                      <div className="receipt-topping-line">
                        <span>+ {t.nom}</span>
                        <span>{parseFloat(t.prix) > 0 ? (parseFloat(t.prix) * q).toFixed(2) : ''}</span>
                      </div>
                      {t.sousToppings && t.sousToppings.map((st, stIdx) => (
                        <div className="receipt-sous-topping-line" key={stIdx}>
                          <span>- {st.nom}</span>
                          <span>{parseFloat(st.prix) > 0 ? (parseFloat(st.prix) * q).toFixed(2) : ''}</span>
                        </div>
                      ))}
                    </div>
                  ))}
                  {r.commentaire && (
                    <div className="receipt-meal-comment">"{r.commentaire}"</div>
                  )}
                </div>
              )
            })}
          </div>

          <div className="receipt-total-section">
            <span className={`receipt-total-label ${isCancelled ? 'cancelled' : ''}`}>
              {isCancelled ? 'ANNULÉE' : `PAYÉ : ${total.toFixed(2)} €`}
            </span>
          </div>

          {!isCancelled && (
            <>
              <div className="receipt-tva-section">
                <div className="receipt-tva-header">
                  <span>TVA %</span>
                  <span>TVA €</span>
                  <span>Total HT</span>
                  <span>Total TTC</span>
                </div>
                <div className="receipt-tva-row">
                  <span>{tvaRate}%</span>
                  <span>{tvaAmount.toFixed(2)}</span>
                  <span>{totalHT.toFixed(2)}</span>
                  <span>{total.toFixed(2)}</span>
                </div>
              </div>

              <div className="receipt-payment-section">
                <p className="receipt-payment-title">Moyen de paiement</p>
                <div className="receipt-payment-row">
                  <div>
                    <span className="receipt-payment-method">MasterCard</span>
                    <span className="receipt-payment-card">**** **** **** 5468</span>
                  </div>
                  <span className="receipt-payment-amount">{total.toFixed(2)} €</span>
                </div>
              </div>

              <div className="receipt-geeds-section">
                <p className="receipt-geeds-title">Geeds</p>
                <p className="receipt-geeds-text">Thanks to this order you win :</p>
                <span className="receipt-geeds-badge">40 geeds</span>
              </div>
            </>
          )}

          {order.commentaire && (
            <div className="receipt-general-comment">
              <p className="receipt-comment-label">Commentaire :</p>
              <p className="receipt-comment-text">{order.commentaire}</p>
            </div>
          )}
        </div>

        <div className="receipt-bottom-bar">
          <button className="receipt-bottom-print" onClick={handlePrint}>Imprimer</button>
        </div>
      </div>
    </div>
  )
}

export default ReceiptPopup
