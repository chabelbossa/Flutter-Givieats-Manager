import React, { useState } from 'react'
import { Search, ChevronDown, ChevronUp, Send, Check } from 'lucide-react'
import './AideSupportPage.css'

const CATEGORIES = [
  { key: 'all', label: 'Toutes les questions' },
  { key: 'commandes', label: 'Commandes' },
  { key: 'reservations', label: 'Réservations' },
  { key: 'menus', label: 'Menus' },
  { key: 'paiements', label: 'Paiements' },
  { key: 'promotions', label: 'Promotions' },
  { key: 'technique', label: 'Technique' },
]

const FAQ_DATA = [
  {
    id: 1, category: 'commandes',
    question: 'Comment gérer une commande groupée avec plusieurs convives, par bon ?',
    answer: 'Pour gérer une commande groupée, accédez à la section Commandes et sélectionnez "Nouvelle commande groupée". Vous pourrez ajouter plusieurs convives et attribuer des bons individuels à chacun. Chaque convive peut personnaliser sa commande tout en restant lié à la commande principale.'
  },
  {
    id: 2, category: 'commandes',
    question: 'Quelle est la différence entre commandes GIVEATS polis et GIVEATS prix ?',
    answer: 'Les commandes GIVEATS polis correspondent aux commandes passées via le programme de fidélité avec des points accumulés, tandis que les commandes GIVEATS prix sont des commandes classiques payées au tarif standard. Les deux types de commandes sont gérés de manière similaire dans votre tableau de bord.'
  },
  {
    id: 3, category: 'commandes',
    question: 'Comment fonctionnent les sous-status de commande ?',
    answer: 'Les sous-status permettent de suivre précisément l\'avancement d\'une commande : en attente de validation, en préparation, prête pour service, en livraison, livrée. Vous pouvez configurer des notifications automatiques pour chaque changement de sous-status depuis les paramètres.'
  },
  {
    id: 4, category: 'commandes',
    question: 'Comment gérer les remboursements et annulations de commandes ?',
    answer: 'Pour rembourser ou annuler une commande, ouvrez la commande concernée et cliquez sur "Actions". Sélectionnez "Rembourser" pour un remboursement partiel ou total, ou "Annuler" pour annuler la commande. Le remboursement sera traité sous 3 à 5 jours ouvrés selon le moyen de paiement utilisé.'
  },
  {
    id: 5, category: 'reservations',
    question: 'Comment fonctionne la passerelle entre commandes et plan de table ?',
    answer: 'La passerelle lie automatiquement les commandes aux tables assignées dans votre plan de salle. Lorsqu\'un client réserve en ligne, sa commande est associée à la table attribuée. Vous pouvez visualiser les commandes directement depuis le plan de table et inversement.'
  },
  {
    id: 6, category: 'reservations',
    question: 'Peut-on déplacer une réservation d\'une table à une autre ?',
    answer: 'Oui, vous pouvez déplacer une réservation en accédant au plan de table, puis en faisant glisser la réservation vers la table souhaitée. Vous pouvez également modifier la table depuis la fiche de réservation en cliquant sur "Modifier la table".'
  },
  {
    id: 7, category: 'reservations',
    question: 'Comment gérer plusieurs créneaux dans mon restaurant (livraison, salle, autre créneau) ?',
    answer: 'Rendez-vous dans Restaurant > Horaires pour configurer vos différents créneaux. Vous pouvez définir des plages horaires distinctes pour la salle, la livraison et l\'emporter. Chaque créneau peut avoir ses propres horaires d\'ouverture et de fermeture par jour de la semaine.'
  },
  {
    id: 8, category: 'menus',
    question: 'Comment créer vos offres promotionnelles CRM ?',
    answer: 'Accédez à la section Offres promotionnelles et cliquez sur "Créer une offre". Définissez le type de promotion (pourcentage, montant fixe, offre spéciale), les conditions d\'application, la durée de validité et les produits concernés. Vous pouvez cibler des segments de clients spécifiques.'
  },
  {
    id: 9, category: 'menus',
    question: 'Comment ajouter un supplément ou un extra à un plat ?',
    answer: 'Dans la section Menus, sélectionnez le plat concerné et cliquez sur "Modifier". Dans l\'onglet "Suppléments", ajoutez vos extras avec leur nom, description et prix. Vous pouvez définir si le supplément est obligatoire ou optionnel, et limiter le nombre de sélections possibles.'
  },
  {
    id: 10, category: 'menus',
    question: 'Comment gérer les catégories et le classement des plats ?',
    answer: 'Dans la section Menus, utilisez l\'onglet "Catégories" pour créer, modifier ou supprimer des catégories. Vous pouvez réorganiser l\'ordre des catégories et des plats par glisser-déposer. Les modifications sont reflétées en temps réel sur votre menu en ligne.'
  },
  {
    id: 11, category: 'paiements',
    question: 'Les clients sont-ils payés par un programme client ou en propre monnaie, comment ça fonctionne ?',
    answer: 'Les paiements peuvent être effectués de deux manières : via le programme de fidélité GIVEATS (points convertis en réductions) ou en monnaie classique (carte bancaire, espèces, tickets restaurant). Les deux modes peuvent être combinés sur une même commande.'
  },
  {
    id: 12, category: 'paiements',
    question: 'Quels moyens de paiement sont acceptés ?',
    answer: 'Nous acceptons les cartes bancaires (Visa, Mastercard, American Express), les espèces, les tickets restaurant (Swile, Sodexo, Edenred, Pass restaurant, Bimpli, Up déjeuner), Apple Pay, Google Pay et les paiements via le programme GIVEATS.'
  },
  {
    id: 13, category: 'promotions',
    question: 'Comment configurer une promotion limitée dans le temps ?',
    answer: 'Dans Offres promotionnelles, créez une nouvelle offre et définissez une date de début et de fin. Vous pouvez également limiter la promotion à certains jours de la semaine ou certaines heures de la journée. La promotion sera automatiquement activée et désactivée selon vos paramètres.'
  },
  {
    id: 14, category: 'promotions',
    question: 'Comment suivre les performances de mes promotions ?',
    answer: 'Le tableau de bord des promotions affiche les statistiques clés : nombre d\'utilisations, chiffre d\'affaires généré, taux de conversion et comparaison avec les périodes sans promotion. Vous pouvez exporter ces données en CSV pour une analyse approfondie.'
  },
  {
    id: 15, category: 'technique',
    question: 'Comment fonctionne le système de notifications ?',
    answer: 'Le système de notifications vous alerte en temps réel pour les nouvelles commandes, les réservations, les annulations et les messages clients. Vous pouvez configurer les types de notifications (son, push, email) et leur fréquence dans les paramètres de votre compte.'
  },
  {
    id: 16, category: 'technique',
    question: "L'application est-elle compatible tablette, par téléphone ?",
    answer: "Oui, l'application est entièrement responsive et compatible avec tous les appareils : ordinateurs, tablettes et smartphones. L'interface s'adapte automatiquement à la taille de l'écran pour offrir une expérience optimale sur chaque appareil."
  },
  {
    id: 17, category: 'technique',
    question: "Peut configurer l'envoi de reçu/ticket automatique ?",
    answer: "Oui, rendez-vous dans les paramètres de votre restaurant, section \"Commandes\". Activez l'option \"Envoi automatique de reçu\" et configurez le format souhaité (PDF, email). Vous pouvez personnaliser le modèle de reçu avec votre logo et vos informations légales."
  },
]

function AideSupportPage() {
  const [searchQuery, setSearchQuery] = useState('')
  const [activeCategory, setActiveCategory] = useState('all')
  const [expandedIds, setExpandedIds] = useState([])
  const [contactForm, setContactForm] = useState({ objet: '', email: '', message: '' })
  const [showToast, setShowToast] = useState(false)

  const filteredFAQ = FAQ_DATA.filter(item => {
    const matchCategory = activeCategory === 'all' || item.category === activeCategory
    const q = searchQuery.toLowerCase()
    const matchSearch = !q || item.question.toLowerCase().includes(q) || item.answer.toLowerCase().includes(q)
    return matchCategory && matchSearch
  })

  const toggleExpand = (id) => {
    setExpandedIds(prev =>
      prev.includes(id) ? prev.filter(i => i !== id) : [...prev, id]
    )
  }

  const handleContactSubmit = (e) => {
    e.preventDefault()
    if (!contactForm.objet || !contactForm.email || !contactForm.message) return
    setShowToast(true)
    setContactForm({ objet: '', email: '', message: '' })
    setTimeout(() => setShowToast(false), 3000)
  }

  const activeCategoryLabel = CATEGORIES.find(c => c.key === activeCategory)?.label || ''

  return (
    <div className="as-page">
      <div className="as-header">
        <div className="as-header-top">
          <h1 className="as-header-title">FAQ</h1>
          <span className="as-guide-link">Guide</span>
        </div>
        <div className="as-search-box">
          <Search size={18} className="as-search-icon" />
          <input
            type="text"
            className="as-search-input"
            placeholder="Rechercher par mots clés votre question"
            value={searchQuery}
            onChange={e => setSearchQuery(e.target.value)}
          />
        </div>
      </div>

      <div className="as-categories-bar">
        {CATEGORIES.map(cat => (
          <button
            key={cat.key}
            className={`as-category-pill ${activeCategory === cat.key ? 'active' : ''}`}
            onClick={() => setActiveCategory(cat.key)}
          >
            {cat.label}
          </button>
        ))}
      </div>

      <div className="as-results-bar">
        <span className="as-results-count">{filteredFAQ.length} résultat(s)</span>
        <span className="as-breadcrumb">Catégorie : {activeCategoryLabel}</span>
      </div>

      <div className="as-content">
        <div className="as-faq-section">
          <div className="as-faq-list">
            {filteredFAQ.map(item => {
              const isExpanded = expandedIds.includes(item.id)
              return (
                <div key={item.id} className={`as-faq-item ${isExpanded ? 'expanded' : ''}`}>
                  <button className="as-faq-question" onClick={() => toggleExpand(item.id)}>
                    <span className="as-faq-question-text">{item.question}</span>
                    {isExpanded ? <ChevronUp size={20} /> : <ChevronDown size={20} />}
                  </button>
                  {isExpanded && (
                    <div className="as-faq-answer">
                      <p>{item.answer}</p>
                    </div>
                  )}
                </div>
              )
            })}
            {filteredFAQ.length === 0 && (
              <div className="as-no-results">
                <p>Aucun résultat trouvé pour votre recherche.</p>
              </div>
            )}
          </div>
        </div>

        <div className="as-sidebar">
          <div className="as-contact-card">
            <h2 className="as-contact-title">Contacter l'assistance</h2>
            <p className="as-contact-desc">
              Vous n'avez pas trouvé de réponse à votre question ? Notre équipe est disponible pour vous aider.
            </p>
            <form className="as-contact-form" onSubmit={handleContactSubmit}>
              <div className="as-form-group">
                <label className="as-form-label">Objet</label>
                <input
                  type="text"
                  className="as-form-input"
                  placeholder="Sujet de votre demande"
                  value={contactForm.objet}
                  onChange={e => setContactForm(prev => ({ ...prev, objet: e.target.value }))}
                />
              </div>
              <div className="as-form-group">
                <label className="as-form-label">Email</label>
                <input
                  type="email"
                  className="as-form-input"
                  placeholder="votre@email.com"
                  value={contactForm.email}
                  onChange={e => setContactForm(prev => ({ ...prev, email: e.target.value }))}
                />
              </div>
              <div className="as-form-group">
                <label className="as-form-label">Message</label>
                <textarea
                  className="as-form-textarea"
                  placeholder="Décrivez votre problème ou votre question..."
                  rows={5}
                  value={contactForm.message}
                  onChange={e => setContactForm(prev => ({ ...prev, message: e.target.value }))}
                />
              </div>
              <button type="submit" className="as-submit-btn">
                <Send size={16} />
                Envoyer votre demande
              </button>
            </form>
          </div>
        </div>
      </div>

      {showToast && (
        <div className="as-toast">
          <Check size={18} />
          <span>Votre demande a été envoyée avec succès !</span>
        </div>
      )}
    </div>
  )
}

export default AideSupportPage
