import React from 'react'
import {
  Store, UtensilsCrossed, Heart, PiggyBank, Info,
  Users, Database, HelpCircle
} from 'lucide-react'

const PAGE_CONFIG = {
  restaurant: {
    icon: Store,
    title: 'Restaurant',
    desc: 'Gérez les informations de votre restaurant, horaires d\'ouverture et paramètres généraux.',
  },
  menus: {
    icon: UtensilsCrossed,
    title: 'Menus',
    desc: 'Créez et gérez vos menus, plats, catégories et tarifs.',
  },
  aide_alimentaire: {
    icon: Heart,
    title: 'Programme d\'aide alimentaire',
    desc: 'Participez au programme d\'aide alimentaire et gérez vos contributions solidaires.',
  },
  cagnotte: {
    icon: PiggyBank,
    title: 'Cagnotte solidaire',
    desc: 'Suivez et gérez votre cagnotte solidaire pour soutenir les associations partenaires.',
  },
  mission: {
    icon: Info,
    title: 'La mission Giveats',
    desc: 'Découvrez la mission de Giveats et comment votre restaurant y contribue.',
  },
  comptes: {
    icon: Users,
    title: 'Comptes utilisateurs',
    desc: 'Gérez les comptes et les accès des membres de votre équipe.',
  },
  donnees: {
    icon: Database,
    title: 'Données clients',
    desc: 'Consultez et gérez les données de vos clients fidèles.',
  },
  aide: {
    icon: HelpCircle,
    title: 'Aide & support',
    desc: 'Consultez l\'aide en ligne, les tutoriels et contactez le support Giveats.',
  },
}

function PlaceholderPage({ page }) {
  const config = PAGE_CONFIG[page]
  if (!config) return null

  const Icon = config.icon

  return (
    <div style={{
      flex: 1,
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      justifyContent: 'center',
      padding: '40px 20px',
      gap: '16px',
      textAlign: 'center',
      color: '#666',
    }}>
      <div style={{
        width: 72,
        height: 72,
        borderRadius: 16,
        background: '#f0e6ff',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
      }}>
        <Icon size={32} color="#700CBF" />
      </div>
      <h1 style={{ fontSize: 22, fontWeight: 700, color: '#333', margin: 0 }}>
        {config.title}
      </h1>
      <p style={{ fontSize: 14, maxWidth: 400, lineHeight: 1.6, margin: 0 }}>
        {config.desc}
      </p>
      <div style={{
        marginTop: 12,
        padding: '10px 24px',
        background: '#f5f5f5',
        borderRadius: 8,
        fontSize: 13,
        color: '#999',
        fontWeight: 600,
      }}>
        Bientôt disponible
      </div>
    </div>
  )
}

export default PlaceholderPage
