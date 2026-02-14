import React, { useState, useEffect } from 'react'
import { X, Printer, ChefHat, Clock, User, Phone, Calendar, CreditCard, Tag, CheckCircle, XCircle, Timer, Users, MapPin, Map, Play, Square } from 'lucide-react'
import ReceiptPopup from './ReceiptPopup'
import './OrderModal.css'

const DELIVERY_PREP_TIMES = [5, 10, 15, 20, 25, 30]
const TAKEAWAY_PREP_TIMES = [5, 10, 15, 20]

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

function OrderModal({ order, action, onClose, onUpdate, allOrders, onSwitchOrder, onCancelNotify, onOpenPlanForAssign }) {
  const [selectedPrepTime, setSelectedPrepTime] = useState(15)
  const [avecCouverts, setAvecCouverts] = useState(null)
  const [tableNumber, setTableNumber] = useState(order.tableNumber || '')
  const [showSuccess, setShowSuccess] = useState(false)
  const [successMessage, setSuccessMessage] = useState('')
  const [showReceipt, setShowReceipt] = useState(false)
  const [showCancelConfirm, setShowCancelConfirm] = useState(false)
  const [showNoShowConfirm, setShowNoShowConfirm] = useState(false)
  const [elapsedTime, setElapsedTime] = useState(0)

  useEffect(() => {
    if (order.serviceStatus === 'service_demarre') {
      const startTime = order.serviceStartedAt || Date.now()
      const updateTimer = () => {
        const elapsed = Math.floor((Date.now() - startTime) / 1000)
        setElapsedTime(elapsed)
      }
      updateTimer()
      const interval = setInterval(updateTimer, 1000)
      return () => clearInterval(interval)
    }
  }, [order.serviceStartedAt, order.serviceStatus])

  const isDelivery = order.type.toLowerCase().includes('livraison')
  const isTakeaway = order.type.toLowerCase().includes('emporter')
  const isReservation = order.type.toLowerCase().includes('réservation')
  const isGrouped = order.commandeGroupee
  const isWaitingPrep = order.etat.toLowerCase().includes('en attente de préparation')
  const isAttenteChoix = (order.etatFacture || '').toLowerCase().includes('attente du choix')
  const depositPerPerson = order.empreinteCB || 5
  const nbPersonnes = parseInt(order.nombrePersonnes) || 1
  const depositTotal = depositPerPerson * nbPersonnes
  const isPaid = (order.etatFacture || '').toLowerCase() === 'payée'
  const isAccepted = !order.etat.toLowerCase().includes('nouvelle')
  const isCancelledOrRefused = (order.etatFacture || '').toLowerCase().includes('annul') || (order.etatReel || '').toLowerCase().includes('annul') || (order.etatReel || '').toLowerCase().includes('refus')
  const canShowReceipt = isAccepted && !isCancelledOrRefused

  const prepTimes = isDelivery ? DELIVERY_PREP_TIMES : TAKEAWAY_PREP_TIMES

  const groupMembers = isGrouped && order.groupId && allOrders
    ? allOrders.filter(o => o.groupId === order.groupId && o.id !== order.id)
    : []

  const handleAccept = () => {
    setSuccessMessage(isReservation ? 'Réservation acceptée !' : 'Commande acceptée !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'En attente de préparation',
        etatReel: 'En attente de préparation',
        prepTime: selectedPrepTime,
        avecCouverts: avecCouverts === 'oui',
        tableNumber,
      }, order.groupId)
    }, 1200)
  }

  const handleStartPrep = () => {
    setSuccessMessage(isTakeaway ? 'Commande en préparation !' : 'En cours de service !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'En cours de service',
        etatReel: 'En cours de service',
        ...(isDelivery ? { serviceStatus: 'en_cuisine' } : {}),
        ...(isReservation ? { serviceStatus: 'en_service' } : {}),
        ...(isTakeaway ? { serviceStatus: 'en_preparation' } : {}),
      })
    }, 1200)
  }

  const handleTakeawayReady = () => {
    setSuccessMessage('Commande prête !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        serviceStatus: 'pret_a_recuperer',
      })
    }, 1200)
  }

  const handleTakeawayPickedUp = () => {
    setSuccessMessage('Commande récupérée !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'Traité',
        etatReel: 'Récupéré',
        serviceStatus: null,
        deliveryStatus: 'Livrée',
      })
    }, 1200)
  }

  const handleDeliveryReady = () => {
    setSuccessMessage("C'est prêt !")
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        serviceStatus: 'attente_livreur',
      })
    }, 1200)
  }

  const handleDeliveryHandoff = () => {
    setSuccessMessage('Commande remise au livreur !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        serviceStatus: 'en_livraison',
      })
    }, 1200)
  }

  const handleDeliveryArchive = () => {
    setSuccessMessage('Commande archivée !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'Traité',
        etatReel: 'Livré',
        serviceStatus: null,
        deliveryStatus: 'Livrée',
      })
    }, 1200)
  }

  const handleStartService = () => {
    setSuccessMessage('Service démarré !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        serviceStatus: 'service_demarre',
        serviceStartedAt: Date.now(),
      })
    }, 1200)
  }

  const handleCloseService = () => {
    setSuccessMessage('Service clôturé !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'Traité',
        etatReel: 'Servi au client',
        serviceStatus: null,
        deliveryStatus: 'Livrée',
        serviceStartedAt: null,
      })
    }, 1200)
  }

  const handleNoShow = () => {
    setShowNoShowConfirm(false)
    const depositPerPerson = order.empreinteCB || 5
    const nbPersonnes = parseInt(order.nombrePersonnes) || 1
    const depositTotal = (depositPerPerson * nbPersonnes).toFixed(2)
    setSuccessMessage(`Client absent — ${depositTotal}€ conservés`)
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'Traité',
        etatReel: 'Client absent',
        serviceStatus: null,
        deliveryStatus: 'Annulée',
        serviceStartedAt: null,
        prix: depositTotal,
        etatFacture: 'no-show',
      })
    }, 1200)
  }

  const handleReady = () => {
    setSuccessMessage('Traité !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'Traité',
        etatReel: 'Servi au client',
      })
    }, 1200)
  }

  const handleServed = () => {
    setSuccessMessage('Commande clôturée !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'Traité',
        etatReel: 'Clôturé',
      })
    }, 1200)
  }

  const handleRefuse = () => {
    setSuccessMessage(isReservation ? 'Réservation refusée' : 'Commande refusée')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'Traité',
        etatReel: 'Refusé',
        etatFacture: 'annulée',
        prix: '0.00',
        deliveryStatus: 'Refusée',
      })
    }, 1200)
  }

  const handleClientCancelled = () => {
    setShowCancelConfirm(false)
    setSuccessMessage('Commande annulée')
    setShowSuccess(true)
    if (onCancelNotify) onCancelNotify(order)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'Traité',
        etatReel: 'Annulé',
        etatFacture: 'annulée',
        prix: '0.00',
        deliveryStatus: 'Annulée',
      })
    }, 1200)
  }

  const handleArchiveCancelled = () => {
    setSuccessMessage('Commande archivée !')
    setShowSuccess(true)
    setTimeout(() => {
      onUpdate(order.id, {
        etat: 'Traité',
        etatReel: 'Annulé',
        etatFacture: 'annulée',
        prix: '0.00',
        deliveryStatus: 'Annulée',
      })
    }, 1200)
  }

  if (showSuccess) {
    return (
      <div className="modal-overlay" onClick={onClose}>
        <div className="modal-success" onClick={e => e.stopPropagation()}>
          <CheckCircle size={64} className="success-icon" />
          <p className="success-message">{successMessage}</p>
        </div>
      </div>
    )
  }

  if (showCancelConfirm) {
    return (
      <div className="modal-overlay" onClick={() => setShowCancelConfirm(false)}>
        <div className="modal-cancel-confirm" onClick={e => e.stopPropagation()}>
          <h3>Confirmer l'annulation</h3>
          <p>Le client a annulé la commande au téléphone ?</p>
          <p className="cancel-warning">La commande sera archivée dans l'onglet Livrées avec le statut "Annulée" et un montant de 0,00 €.</p>
          <div className="cancel-confirm-actions">
            <button className="btn-cancel-confirm" onClick={handleClientCancelled}>
              Confirmer l'annulation
            </button>
            <button className="btn-cancel-back" onClick={() => setShowCancelConfirm(false)}>
              Retour
            </button>
          </div>
        </div>
      </div>
    )
  }

  if (showNoShowConfirm) {
    const depositPerPerson = order.empreinteCB || 5
    const nbPersonnes = parseInt(order.nombrePersonnes) || 1
    const depositTotal = (depositPerPerson * nbPersonnes).toFixed(2)
    return (
      <div className="modal-overlay" onClick={() => setShowNoShowConfirm(false)}>
        <div className="modal-cancel-confirm noshow-confirm" onClick={e => e.stopPropagation()}>
          <h3>Client absent ?</h3>
          <p>Le client ne s'est pas présenté après plus de 30 minutes ?</p>
          <p className="cancel-warning noshow-warning">La réservation sera archivée. L'empreinte CB de <strong>{depositTotal}€</strong> sera conservée par le restaurant.</p>
          <div className="cancel-confirm-actions">
            <button className="btn-cancel-confirm btn-noshow-confirm" onClick={handleNoShow}>
              Confirmer l'absence
            </button>
            <button className="btn-cancel-back" onClick={() => setShowNoShowConfirm(false)}>
              Retour
            </button>
          </div>
        </div>
      </div>
    )
  }

  const renderGroupNavigation = () => {
    if (!isGrouped || groupMembers.length === 0) return null
    const roleLabel = order.groupRole === 'hote' ? 'Hôte' : 'Guest'
    return (
      <div className="group-navigation">
        <div className="group-current-member">
          <span className="group-member-name">{order.client}</span>
          <span className={`group-role-label ${order.groupRole === 'hote' ? 'role-hote' : 'role-guest'}`}>
            ({roleLabel})
          </span>
        </div>
        {groupMembers.map(member => (
          <div className="group-member-link" key={member.id}>
            <span className="group-member-name">{member.client}</span>
            <span className={`group-role-label ${member.groupRole === 'hote' ? 'role-hote' : 'role-guest'}`}>
              ({member.groupRole === 'hote' ? 'Hôte' : 'Guest'})
            </span>
            <button
              className="group-switch-btn"
              onClick={(e) => {
                e.stopPropagation()
                if (onSwitchOrder) onSwitchOrder(member)
              }}
            >
              Réservation: {member.id}
            </button>
          </div>
        ))}
      </div>
    )
  }

  const isSolidaire = order.repasSolidaire

  const renderClientHeader = () => (
    <div className="modal-client-header">
      <div className="modal-client-name-row">
        <h3 className="modal-client-name">
          {order.client}
          {isGrouped && order.groupRole && (
            <span className={`modal-role-badge ${order.groupRole === 'hote' ? 'role-hote' : 'role-guest'}`}>
              ({order.groupRole === 'hote' ? 'Hôte' : 'Guest'})
            </span>
          )}
        </h3>
        {isDelivery && !isGrouped && <span className="modal-type-tag delivery-tag">livrée</span>}
        {isTakeaway && <span className="modal-type-tag takeaway-tag">à emporter</span>}
        {isSolidaire && <span className="modal-type-tag solidaire-tag">Repas solidaire</span>}
      </div>
      <p className="modal-client-phone">{order.telephone}</p>
    </div>
  )

  const renderInfoColumn = () => (
    <div className="modal-info-column">
      <div className="info-field">
        <span className="info-label">Date</span>
        <span className="info-value">{formatDate(order.date, order.heure)}</span>
      </div>
      <div className="info-field">
        <span className="info-label">ID client</span>
        <span className="info-value">{order.clientId || '—'}</span>
      </div>
      {isAttenteChoix ? (
        <div className="info-field">
          <span className="info-label">Empreinte CB</span>
          <span className="info-value deposit-highlight">{depositPerPerson}€ / convive × {nbPersonnes} = {depositTotal.toFixed(2)} €</span>
        </div>
      ) : (
        <div className="info-field">
          <span className="info-label">Total</span>
          <span className="info-value">{order.prix} €</span>
        </div>
      )}
      <div className="info-field">
        <span className="info-label">Type de commande</span>
        <span className="info-value">
          {isReservation && (!order.repas || order.repas.length === 0)
            ? 'réservation sans commande'
            : order.type.toLowerCase()}
          {isGrouped && ' groupée'}
          {isReservation && order.repas && order.repas.length > 0 && ' - sur place'}
        </span>
      </div>
      <div className="info-field">
        <span className="info-label">Statut</span>
        <span className="info-value">
          {isAttenteChoix ? 'en attente du choix des plats' :
           isWaitingPrep ? 'en attente de préparation' :
           isDelivery && order.serviceStatus === 'en_cuisine' ? 'en cours de préparation' :
           isDelivery && order.serviceStatus === 'attente_livreur' ? 'En attente du livreur' :
           isDelivery && order.serviceStatus === 'en_livraison' ? 'en cours de livraison' :
           isReservation && order.serviceStatus === 'service_demarre' ? 'service en cours' :
           isReservation && order.serviceStatus === 'en_service' ? 'en attente de démarrage' :
           order.etat.toLowerCase().includes('nouvelle') ? "en attente d'acceptation" :
           (order.etatFacture || order.etatReel.toLowerCase())}
        </span>
      </div>
      {isReservation && (
        <>
          <div className="info-field">
            <span className="info-label">Date de la réservation</span>
            <span className="info-value">{order.reservationPour || formatDate(order.date, order.heure)}</span>
          </div>
          <div className="info-field">
            <span className="info-label">Nombre de personnes</span>
            <span className="info-value">{order.nombrePersonnes || '—'}</span>
          </div>
          {order.terrasse && (
            <div className="info-field">
              <span className="info-label">Préférence</span>
              <span className="info-value terrasse-highlight">En terrasse si possible</span>
            </div>
          )}
        </>
      )}
    </div>
  )

  const renderCutleryOption = () => (
    <div className="cutlery-section">
      <span className="cutlery-label">Avec couverts</span>
      <div className="cutlery-options">
        <button
          className={`cutlery-btn ${avecCouverts === 'oui' ? 'selected' : ''}`}
          onClick={() => setAvecCouverts('oui')}
        >
          Oui
        </button>
        <button
          className={`cutlery-btn ${avecCouverts === 'non' ? 'selected' : ''}`}
          onClick={() => setAvecCouverts('non')}
        >
          Non
        </button>
      </div>
    </div>
  )

  const renderPrepTimeSelector = () => (
    <div className="prep-time-section">
      <span className="prep-time-title">Temps de préparation</span>
      <div className="prep-time-grid">
        {prepTimes.map(time => (
          <button
            key={time}
            className={`prep-time-btn ${selectedPrepTime === time ? 'selected' : ''}`}
            onClick={() => setSelectedPrepTime(time)}
          >
            {time} min
          </button>
        ))}
      </div>
    </div>
  )

  const renderTableInput = () => (
    <div className="table-input-section">
      {isReservation && order.commentaire && order.commentaire.toLowerCase().includes('table') && (
        <p className="table-request-text">
          Le client a demandé une table: {order.commentaire.toLowerCase().includes('terrasse') ? 'en terrasse' : order.commentaire.toLowerCase().includes('fenêtre') ? 'près de la fenêtre' : 'intérieur'}
        </p>
      )}
      <div className="table-input-row">
        <span className="table-label">Numéro de table</span>
        <input
          type="text"
          className="table-input"
          value={tableNumber}
          onChange={e => setTableNumber(e.target.value)}
          placeholder="—"
        />
      </div>
      {onOpenPlanForAssign && (
        <button
          className="btn-vue-plan"
          onClick={() => onOpenPlanForAssign(order)}
        >
          <Map size={16} />
          Vue plan de table
        </button>
      )}
    </div>
  )

  const renderMealsList = () => {
    const calcMealSubtotal = (repas) => {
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

    return (
      <div className="meals-section">
        <div className="meals-list">
          {order.repas.length === 0 ? (
            <div className="meals-empty">
              {isAttenteChoix ? (
                <div className="attente-choix-info">
                  <div className="attente-choix-title">En attente du choix des plats</div>
                  <p className="attente-choix-text">Le client n'a pas encore envoyé sa commande de plats.</p>
                  <div className="attente-choix-deposit">
                    <CreditCard size={16} />
                    <span>Empreinte CB : {depositPerPerson}€ × {nbPersonnes} convive{nbPersonnes > 1 ? 's' : ''} = <strong>{depositTotal.toFixed(2)} €</strong></span>
                  </div>
                  <p className="attente-choix-note">En cas d'annulation tardive, l'empreinte sera prélevée.</p>
                </div>
              ) : isReservation ? (
                <div className="reservation-no-meals">
                  <p className="reservation-no-meals-text">Il n'y a pas de<br/>commande de plats<br/>pour cette réservation</p>
                </div>
              ) : 'Aucun plat'}
            </div>
          ) : (
            order.repas.map((repas, idx) => {
              const subtotal = calcMealSubtotal(repas)

              return (
                <div className="meal-item" key={idx}>
                  <div className="meal-info">
                    <div className="meal-image">
                      <div className="meal-image-placeholder">
                        <ChefHat size={20} />
                      </div>
                      <span className="meal-price-badge">{repas.prix}€</span>
                    </div>
                    <div className="meal-details">
                      <span className="meal-name">{repas.nom}</span>
                      {repas.infos && <span className="meal-desc">{repas.infos}</span>}
                      {repas.toppings && repas.toppings.length > 0 && (
                        <div className="meal-toppings">
                          {repas.toppings.map((t, tIdx) => (
                            <div key={tIdx}>
                              <div className="meal-topping-item">
                                <span className="meal-topping-name">+ {t.nom}</span>
                                {parseFloat(t.prix) > 0 && <span className="meal-topping-price">(+{parseFloat(t.prix).toFixed(2)}€)</span>}
                              </div>
                              {t.sousToppings && t.sousToppings.map((st, stIdx) => (
                                <div className="meal-sous-topping-item" key={stIdx}>
                                  <span className="meal-topping-name">- {st.nom}</span>
                                  {parseFloat(st.prix) > 0 && <span className="meal-topping-price">(+{parseFloat(st.prix).toFixed(2)}€)</span>}
                                </div>
                              ))}
                            </div>
                          ))}
                        </div>
                      )}
                      {repas.commentaire && (
                        <div className="meal-comment-inline">
                          <span className="meal-comment-label">Commentaire sur le plat</span>
                          <span>• {repas.commentaire}</span>
                        </div>
                      )}
                    </div>
                  </div>
                  <span className="meal-qty">x{repas.quantite}</span>
                  <span className="meal-subtotal">{subtotal.toFixed(2)} €</span>
                </div>
              )
            })
          )}
        </div>
      </div>
    )
  }

  const renderComment = () => {
    if (!order.commentaire) return null
    return (
      <div className="comment-section">
        <span className="comment-label">Commentaire client</span>
        <div className="comment-box">
          <span>• {order.commentaire}</span>
        </div>
      </div>
    )
  }

  const renderAcceptActions = () => (
    <div className="modal-actions-bottom">
      <button className="btn-accept" onClick={handleAccept}>
        {isReservation ? 'Accepter cette réservation' : 'Accepter cette commande'}
      </button>
      <div className="modal-actions-row">
        <button className="btn-refuse" onClick={handleRefuse}>
          {isReservation ? 'Refuser cette réservation' : 'Refuser cette commande'}
        </button>
        {isReservation && (
          <button className="btn-refuse btn-waitlist" onClick={onClose}>
            Mettre en liste d'attente (10ème)
          </button>
        )}
      </div>
      {isReservation && (
        <div className="serveur-info">
          Traiter Par (serveur) : Romain Dubois
        </div>
      )}
    </div>
  )

  const renderWaitingPrepActions = () => (
    <div className="modal-actions-bottom">
      <button className="btn-accept btn-accepted-disabled" disabled>
        Commande déjà acceptée !
      </button>
      <button className="btn-link cancel-link" onClick={() => setShowCancelConfirm(true)}>
        Le client a annulé la commande au téléphone
      </button>
    </div>
  )

  const renderAcceptOrderContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {!isReservation && renderCutleryOption()}
        {renderGroupNavigation()}
        {!isReservation && renderPrepTimeSelector()}
        {isReservation && renderTableInput()}
        {renderAcceptActions()}
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
        {canShowReceipt && (
          <div className="print-row">
            <button className="btn-print" title="Imprimer le ticket" onClick={() => setShowReceipt(true)}>
              <Printer size={22} />
            </button>
          </div>
        )}
      </div>
    </div>
  )

  const renderWaitingPrepContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {!isReservation && renderCutleryOption()}
        {renderGroupNavigation()}
        {!isReservation && renderPrepTimeSelector()}
        {renderWaitingPrepActions()}
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
        {canShowReceipt && (
          <div className="print-row">
            <button className="btn-print" title="Imprimer le ticket" onClick={() => setShowReceipt(true)}>
              <Printer size={22} />
            </button>
          </div>
        )}
      </div>
    </div>
  )

  const renderPreparationContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <div className="prep-status-text">
            <p>Vous préparez cette commande ?</p>
            <p>Mettez à jour le statut de commande</p>
          </div>
          <button className="btn-accept btn-orange" onClick={handleStartPrep}>
            Commande en préparation
          </button>
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
        {canShowReceipt && (
          <div className="print-row">
            <button className="btn-print" title="Imprimer le ticket" onClick={() => setShowReceipt(true)}>
              <Printer size={22} />
            </button>
          </div>
        )}
      </div>
    </div>
  )

  const renderReadyContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <div className="prep-status-text">
            <p>Cette commande est prête ?</p>
            <p>Mettez à jour le statut de commande</p>
          </div>
          <button className="btn-accept btn-ready" onClick={handleReady}>
            Marquer comme traité
          </button>
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
        {canShowReceipt && (
          <div className="print-row">
            <button className="btn-print" title="Imprimer le ticket" onClick={() => setShowReceipt(true)}>
              <Printer size={22} />
            </button>
          </div>
        )}
      </div>
    </div>
  )

  const renderServedContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <button className="btn-accept btn-served" onClick={handleServed}>
            Clôturer la commande
          </button>
          <button className="btn-refuse" onClick={onClose}>
            Clôturer la table
          </button>
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
        {canShowReceipt && (
          <div className="print-row">
            <button className="btn-print" title="Imprimer le ticket" onClick={() => setShowReceipt(true)}>
              <Printer size={22} />
            </button>
          </div>
        )}
      </div>
    </div>
  )

  const formatElapsed = (seconds) => {
    const mins = Math.floor(seconds / 60)
    const secs = seconds % 60
    return `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`
  }

  const getTimerColor = (seconds) => {
    const durMin = order.serviceDurationMin || 45
    const extraMin = order.serviceExtraMin || 0
    const totalSec = (durMin + extraMin) * 60
    const remaining = totalSec - seconds
    const mins = Math.floor(seconds / 60)
    if (remaining <= 0 || mins >= 45) return '#F44336'
    if (remaining <= 10 * 60 || mins >= 30) return '#FF9800'
    return '#4CAF50'
  }

  const renderReservationStartServiceContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        {renderTableInput()}
        <div className="modal-actions-bottom">
          <div className="prep-status-text">
            <p className="prep-status-question">La table est prête</p>
            <p>Démarrez le service pour lancer le chronomètre</p>
          </div>
          <button className="btn-accept btn-purple" onClick={handleStartService}>
            <Play size={18} />
            Démarrer le service
          </button>
          <button className="noshow-link" onClick={() => setShowNoShowConfirm(true)}>
            Le client ne s'est pas présenté (plus 30 min)
          </button>
          {canShowReceipt && (
            <button className="btn-refuse btn-print-receipt" onClick={() => setShowReceipt(true)}>
              <Printer size={16} />
              Imprimer le ticket de caisse
            </button>
          )}
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
      </div>
    </div>
  )

  const renderReservationActiveServiceContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        <div className="service-timer-section">
          <div className="service-timer-label">
            <Timer size={16} />
            <span>Durée du service</span>
          </div>
          <div className="service-timer-display" style={{ color: getTimerColor(elapsedTime) }}>
            <span className="service-timer-value">{formatElapsed(elapsedTime)}</span>
          </div>
          <div className="service-timer-bar">
            <div
              className="service-timer-progress"
              style={{
                width: `${(elapsedTime / (45 * 60)) * 75}%`,
                background: getTimerColor(elapsedTime)
              }}
            />
          </div>
          <div className="service-timer-markers">
            <span>0 min</span>
            <span>15 min</span>
            <span>30 min</span>
            <span>45 min+</span>
          </div>
        </div>
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <button className="btn-accept btn-close-service" onClick={handleCloseService}>
            <Square size={16} />
            Clôturer le service
          </button>
          {canShowReceipt && (
            <button className="btn-refuse btn-print-receipt" onClick={() => setShowReceipt(true)}>
              <Printer size={16} />
              Imprimer le ticket de caisse
            </button>
          )}
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
      </div>
    </div>
  )

  const renderTakeawayPrepContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <div className="prep-status-text">
            <p className="prep-status-question">La commande est en cours de préparation</p>
            <p>Une fois prête, mettez à jour le statut pour prévenir le client</p>
          </div>
          <button className="btn-accept btn-orange" onClick={handleTakeawayReady}>
            C'est prêt !
          </button>
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
        {canShowReceipt && (
          <div className="print-row">
            <button className="btn-print" title="Imprimer le ticket" onClick={() => setShowReceipt(true)}>
              <Printer size={22} />
            </button>
          </div>
        )}
      </div>
    </div>
  )

  const renderTakeawayReadyContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <div className="prep-status-text">
            <p className="prep-status-question">La commande est prête !</p>
            <p>Le client va venir la récupérer. Confirmez la remise une fois effectuée.</p>
          </div>
          <button className="btn-accept btn-green" onClick={handleTakeawayPickedUp}>
            Commande récupérée
          </button>
          {canShowReceipt && (
            <button className="btn-refuse btn-print-receipt" onClick={() => setShowReceipt(true)}>
              <Printer size={16} />
              Imprimer le ticket de caisse
            </button>
          )}
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
      </div>
    </div>
  )

  const renderDeliveryReadyContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <div className="prep-status-text">
            <p className="prep-status-question">La commande est prête ?</p>
            <p>Mettez à jour le statut de commande pour prévenir le client et livreur</p>
          </div>
          <button className="btn-accept" onClick={handleDeliveryReady}>
            C'est prêt !
          </button>
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
        {canShowReceipt && (
          <div className="print-row">
            <button className="btn-print" title="Imprimer le ticket" onClick={() => setShowReceipt(true)}>
              <Printer size={22} />
            </button>
          </div>
        )}
      </div>
    </div>
  )

  const renderDeliveryHandoffContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <div className="prep-status-text">
            <p className="prep-status-question">Le livreur assigné est arrivée ?</p>
            <p>Mettez à jour le statut de commande pour activer le suivi de livraison.</p>
          </div>
          <button className="btn-accept" onClick={handleDeliveryHandoff}>
            Commande remise au livreur !
          </button>
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
        {canShowReceipt && (
          <div className="print-row">
            <button className="btn-print" title="Imprimer le ticket" onClick={() => setShowReceipt(true)}>
              <Printer size={22} />
            </button>
          </div>
        )}
      </div>
    </div>
  )

  const renderDeliveryTrackingContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <button className="btn-accept" onClick={handleDeliveryArchive}>
            Archiver la commande
          </button>
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="delivery-tracking-map">
          <div className="tracking-map-placeholder">
            <Map size={48} />
            <p>Suivi de livraison en temps réel</p>
            <span>via l'API du prestataire de livraison</span>
          </div>
        </div>
      </div>
    </div>
  )

  const renderCancelledContent = () => (
    <div className="modal-two-column">
      <div className="modal-col-left">
        {renderClientHeader()}
        {renderInfoColumn()}
        {renderGroupNavigation()}
        <div className="modal-actions-bottom">
          <div className="prep-status-text cancelled-status">
            <p>Cette commande a été annulée</p>
          </div>
          <button className="btn-accept btn-archive" onClick={handleArchiveCancelled}>
            Archiver la commande
          </button>
        </div>
      </div>
      <div className="modal-col-divider" />
      <div className="modal-col-right">
        <div className="meals-header-label">
          <span className="meals-col-name">Plats</span>
          <span className="meals-col-qty">Quantité</span>
          <span className="meals-col-sub">Sous-total</span>
        </div>
        {renderMealsList()}
        {renderComment()}
        {canShowReceipt && (
          <div className="print-row">
            <button className="btn-print" title="Imprimer le ticket" onClick={() => setShowReceipt(true)}>
              <Printer size={22} />
            </button>
          </div>
        )}
      </div>
    </div>
  )

  const renderContent = () => {
    if (order.etatFacture && order.etatFacture.toLowerCase().includes('annul') && !order.etat.toLowerCase().includes('traité')) {
      return renderCancelledContent()
    }
    if (isWaitingPrep) {
      return renderWaitingPrepContent()
    }
    switch (action) {
      case 'accept_order':
      case 'accept_reservation':
        return renderAcceptOrderContent()
      case 'preparation':
        return renderPreparationContent()
      case 'takeaway_prep':
        return renderTakeawayPrepContent()
      case 'takeaway_ready':
        return renderTakeawayReadyContent()
      case 'delivery_ready':
        return renderDeliveryReadyContent()
      case 'delivery_handoff':
        return renderDeliveryHandoffContent()
      case 'delivery_tracking':
        return renderDeliveryTrackingContent()
      case 'reservation_kitchen':
      case 'reservation_served':
      case 'reservation_service':
      case 'reservation_active_service':
        if (order.serviceStatus === 'service_demarre') return renderReservationActiveServiceContent()
        return renderReservationStartServiceContent()
      case 'ready':
        return renderReadyContent()
      case 'served':
        return renderServedContent()
      default:
        return renderAcceptOrderContent()
    }
  }

  return (
    <>
      <div className="modal-overlay" onClick={onClose}>
        <div className="modal-container" onClick={e => e.stopPropagation()}>
          <div className="modal-header">
            <h2 className="modal-title">
              {isReservation && (!order.repas || order.repas.length === 0) ? 'Réservation' : 'Commande'} {order.id}
              {isGrouped && <Users size={20} className="modal-group-icon" />}
            </h2>
            <button className="modal-close" onClick={onClose}>
              <X size={24} />
            </button>
          </div>
          <div className="modal-content">
            {renderContent()}
          </div>
        </div>
      </div>
      {showReceipt && (
        <ReceiptPopup order={order} onClose={() => setShowReceipt(false)} />
      )}
    </>
  )
}

export default OrderModal
