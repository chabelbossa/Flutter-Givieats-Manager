import React, { useState } from 'react'
import './MissionGiveatsPage.css'

const KEY_FIGURES = [
  {
    id: 1,
    stat: '14 %',
    text: 'de la population française souffre d\'insécurité alimentaire',
    type: 'image',
    gradient: 'linear-gradient(135deg, rgba(255,152,0,0.85), rgba(245,124,0,0.85))',
  },
  {
    id: 2,
    stat: '7 fois',
    text: "c'est le nombre de fois que les familles en précarité sautent un repas par mois",
    type: 'gradient',
    gradient: 'linear-gradient(135deg, #7B1FA2, #9C27B0)',
  },
  {
    id: 3,
    stat: '8%',
    text: "de la population n'est pas en mesure de se payer des repas à forte valeur nutritionnelle",
    type: 'image',
    gradient: 'linear-gradient(135deg, rgba(67,160,71,0.85), rgba(102,187,106,0.85))',
  },
  {
    id: 4,
    stat: '12,60 €',
    text: "c'est le budget alimentaire quotidien des familles les plus précaires",
    type: 'gradient',
    gradient: 'linear-gradient(135deg, #FFAF3B, #FF9239)',
  },
]

const STATISTICS = [
  { id: 1, value: '2 013', label: 'Repas offerts ce mois', gradient: 'linear-gradient(135deg, #E91E63, #FF5252)' },
  { id: 2, value: '67', label: 'Associations aidées', gradient: 'linear-gradient(135deg, #7B1FA2, #9C27B0)' },
  { id: 3, value: '12 456', label: 'Bénéficiaires aidés', gradient: 'linear-gradient(135deg, #FF9800, #F57C00)' },
  { id: 4, value: '3 412', label: 'Repas offerts ce mois via plats suspendus', gradient: 'linear-gradient(135deg, #E91E63, #FF5252)' },
  { id: 5, value: '8 567', label: 'Commandes solidaires ce mois', gradient: 'linear-gradient(135deg, #7B1FA2, #9C27B0)' },
  { id: 6, value: '36', label: 'Restaurants partenaires', gradient: 'linear-gradient(135deg, #43A047, #66BB6A)' },
]

const ASSOCIATIONS = [
  { id: 1, name: 'Les restos du cœur', description: 'Distribution de repas gratuits aux personnes en situation de précarité alimentaire.', gradient: 'linear-gradient(135deg, #E91E63, #FF5252)' },
  { id: 2, name: 'OXFAM France', description: 'Lutte contre la pauvreté et les inégalités alimentaires dans le monde.', gradient: 'linear-gradient(135deg, #43A047, #66BB6A)' },
  { id: 3, name: 'Banque Alimentaire', description: 'Collecte et redistribution de denrées alimentaires aux associations partenaires.', gradient: 'linear-gradient(135deg, #FF9800, #F57C00)' },
  { id: 4, name: 'Secours Populaire', description: 'Aide alimentaire et accompagnement des familles en difficulté.', gradient: 'linear-gradient(135deg, #7B1FA2, #9C27B0)' },
  { id: 5, name: 'Action contre la Faim', description: 'Prévention et traitement de la malnutrition en France et à l\'international.', gradient: 'linear-gradient(135deg, #FFAF3B, #FF9239)' },
  { id: 6, name: 'Emmaüs Solidarité', description: 'Accueil, hébergement et aide alimentaire pour les plus démunis.', gradient: 'linear-gradient(135deg, #2196F3, #42A5F5)' },
]

const TABS = [
  { key: 'chiffres', label: 'Chiffres clés' },
  { key: 'statistiques', label: 'Statistiques' },
  { key: 'associations', label: 'Asso partenaires' },
]

function MissionGiveatsPage() {
  const [activeTab, setActiveTab] = useState('chiffres')

  const renderChiffres = () => (
    <div className="mg-chiffres">
      <div className="mg-cards-grid">
        {KEY_FIGURES.map(card => (
          <div key={card.id} className="mg-key-card" style={{ background: card.gradient }}>
            <div className="mg-key-card-content">
              <span className="mg-key-stat">{card.stat}</span>
              <p className="mg-key-text">{card.text}</p>
            </div>
          </div>
        ))}
      </div>
      <div className="mg-savoir-plus">
        <h3 className="mg-savoir-title">En savoir plus</h3>
        <p className="mg-savoir-text">
          Giveats s'engage à combattre l'insécurité alimentaire en France en connectant les restaurants partenaires
          avec les associations d'aide alimentaire. Chaque commande passée sur notre plateforme contribue à offrir
          des repas aux personnes en situation de précarité. Notre mission est de créer un écosystème solidaire
          où la restauration devient un levier d'action sociale, permettant à chacun d'accéder à une alimentation
          de qualité. Ensemble, nous pouvons faire la différence et garantir que personne ne soit laissé de côté.
        </p>
      </div>
    </div>
  )

  const renderStatistiques = () => (
    <div className="mg-statistiques">
      <div className="mg-stats-grid">
        {STATISTICS.map(stat => (
          <div key={stat.id} className="mg-stat-card" style={{ background: stat.gradient }}>
            <span className="mg-stat-value">{stat.value}</span>
            <p className="mg-stat-label">{stat.label}</p>
          </div>
        ))}
      </div>
    </div>
  )

  const renderAssociations = () => (
    <div className="mg-associations">
      <div className="mg-asso-grid">
        {ASSOCIATIONS.map(asso => (
          <div key={asso.id} className="mg-asso-card">
            <div className="mg-asso-image" style={{ background: asso.gradient }} />
            <div className="mg-asso-info">
              <h4 className="mg-asso-name">{asso.name}</h4>
              <p className="mg-asso-desc">{asso.description}</p>
            </div>
          </div>
        ))}
      </div>
    </div>
  )

  return (
    <div className="mg-page">
      <div className="mg-header">
        <h1 className="mg-title">La mission Giveats : combattre l'insécurité alimentaire</h1>
      </div>
      <div className="mg-tabs-bar">
        <div className="mg-tabs-scroll">
          {TABS.map(tab => (
            <button
              key={tab.key}
              className={`mg-tab ${activeTab === tab.key ? 'active' : ''}`}
              onClick={() => setActiveTab(tab.key)}
            >
              {tab.label}
            </button>
          ))}
        </div>
      </div>
      <div className="mg-content">
        {activeTab === 'chiffres' && renderChiffres()}
        {activeTab === 'statistiques' && renderStatistiques()}
        {activeTab === 'associations' && renderAssociations()}
      </div>
    </div>
  )
}

export default MissionGiveatsPage
