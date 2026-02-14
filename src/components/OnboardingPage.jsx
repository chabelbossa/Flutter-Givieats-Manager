import React, { useState } from 'react'
import { ArrowRight, ArrowLeft, Utensils, BarChart3, Users, Heart, Check, ChevronDown, Building2, MapPin, Phone, Mail, Clock } from 'lucide-react'
import './OnboardingPage.css'

const WELCOME_SLIDES = [
  {
    title: 'Bienvenue sur GiveEats restaurateur',
    subtitle: 'Votre outil de gestion tout-en-un',
    description: 'Gérez facilement vos commandes, réservations et menus depuis une seule interface intuitive.',
    icon: Utensils,
    color: '#700CBF',
  },
  {
    title: 'Servez vos clients en toute simplicité',
    subtitle: 'Commandes en temps réel',
    description: 'Recevez et gérez les commandes de livraison, à emporter et sur place en temps réel avec des notifications instantanées.',
    icon: Users,
    color: '#FF9239',
  },
  {
    title: 'Pas de changement d\'habitude, juste du digital',
    subtitle: 'Analyses et performances',
    description: 'Suivez vos performances avec des tableaux de bord détaillés et optimisez votre activité grâce aux données.',
    icon: BarChart3,
    color: '#700CBF',
  },
  {
    title: 'Profitez d\'une plateforme de livraison et de réservation complète',
    subtitle: 'Solidarité intégrée',
    description: 'Participez au programme d\'aide alimentaire et créez du lien avec votre communauté locale.',
    icon: Heart,
    color: '#FF9239',
  },
]

const INFO_STEPS = [
  { key: 'restaurant', label: 'Informations du restaurant' },
  { key: 'horaires', label: 'Horaires d\'ouverture' },
  { key: 'services', label: 'Services proposés' },
  { key: 'confirmation', label: 'Confirmation' },
]

function OnboardingPage({ onComplete }) {
  const [phase, setPhase] = useState('welcome')
  const [slideIndex, setSlideIndex] = useState(0)
  const [infoStep, setInfoStep] = useState(0)
  const [restaurantInfo, setRestaurantInfo] = useState({
    nom: '',
    adresse: '',
    ville: '',
    codePostal: '',
    telephone: '',
    email: '',
    categorie: 'Cuisine française',
    capacite: '',
    description: '',
  })
  const [services, setServices] = useState({
    reservation: true,
    emporter: true,
    livraison: false,
  })
  const [horaires, setHoraires] = useState({
    lundi: { ouvert: true, debut: '11:00', fin: '22:00' },
    mardi: { ouvert: true, debut: '11:00', fin: '22:00' },
    mercredi: { ouvert: true, debut: '11:00', fin: '22:00' },
    jeudi: { ouvert: true, debut: '11:00', fin: '22:00' },
    vendredi: { ouvert: true, debut: '11:00', fin: '22:00' },
    samedi: { ouvert: true, debut: '11:00', fin: '23:00' },
    dimanche: { ouvert: false, debut: '11:00', fin: '22:00' },
  })

  const handleNext = () => {
    if (phase === 'welcome') {
      if (slideIndex < WELCOME_SLIDES.length - 1) {
        setSlideIndex(slideIndex + 1)
      } else {
        setPhase('info')
      }
    } else if (phase === 'info') {
      if (infoStep < INFO_STEPS.length - 1) {
        setInfoStep(infoStep + 1)
      } else {
        onComplete()
      }
    }
  }

  const handleBack = () => {
    if (phase === 'welcome' && slideIndex > 0) {
      setSlideIndex(slideIndex - 1)
    } else if (phase === 'info' && infoStep > 0) {
      setInfoStep(infoStep - 1)
    } else if (phase === 'info' && infoStep === 0) {
      setPhase('welcome')
      setSlideIndex(WELCOME_SLIDES.length - 1)
    }
  }

  const handleSkip = () => {
    onComplete()
  }

  const renderWelcomeSlide = () => {
    const slide = WELCOME_SLIDES[slideIndex]
    const Icon = slide.icon
    return (
      <div className="onb-welcome-slide">
        <div className="onb-slide-icon-wrap" style={{ background: `linear-gradient(135deg, ${slide.color}22, ${slide.color}11)` }}>
          <div className="onb-slide-icon" style={{ background: slide.color }}>
            <Icon size={32} color="white" />
          </div>
        </div>
        <h2 className="onb-slide-title">{slide.title}</h2>
        <p className="onb-slide-subtitle">{slide.subtitle}</p>
        <p className="onb-slide-desc">{slide.description}</p>

        <div className="onb-dots">
          {WELCOME_SLIDES.map((_, i) => (
            <div
              key={i}
              className={`onb-dot ${i === slideIndex ? 'active' : ''}`}
              onClick={() => setSlideIndex(i)}
              style={i === slideIndex ? { background: slide.color } : {}}
            />
          ))}
        </div>
      </div>
    )
  }

  const renderRestaurantInfo = () => (
    <div className="onb-info-form">
      <h3 className="onb-info-title">Informations de votre restaurant</h3>
      <p className="onb-info-desc">Ces informations seront visibles par vos clients.</p>

      <div className="onb-form-row-2">
        <div className="onb-field">
          <label>Nom du restaurant <span className="onb-req">*</span></label>
          <div className="onb-input-wrap">
            <Building2 size={16} className="onb-input-icon" />
            <input className="onb-input" placeholder="Mon Restaurant" value={restaurantInfo.nom} onChange={e => setRestaurantInfo(p => ({ ...p, nom: e.target.value }))} />
          </div>
        </div>
        <div className="onb-field">
          <label>Catégorie</label>
          <div className="onb-select-wrap">
            <select className="onb-select" value={restaurantInfo.categorie} onChange={e => setRestaurantInfo(p => ({ ...p, categorie: e.target.value }))}>
              <option>Cuisine française</option>
              <option>Cuisine italienne</option>
              <option>Cuisine japonaise</option>
              <option>Cuisine chinoise</option>
              <option>Cuisine mexicaine</option>
              <option>Fast-food</option>
              <option>Gastronomique</option>
              <option>Autre</option>
            </select>
            <ChevronDown size={14} className="onb-select-icon" />
          </div>
        </div>
      </div>

      <div className="onb-field">
        <label>Adresse <span className="onb-req">*</span></label>
        <div className="onb-input-wrap">
          <MapPin size={16} className="onb-input-icon" />
          <input className="onb-input" placeholder="123 rue du Restaurant" value={restaurantInfo.adresse} onChange={e => setRestaurantInfo(p => ({ ...p, adresse: e.target.value }))} />
        </div>
      </div>

      <div className="onb-form-row-2">
        <div className="onb-field">
          <label>Ville <span className="onb-req">*</span></label>
          <input className="onb-input onb-input-plain" placeholder="Paris" value={restaurantInfo.ville} onChange={e => setRestaurantInfo(p => ({ ...p, ville: e.target.value }))} />
        </div>
        <div className="onb-field">
          <label>Code postal</label>
          <input className="onb-input onb-input-plain" placeholder="75001" value={restaurantInfo.codePostal} onChange={e => setRestaurantInfo(p => ({ ...p, codePostal: e.target.value }))} />
        </div>
      </div>

      <div className="onb-form-row-2">
        <div className="onb-field">
          <label>Téléphone <span className="onb-req">*</span></label>
          <div className="onb-input-wrap">
            <Phone size={16} className="onb-input-icon" />
            <input className="onb-input" type="tel" placeholder="+33 1 00 00 00 00" value={restaurantInfo.telephone} onChange={e => setRestaurantInfo(p => ({ ...p, telephone: e.target.value }))} />
          </div>
        </div>
        <div className="onb-field">
          <label>Email</label>
          <div className="onb-input-wrap">
            <Mail size={16} className="onb-input-icon" />
            <input className="onb-input" type="email" placeholder="contact@restaurant.com" value={restaurantInfo.email} onChange={e => setRestaurantInfo(p => ({ ...p, email: e.target.value }))} />
          </div>
        </div>
      </div>

      <div className="onb-field">
        <label>Description courte</label>
        <textarea className="onb-textarea" placeholder="Décrivez votre restaurant en quelques mots..." value={restaurantInfo.description} onChange={e => setRestaurantInfo(p => ({ ...p, description: e.target.value }))} rows={3} />
      </div>
    </div>
  )

  const renderHoraires = () => {
    const DAYS = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche']
    const DAY_LABELS = { lundi: 'Lundi', mardi: 'Mardi', mercredi: 'Mercredi', jeudi: 'Jeudi', vendredi: 'Vendredi', samedi: 'Samedi', dimanche: 'Dimanche' }
    const TIMES = []
    for (let h = 0; h < 24; h++) {
      for (let m = 0; m < 60; m += 30) {
        TIMES.push(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`)
      }
    }

    return (
      <div className="onb-info-form">
        <h3 className="onb-info-title">Horaires d'ouverture</h3>
        <p className="onb-info-desc">Définissez vos horaires d'ouverture hebdomadaires.</p>

        <div className="onb-horaires-list">
          {DAYS.map(day => (
            <div key={day} className={`onb-horaire-row ${!horaires[day].ouvert ? 'closed' : ''}`}>
              <div className="onb-horaire-toggle" onClick={() => setHoraires(p => ({ ...p, [day]: { ...p[day], ouvert: !p[day].ouvert } }))}>
                <div className={`onb-toggle ${horaires[day].ouvert ? 'active' : ''}`}>
                  <div className="onb-toggle-thumb" />
                </div>
              </div>
              <span className="onb-horaire-day">{DAY_LABELS[day]}</span>
              {horaires[day].ouvert ? (
                <div className="onb-horaire-times">
                  <select className="onb-time-select" value={horaires[day].debut} onChange={e => setHoraires(p => ({ ...p, [day]: { ...p[day], debut: e.target.value } }))}>
                    {TIMES.map(t => <option key={t} value={t}>{t}</option>)}
                  </select>
                  <span className="onb-time-sep">—</span>
                  <select className="onb-time-select" value={horaires[day].fin} onChange={e => setHoraires(p => ({ ...p, [day]: { ...p[day], fin: e.target.value } }))}>
                    {TIMES.map(t => <option key={t} value={t}>{t}</option>)}
                  </select>
                </div>
              ) : (
                <span className="onb-horaire-closed-badge">Fermé</span>
              )}
            </div>
          ))}
        </div>
      </div>
    )
  }

  const renderServices = () => (
    <div className="onb-info-form">
      <h3 className="onb-info-title">Services proposés</h3>
      <p className="onb-info-desc">Sélectionnez les modes de commande que vous souhaitez activer.</p>

      <div className="onb-services-list">
        {[
          { key: 'reservation', label: 'Réservation de table', desc: 'Commande à table QR code + réservation de table', icon: Utensils },
          { key: 'emporter', label: 'À emporter', desc: 'Vos clients viennent chercher leur commande', icon: Building2 },
          { key: 'livraison', label: 'Livraison', desc: 'Livraison de la commande via nos coursiers', icon: MapPin },
        ].map(s => {
          const Icon = s.icon
          return (
            <div
              key={s.key}
              className={`onb-service-card ${services[s.key] ? 'active' : ''}`}
              onClick={() => setServices(p => ({ ...p, [s.key]: !p[s.key] }))}
            >
              <div className="onb-service-icon" style={{ background: services[s.key] ? 'linear-gradient(135deg, #FFAF3B, #FF9239)' : '#f0f0f0' }}>
                <Icon size={20} color={services[s.key] ? 'white' : '#999'} />
              </div>
              <div className="onb-service-text">
                <strong>{s.label}</strong>
                <p>{s.desc}</p>
              </div>
              <div className={`onb-service-check ${services[s.key] ? 'active' : ''}`}>
                {services[s.key] && <Check size={14} />}
              </div>
            </div>
          )
        })}
      </div>
    </div>
  )

  const renderConfirmation = () => (
    <div className="onb-info-form">
      <h3 className="onb-info-title">Tout est prêt !</h3>
      <p className="onb-info-desc">Votre restaurant est configuré. Vous pouvez modifier ces informations à tout moment depuis les paramètres.</p>

      <div className="onb-summary">
        <div className="onb-summary-section">
          <h4><Building2 size={16} /> Restaurant</h4>
          <p>{restaurantInfo.nom || 'Non renseigné'} — {restaurantInfo.categorie}</p>
          <p>{restaurantInfo.adresse ? `${restaurantInfo.adresse}, ${restaurantInfo.ville}` : 'Adresse non renseignée'}</p>
        </div>

        <div className="onb-summary-section">
          <h4><Clock size={16} /> Horaires</h4>
          <p>{Object.entries(horaires).filter(([, v]) => v.ouvert).length} jours d'ouverture par semaine</p>
        </div>

        <div className="onb-summary-section">
          <h4><Utensils size={16} /> Services</h4>
          <div className="onb-summary-tags">
            {services.reservation && <span className="onb-summary-tag">Réservation</span>}
            {services.emporter && <span className="onb-summary-tag">À emporter</span>}
            {services.livraison && <span className="onb-summary-tag">Livraison</span>}
          </div>
        </div>
      </div>

      <div className="onb-confetti-text">
        Votre espace restaurateur est prêt à être utilisé !
      </div>
    </div>
  )

  const isWelcome = phase === 'welcome'
  const totalSteps = isWelcome ? WELCOME_SLIDES.length : INFO_STEPS.length
  const currentStep = isWelcome ? slideIndex : infoStep

  return (
    <div className="onb-page">
      <div className="onb-bg">
        <img src="/images/auth-bg.jpg" alt="" />
        <div className="onb-bg-overlay" />
      </div>

      <div className="onb-container">
        <div className="onb-header">
          <div className="onb-logo">
            <div className="onb-logo-icon"><Utensils size={20} color="white" /></div>
            <span className="onb-logo-text">give<span>eats</span></span>
          </div>
          <button className="onb-skip-btn" onClick={handleSkip}>
            Passer →
          </button>
        </div>

        {phase === 'info' && (
          <div className="onb-stepper">
            {INFO_STEPS.map((step, i) => (
              <div key={step.key} className={`onb-step ${i <= infoStep ? 'active' : ''} ${i === infoStep ? 'current' : ''}`}>
                <div className="onb-step-dot">{i < infoStep ? <Check size={12} /> : i + 1}</div>
                <span className="onb-step-label">{step.label}</span>
              </div>
            ))}
          </div>
        )}

        <div className="onb-card">
          {isWelcome && renderWelcomeSlide()}
          {phase === 'info' && infoStep === 0 && renderRestaurantInfo()}
          {phase === 'info' && infoStep === 1 && renderHoraires()}
          {phase === 'info' && infoStep === 2 && renderServices()}
          {phase === 'info' && infoStep === 3 && renderConfirmation()}
        </div>

        <div className="onb-footer">
          {(currentStep > 0 || phase === 'info') && (
            <button className="onb-btn onb-btn-back" onClick={handleBack}>
              <ArrowLeft size={18} /> Retour
            </button>
          )}
          <div style={{ flex: 1 }} />
          <button className="onb-btn onb-btn-next" onClick={handleNext}>
            {phase === 'info' && infoStep === INFO_STEPS.length - 1
              ? <><Check size={18} /> Commencer</>
              : <><span>Suivant</span> <ArrowRight size={18} /></>
            }
          </button>
        </div>
      </div>
    </div>
  )
}

export default OnboardingPage
