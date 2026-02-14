import React from 'react'
import { Clock, User, Phone, Utensils, ShoppingBag, Truck, CalendarDays, MessageCircle, ChevronRight, Users, CreditCard } from 'lucide-react'
import './OrderCard.css'

const MONTHS_SHORT = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.']

function formatCardDate(dateStr) {
  if (!dateStr) return ''
  try {
    const d = new Date(dateStr)
    if (isNaN(d.getTime())) return dateStr
    const now = new Date()
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate())
    const orderDay = new Date(d.getFullYear(), d.getMonth(), d.getDate())
    if (orderDay.getTime() === today.getTime()) return "Aujourd'hui"
    return `Le ${d.getDate()} ${MONTHS_SHORT[d.getMonth()]} ${d.getFullYear()}`
  } catch {
    return dateStr
  }
}

function formatServiceDate(order) {
  if (!order.dateService) return ''
  try {
    const d = new Date(order.dateService.replace(' ', 'T'))
    if (isNaN(d.getTime())) return ''
    const h = String(d.getHours()).padStart(2, '0')
    const m = String(d.getMinutes()).padStart(2, '0')
    const month = MONTHS_SHORT[d.getMonth()]
    if (order.commandeGroupee) {
      return `Pour le ${d.getDate()} ${month} ${d.getFullYear()} à ${h}:${m}`
    }
    return `Pour le ${d.getDate()} ${month} ${d.getFullYear()} à partir de ${h}:${m}`
  } catch {
    return ''
  }
}

function getTypeIcon(type) {
  const t = type.toLowerCase()
  if (t.includes('livraison')) return <Truck size={14} />
  if (t.includes('emporter')) return <ShoppingBag size={14} />
  if (t.includes('réservation')) return <CalendarDays size={14} />
  return <Utensils size={14} />
}

function getTypeBadgeClass(type) {
  const t = type.toLowerCase()
  if (t.includes('livraison')) return 'type-delivery'
  if (t.includes('emporter')) return 'type-takeaway'
  if (t.includes('réservation')) return 'type-reservation'
  return ''
}

function getCardAccentColor(type) {
  const t = type.toLowerCase()
  if (t.includes('livraison')) return '#700CBF'
  if (t.includes('emporter')) return '#FF9800'
  if (t.includes('réservation')) return '#4CAF50'
  return '#700CBF'
}

function getStatusBadgeColor(etatFacture) {
  if (!etatFacture) return null
  const etat = etatFacture.toLowerCase()
  if (etat.includes('payée') || etat.includes('payee')) return { background: '#E8F5E9', color: '#2E7D32' }
  if (etat.includes('no-show')) return { background: '#FFF3E0', color: '#E65100' }
  if (etat.includes('annulée') || etat.includes('annulee') || etat.includes('annulé')) return { background: '#E3F2FD', color: '#1565C0' }
  if (etat.includes('attente')) return { background: '#FFF3E0', color: '#E65100' }
  return { background: '#F5F5F5', color: '#9E9E9E' }
}

function isWaitingPrep(order) {
  return order.etat.toLowerCase().includes('en attente de préparation')
}

function isCancelledOrder(order) {
  const ef = (order.etatFacture || '').toLowerCase()
  return ef.includes('annul') && !order.etat.toLowerCase().includes('traité')
}

function getCTAForOrder(order) {
  const type = order.type.toLowerCase()
  const etat = order.etat.toLowerCase()
  const isGrouped = order.commandeGroupee

  if (isCancelledOrder(order)) {
    return { label: 'Archiver la commande', color: '#9E9E9E', textColor: 'white', disabled: false, cancelled: true }
  }

  if (isWaitingPrep(order)) {
    return { label: 'En attente de préparation', color: '#9E9E9E', textColor: 'white', disabled: true }
  }

  if (type.includes('réservation')) {
    if (etat.includes('nouvelle')) return { label: 'Accepter cette réservation ?', color: '#700CBF', textColor: 'white' }
    if (etat.includes('traiter')) return { label: 'En préparation ?', color: '#FF9800', textColor: 'white' }
    if (etat.includes('service')) {
      const ss = order.serviceStatus || ''
      if (ss === 'service_demarre') return { label: 'Clôturer le service ?', color: '#F44336', textColor: 'white' }
      return { label: 'Servi au client ?', color: '#700CBF', textColor: 'white' }
    }
    if (etat.includes('traité')) return { label: 'Réservation terminée', color: '#9E9E9E', textColor: 'white' }
    return { label: 'Voir la réservation', color: '#700CBF', textColor: 'white' }
  }

  if (type.includes('livraison')) {
    if (isGrouped) {
      if (etat.includes('nouvelle')) return { label: 'Accepter cette commande ?', color: '#FF9800', textColor: 'white' }
      if (etat.includes('traiter')) return { label: 'En préparation ?', color: '#FF9800', textColor: 'white' }
      if (etat.includes('service')) {
        const ss = order.serviceStatus || ''
        if (ss === 'en_livraison') return { label: 'Suivre la commande', color: '#4CAF50', textColor: 'white' }
        if (ss === 'attente_livreur') return { label: 'Remise au livreur ?', color: '#FF9800', textColor: 'white' }
        return { label: "C'est prêt ?", color: '#FF9800', textColor: 'white' }
      }
      if (etat.includes('traité')) return { label: 'Archiver la commande >', color: '#9E9E9E', textColor: 'white' }
      return { label: 'Accepter cette commande ?', color: '#FF9800', textColor: 'white' }
    }
    if (order.emergency && etat.includes('traiter')) {
      return { label: 'Accepter cette commande ?', color: '#4CAF50', textColor: 'white' }
    }
    if (etat.includes('nouvelle')) return { label: 'Accepter cette commande ?', color: '#FF9800', textColor: '#FF9800', outlined: true }
    if (etat.includes('traiter')) return { label: 'En préparation ?', color: '#FF9800', textColor: 'white' }
    if (etat.includes('service')) {
      const ss = order.serviceStatus || ''
      if (ss === 'en_livraison') return { label: 'Suivre la commande', color: '#4CAF50', textColor: '#4CAF50', outlined: true }
      if (ss === 'attente_livreur') return { label: 'Remise au livreur ?', color: '#FF9800', textColor: '#FF9800', outlined: true }
      return { label: "C'est prêt ?", color: '#FF9800', textColor: '#FF9800', outlined: true }
    }
    if (etat.includes('traité')) return { label: 'Archiver la commande >', color: '#9E9E9E', textColor: '#9E9E9E', outlined: true }
    return { label: 'Accepter cette commande ?', color: '#FF9800', textColor: '#FF9800', outlined: true }
  }

  if (type.includes('emporter')) {
    if (etat.includes('nouvelle')) return { label: 'Accepter cette commande ?', color: '#FF9800', textColor: '#FF9800', outlined: true }
    if (etat.includes('traiter')) return { label: 'En préparation ?', color: '#FF9800', textColor: 'white' }
    if (etat.includes('service')) {
      const ss = order.serviceStatus || ''
      if (ss === 'en_preparation') return { label: 'En cours de préparation', color: '#FF9800', textColor: 'white' }
      if (ss === 'pret_a_recuperer') return { label: 'Prêt à récupérer', color: '#4CAF50', textColor: 'white' }
      return { label: 'En cours de préparation', color: '#FF9800', textColor: 'white' }
    }
    if (etat.includes('traité')) return { label: 'Commande récupérée', color: '#9E9E9E', textColor: '#9E9E9E', outlined: true }
    return { label: 'Accepter cette commande ?', color: '#FF9800', textColor: '#FF9800', outlined: true }
  }

  return { label: 'Voir la commande', color: '#700CBF', textColor: '#700CBF', outlined: true }
}

function renderServiceDate(order) {
  if (!order.dateService) return null
  try {
    const d = new Date(order.dateService.replace(' ', 'T'))
    if (isNaN(d.getTime())) return null
    const h = String(d.getHours()).padStart(2, '0')
    const m = String(d.getMinutes()).padStart(2, '0')
    const month = MONTHS_SHORT[d.getMonth()]
    const datePart = `${d.getDate()} ${month} ${d.getFullYear()}`
    if (order.commandeGroupee) {
      return <>Pour le <strong>{datePart}</strong> à {h}:{m}</>
    }
    return <>Pour le <strong>{datePart}</strong> à partir de {h}:{m}</>
  } catch {
    return null
  }
}

function formatElapsedCard(startedAt) {
  if (!startedAt) return '00:00'
  const elapsed = Math.floor((Date.now() - startedAt) / 1000)
  const mins = Math.floor(elapsed / 60)
  const secs = elapsed % 60
  return `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`
}

function getTimerColorCard(startedAt, durationMin = 45, extraMin = 0) {
  if (!startedAt) return '#4CAF50'
  const totalSec = (durationMin + extraMin) * 60
  const elapsed = Math.floor((Date.now() - startedAt) / 1000)
  const remaining = totalSec - elapsed
  const mins = Math.floor(elapsed / 60)
  if (remaining <= 0 || mins >= 45) return '#F44336'
  if (remaining <= 10 * 60 || mins >= 30) return '#FF9800'
  return '#4CAF50'
}

function OrderCard({ order, statusColor, onClick }) {
  const repas = order.repas || []
  const mealCount = repas.reduce((sum, r) => sum + (parseInt(r.quantite) || 0), 0)
  const isReservation = order.type.toLowerCase().includes('réservation')
  const isDelivery = order.type.toLowerCase().includes('livraison')
  const isGrouped = order.commandeGroupee
  const accentColor = getCardAccentColor(order.type)
  const cta = getCTAForOrder(order)
  const statusBadge = getStatusBadgeColor(order.etatFacture)
  const isServiceActive = isReservation && order.serviceStatus === 'service_demarre'

  const [timerDisplay, setTimerDisplay] = React.useState('')
  const [timerColor, setTimerColor] = React.useState('#4CAF50')

  React.useEffect(() => {
    if (isServiceActive) {
      const startTime = order.serviceStartedAt || Date.now()
      const dur = order.serviceDurationMin || 45
      const extra = order.serviceExtraMin || 0
      const update = () => {
        setTimerDisplay(formatElapsedCard(startTime))
        setTimerColor(getTimerColorCard(startTime, dur, extra))
      }
      update()
      const interval = setInterval(update, 1000)
      return () => clearInterval(interval)
    }
  }, [isServiceActive, order.serviceStartedAt, order.serviceDurationMin, order.serviceExtraMin])

  const cancelled = isCancelledOrder(order)

  if (isDelivery) {
    const dateLabel = formatCardDate(order.date)
    const serviceDate = formatServiceDate(order)

    return (
      <div className={`order-card delivery-card ${isGrouped ? 'delivery-grouped' : 'delivery-single'} ${cancelled ? 'card-cancelled' : ''}`} onClick={onClick} style={{ borderLeftColor: cancelled ? '#9E9E9E' : accentColor }}>
        <div className="delivery-card-header">
          <span className="delivery-card-title">Commande {order.id}</span>
          <div className="delivery-header-badges">
            {statusBadge && order.etatFacture && (
              <span className="delivery-status-badge" style={statusBadge}>{order.etatFacture}</span>
            )}
          </div>
        </div>

        <div className="delivery-card-info-row">
          <span className="delivery-card-date">{dateLabel}, {order.heure}</span>
          <span className="delivery-card-name">
            <span className="delivery-field-label">Nom:</span> {order.client}
          </span>
        </div>

        <div className="delivery-card-phone-row">
          <span className="delivery-card-phone">
            <span className="delivery-field-label">Numéro de téléphone:</span> {order.telephone}
          </span>
        </div>

        {order.emergency && !cancelled && (
          <div className="delivery-emergency-label">Right now : emergency</div>
        )}

        {serviceDate && (
          <div className="delivery-card-service-date">
            {renderServiceDate(order)}
          </div>
        )}

        {!cancelled && (
        <div className="delivery-card-meals-preview">
          <Utensils size={14} className="card-icon" />
          <span>{mealCount} article{mealCount > 1 ? 's' : ''}</span>
          {repas.length > 0 && (
            <span className="meal-preview"> — {repas[0].nom}{repas.length > 1 ? ` +${repas.length - 1}` : ''}</span>
          )}
        </div>
        )}

        {order.commentaire && (
          <div className="delivery-card-comment">
            <MessageCircle size={14} className="comment-icon" />
            <span className="comment-text">{order.commentaire}</span>
          </div>
        )}

        <div className="delivery-card-footer">
          <div className="delivery-card-footer-left">
            <span className="delivery-card-price">{order.prix} €</span>
          </div>
          {isGrouped && (
            <span className="delivery-grouped-tag">commande groupée</span>
          )}
        </div>

        <div className="order-card-bottom">
          <button
            className={`order-card-cta ${cta.outlined ? 'outlined' : 'filled'} ${cta.disabled ? 'cta-disabled' : ''}`}
            style={cta.outlined
              ? { borderColor: cta.color, color: cta.textColor }
              : { background: cta.color, color: cta.textColor }
            }
            onClick={(e) => { e.stopPropagation(); onClick() }}
            disabled={false}
          >
            <span>{cta.label}</span>
            {!cta.disabled && <ChevronRight size={16} />}
          </button>
        </div>
      </div>
    )
  }

  if (isReservation) {
    const isAttenteChoix = (order.etatFacture || '').toLowerCase().includes('attente du choix')
    const hasQrCode = !!order.qrCode
    const depositPerPerson = order.empreinteCB || 5
    const nbPersonnes = parseInt(order.nombrePersonnes) || 1
    const depositTotal = depositPerPerson * nbPersonnes
    const dateLabel = formatCardDate(order.date)
    const serviceDate = formatServiceDate(order)
    const hasRepas = order.repas && order.repas.length > 0
    const cardTitle = hasRepas ? `Commande ${order.id}` : `Réservation ${order.id}`

    return (
      <div className={`order-card reservation-card ${isGrouped ? 'reservation-grouped' : ''} ${cancelled ? 'card-cancelled' : ''}`} onClick={onClick} style={{ borderLeftColor: cancelled ? '#9E9E9E' : accentColor }}>
        <div className="reservation-card-header">
          <span className="reservation-card-title">{cardTitle}</span>
          {statusBadge && order.etatFacture && (
            <span className="reservation-status-badge" style={statusBadge}>{order.etatFacture}</span>
          )}
        </div>

        <div className="reservation-card-info">
          <div className="reservation-card-info-row">
            <span className="reservation-card-date">{dateLabel}, {order.heure}</span>
            <span className="reservation-card-name">
              <span className="reservation-field-label">Nom:</span> {order.client}
            </span>
          </div>

          <div className="reservation-card-phone-row">
            <span className="reservation-card-phone">
              <span className="reservation-field-label">Numéro de téléphone:</span> {order.telephone}
            </span>
          </div>
        </div>

        {serviceDate && (
          <div className="reservation-card-service-date">
            {renderServiceDate(order)}
          </div>
        )}

        <div className="reservation-card-footer">
          <div className="reservation-card-footer-left">
            {order.nombrePersonnes && (
              <span className="reservation-card-persons">{order.nombrePersonnes} convive{parseInt(order.nombrePersonnes) > 1 ? 's' : ''}</span>
            )}
            {order.tableNumber && (
              <span className="reservation-table-badge">Table {order.tableNumber}</span>
            )}
            {hasQrCode && (
              <span className="reservation-qr-badge">(QR code: à table Maintenant !!)</span>
            )}
            {isAttenteChoix ? (
              <span className="reservation-deposit-info">
                <CreditCard size={13} />
                Empreinte CB : {depositPerPerson}€/pers. ({depositTotal.toFixed(2)}€)
              </span>
            ) : (
              <span className="reservation-card-price">{order.prix} €</span>
            )}
          </div>
          {isGrouped && (
            <span className="reservation-grouped-tag">commande groupée</span>
          )}
        </div>

        {order.terrasse && (
          <div className="reservation-terrasse-badge">
            En terrasse si possible
          </div>
        )}

        {order.listeAttente && (
          <div className="liste-attente-badge">
            En liste d'attente ({order.listeAttentePosition}{order.listeAttentePosition === 1 ? 'er' : 'ème'} sur {order.listeAttenteTotale})
          </div>
        )}

        {isServiceActive && (
          <div className="card-service-timer" style={{ borderColor: timerColor }}>
            <Clock size={14} style={{ color: timerColor }} />
            <span className="card-timer-text" style={{ color: timerColor }}>{timerDisplay}</span>
            <span className="card-timer-label">en service</span>
          </div>
        )}

        <div className="order-card-bottom">
          <button
            className={`order-card-cta ${cta.outlined ? 'outlined' : 'filled'} ${cta.disabled ? 'cta-disabled' : ''}`}
            style={cta.outlined
              ? { borderColor: cta.color, color: cta.textColor }
              : { background: cta.color, color: cta.textColor }
            }
            onClick={(e) => { e.stopPropagation(); onClick() }}
            disabled={false}
          >
            <span>{cta.label}</span>
            {!cta.disabled && <ChevronRight size={16} />}
          </button>
        </div>
      </div>
    )
  }

  const isTakeaway = order.type.toLowerCase().includes('emporter')

  if (isTakeaway) {
    const dateLabel = formatCardDate(order.date)
    const serviceDate = formatServiceDate(order)
    const isSolidaire = order.repasSolidaire

    return (
      <div className={`order-card takeaway-card ${cancelled ? 'card-cancelled' : ''}`} onClick={onClick} style={{ borderLeftColor: cancelled ? '#9E9E9E' : accentColor }}>
        <div className="takeaway-card-header">
          <span className="takeaway-card-title">Commande {order.id}</span>
          <div className="takeaway-header-badges">
            {isSolidaire && (
              <span className="takeaway-solidaire-badge">Repas solidaire</span>
            )}
            {statusBadge && order.etatFacture && (
              <span className="takeaway-status-badge" style={statusBadge}>{order.etatFacture}</span>
            )}
          </div>
        </div>

        <div className="takeaway-card-info-row">
          <span className="takeaway-card-date">{dateLabel}, {order.heure}</span>
          <span className="takeaway-card-name">
            <span className="takeaway-field-label">Nom:</span> {order.client}
          </span>
        </div>

        <div className="takeaway-card-phone-row">
          <span className="takeaway-card-phone">
            <span className="takeaway-field-label">Numéro de téléphone:</span> {order.telephone}
          </span>
        </div>

        {order.emergency && !cancelled && (
          <div className="takeaway-emergency-label">Right now : emergency</div>
        )}

        {serviceDate && (
          <div className="takeaway-card-service-date">
            {renderServiceDate(order)}
          </div>
        )}

        {!cancelled && (
        <div className="takeaway-card-meals-preview">
          <Utensils size={14} className="card-icon" />
          <span>{mealCount} article{mealCount > 1 ? 's' : ''}</span>
          {repas.length > 0 && (
            <span className="meal-preview"> — {repas[0].nom}{repas.length > 1 ? ` +${repas.length - 1}` : ''}</span>
          )}
        </div>
        )}

        {order.commentaire && (
          <div className="takeaway-card-comment">
            <MessageCircle size={14} className="comment-icon" />
            <span className="comment-text">{order.commentaire}</span>
          </div>
        )}

        <div className="takeaway-card-footer">
          <span className="takeaway-card-price">{order.prix} €</span>
        </div>

        <div className="order-card-bottom">
          <button
            className={`order-card-cta ${cta.outlined ? 'outlined' : 'filled'} ${cta.disabled ? 'cta-disabled' : ''}`}
            style={cta.outlined
              ? { borderColor: cta.color, color: cta.textColor }
              : { background: cta.color, color: cta.textColor }
            }
            onClick={(e) => { e.stopPropagation(); onClick() }}
            disabled={false}
          >
            <span>{cta.label}</span>
            {!cta.disabled && <ChevronRight size={16} />}
          </button>
        </div>
      </div>
    )
  }

  return (
    <div className="order-card" onClick={onClick} style={{ borderLeftColor: accentColor }}>
      <div className="order-card-top">
        <div className="order-card-id-row">
          <span className="order-id-text">{order.id}</span>
          <span className={`order-type-badge ${getTypeBadgeClass(order.type)}`}>
            {getTypeIcon(order.type)}
            <span>{order.type}</span>
          </span>
        </div>
        <div className="order-card-price">{order.prix} €</div>
      </div>

      <div className="order-card-client">
        <User size={16} className="card-icon" />
        <span className="client-name">{order.client}</span>
      </div>

      <div className="order-card-meta">
        <div className="meta-item">
          <Clock size={14} className="card-icon" />
          <span>{order.heure}</span>
        </div>
        <div className="meta-item">
          <Phone size={14} className="card-icon" />
          <span>{order.telephone}</span>
        </div>
      </div>

      <div className="order-card-meals">
        <Utensils size={14} className="card-icon" />
        <span>{mealCount} article{mealCount > 1 ? 's' : ''}</span>
        {repas.length > 0 && (
          <span className="meal-preview"> — {repas[0].nom}{repas.length > 1 ? ` +${repas.length - 1}` : ''}</span>
        )}
      </div>

      {order.commentaire && (
        <div className="order-card-comment">
          <MessageCircle size={14} className="comment-icon" />
          <span className="comment-text">{order.commentaire}</span>
        </div>
      )}

      {statusBadge && order.etatFacture && (
        <div className="order-card-status-badge" style={statusBadge}>
          {order.etatFacture}
        </div>
      )}

      <div className="order-card-bottom">
        <button
          className={`order-card-cta ${cta.outlined ? 'outlined' : 'filled'} ${cta.disabled ? 'cta-disabled' : ''}`}
          style={cta.outlined
            ? { borderColor: cta.color, color: cta.textColor }
            : { background: cta.color, color: cta.textColor }
          }
          onClick={(e) => { e.stopPropagation(); onClick() }}
          disabled={false}
        >
          <span>{cta.label}</span>
          {!cta.disabled && <ChevronRight size={16} />}
        </button>
      </div>
    </div>
  )
}

export default OrderCard
