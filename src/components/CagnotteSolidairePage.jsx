import React from 'react'
import { Users, Heart, TrendingUp, ArrowRight } from 'lucide-react'
import './CagnotteSolidairePage.css'

const STATS = [
  { icon: Users, label: 'Bénéficiaires', value: '457', subtitle: 'Personnes aidées', gradient: 'linear-gradient(135deg, #7B1FA2, #9C27B0)' },
  { icon: Heart, label: 'Distribués', value: '4246', subtitle: 'Paniers au total', gradient: 'linear-gradient(135deg, #FFAF3B, #FF9239)' },
  { icon: TrendingUp, label: 'En cours', value: '35', subtitle: 'Commandes actives', gradient: 'linear-gradient(135deg, #43A047, #66BB6A)' },
]

const DONATIONS = [
  { name: 'Thomas', amount: '3', orderId: 'GE-2DFTX' },
  { name: 'Roméo', amount: '5', orderId: 'GE-2DFTX' },
  { name: 'Jean', amount: '5', orderId: 'GE-2DFTX' },
  { name: 'Etienne', amount: '5', orderId: 'GE-2DFTX' },
  { name: 'Ludovic', amount: '5', orderId: 'GE-2DFTX' },
  { name: 'Joseph', amount: '5', orderId: 'GE-2DFTX' },
  { name: 'Joseph', amount: '5', orderId: 'GE-2DFTX' },
  { name: 'Joseph', amount: '5', orderId: 'GE-2DFTX' },
  { name: 'Joseph', amount: '5', orderId: 'GE-2DFTX' },
  { name: 'Joseph', amount: '5', orderId: 'GE-2DFTX' },
]

function CagnotteSolidairePage() {
  return (
    <div className="cs-page">
      <div className="cs-stats-row">
        {STATS.map((stat, i) => {
          const Icon = stat.icon
          return (
            <div key={i} className="cs-stat-card" style={{ background: stat.gradient }}>
              <div className="cs-stat-icon-wrap">
                <Icon size={28} />
              </div>
              <div className="cs-stat-label">{stat.label}</div>
              <div className="cs-stat-value">{stat.value}</div>
              <div className="cs-stat-subtitle">{stat.subtitle}</div>
            </div>
          )
        })}
      </div>

      <div className="cs-main-content">
        <div className="cs-left-col">
          <h2 className="cs-section-title">Votre cagnotte solidaire</h2>
          <div className="cs-cagnotte-card">
            <div className="cs-cagnotte-amount">234,80 €</div>
            <div className="cs-cagnotte-subtitle">
              montant micro-dons alimentaire collecté via votre restaurant pour offrir des plats suspendus à des personnes en précarité
            </div>
          </div>
        </div>

        <div className="cs-right-col">
          <div className="cs-info-card">
            <p className="cs-info-text">
              Pour chaque commande passée chez vous, 10% du montant de la commission Giveats est reversée pour nourrir les précaires
            </p>
            <a href="#" className="cs-info-link">
              En savoir plus sur nos missions <ArrowRight size={16} />
            </a>
          </div>

          <div className="cs-info-card">
            <p className="cs-info-text">
              Vos invendus on de la valeur, nous les rachetons quotidiennement.
            </p>
            <button className="cs-btn-outline-orange">
              Vendez vos invendus sur Takeats
            </button>
          </div>
        </div>
      </div>

      <div className="cs-donations-section">
        <h2 className="cs-section-title">Historique des dons</h2>
        <div className="cs-donations-list">
          {DONATIONS.map((d, i) => (
            <div key={i} className="cs-donation-row">
              <span className="cs-donation-name">{d.name}</span>
              {' '}vient de faire un don alimentaire de{' '}
              <span className="cs-donation-amount">{d.amount}€</span>
              {' '}sur la commande{' '}
              <span className="cs-donation-id">{d.orderId}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}

export default CagnotteSolidairePage
