import React, { useState, useEffect, useCallback } from 'react'
import { Plus, Edit2, Trash2, Tag, ChevronLeft } from 'lucide-react'
import OfferModal from './OfferModal'
import OfferCard from './OfferCard'
import * as promoApi from '../services/promotionsService'
import './OffresPromotionnellesPage.css'

const LOYALTY_RULES = [
  { discount: '-15%', desc: 'Pendant 10 jours', condition: 'après 3 commandes passées durant 30 jours' },
  { discount: '-20%', desc: 'Pendant 15 jours', condition: 'après 7 commandes passées durant 30 jours' },
  { discount: '-5%', desc: '', condition: 'sur les commandes groupées dépassant 100€' },
  { discount: '-7%', desc: '', condition: 'sur les commandes groupées dépassant 150€' },
  { discount: '-10%', desc: '', condition: 'sur les commandes groupées dépassant 200€' },
]

function OffresPromotionnellesPage() {
  const [loyaltyEnabled, setLoyaltyEnabled] = useState(false)
  const [loyaltyDate, setLoyaltyDate] = useState(null)
  const [promotions, setPromotions] = useState([])
  const [loading, setLoading] = useState(true)
  const [showModal, setShowModal] = useState(false)
  const [editingPromo, setEditingPromo] = useState(null)
  const [deleteConfirm, setDeleteConfirm] = useState(null)

  const loadData = useCallback(async () => {
    setLoading(true)
    try {
      const [loyaltyRes, promosRes] = await Promise.all([
        promoApi.fetchLoyaltyProgram(),
        promoApi.fetchPromotions(),
      ])

      if (loyaltyRes.ok && loyaltyRes.data) {
        const ld = loyaltyRes.data
        setLoyaltyEnabled(ld.actif ?? ld.adherent ?? false)
        setLoyaltyDate(ld.dateAdhesion || ld.date_adhesion || null)
      }

      if (promosRes.ok && promosRes.data) {
        const list = Array.isArray(promosRes.data) ? promosRes.data
          : promosRes.data['hydra:member'] || promosRes.data.member || []
        setPromotions(list.map(promoApi.mapApiPromotion))
      }
    } catch (err) {
      console.error('[Promotions] Load error:', err)
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => { loadData() }, [loadData])

  const handleToggleLoyalty = async () => {
    const newVal = !loyaltyEnabled
    setLoyaltyEnabled(newVal)
    try {
      await promoApi.updateLoyaltyProgram({ actif: newVal })
    } catch (err) {
      console.error('[Loyalty] Toggle error:', err)
      setLoyaltyEnabled(!newVal)
    }
  }

  const handleSavePromo = async (promoData) => {
    try {
      const payload = promoApi.buildApiPromotion(promoData)
      if (promoData.apiId) {
        const res = await promoApi.updatePromotion(promoData.apiId, payload)
        if (res.ok) {
          setPromotions(prev => prev.map(p =>
            p.apiId === promoData.apiId ? { ...p, ...promoData } : p
          ))
        }
      } else {
        const res = await promoApi.createPromotion(payload)
        if (res.ok && res.data) {
          const mapped = promoApi.mapApiPromotion(res.data)
          setPromotions(prev => [...prev, mapped])
        } else {
          const localPromo = {
            ...promoData,
            id: `local_${Date.now()}`,
            apiId: null,
            _source: 'local',
          }
          setPromotions(prev => [...prev, localPromo])
        }
      }
      setShowModal(false)
      setEditingPromo(null)
    } catch (err) {
      console.error('[Promotion] Save error:', err)
    }
  }

  const handleRequestDelete = (promo) => {
    setDeleteConfirm(promo.id)
  }

  const handleConfirmDelete = async () => {
    const promo = promotions.find(p => p.id === deleteConfirm)
    if (!promo) { setDeleteConfirm(null); return }
    try {
      if (promo.apiId) {
        await promoApi.deletePromotion(promo.apiId)
      }
      setPromotions(prev => prev.filter(p => p.id !== promo.id))
    } catch (err) {
      console.error('[Promotion] Delete error:', err)
    }
    setDeleteConfirm(null)
  }

  const handleEditPromo = (promo) => {
    setEditingPromo(promo)
    setShowModal(true)
  }

  return (
    <div className="offres-page">
      <div className="offres-page-scroll">
        <div className="offres-header">
          <Tag size={24} />
          <h1>Offres promotionnelles</h1>
        </div>

        <section className="loyalty-section">
          <div className="loyalty-grid">
            <div className="loyalty-card">
              <h2>Programme de fidélité automatique Giveats</h2>
              <div className="loyalty-card-inner">
                <p className="loyalty-desc">
                  Mon restaurant adhère au programme de fidélité Giveats
                </p>
                <p className="loyalty-sub-desc">
                  En adhérant au programme de fidélité, vous vous engagez pour un minimum de 3 mois d'adhésion.
                </p>
                <div className="loyalty-toggle-row">
                  <span className={`loyalty-toggle-label ${loyaltyEnabled ? 'active' : ''}`}>Oui</span>
                  <button
                    className={`loyalty-toggle ${loyaltyEnabled ? 'on' : 'off'}`}
                    onClick={handleToggleLoyalty}
                  >
                    <span className="loyalty-toggle-thumb" />
                  </button>
                  <span className={`loyalty-toggle-label ${!loyaltyEnabled ? 'active' : ''}`}>Non</span>
                </div>
                {loyaltyDate && (
                  <p className="loyalty-date">date d'adhésion : {loyaltyDate}</p>
                )}
              </div>
            </div>

            <div className="loyalty-info">
              <p className="loyalty-info-title">
                Récompensez automatiquement vos clients les plus fidèles avec des réductions exclusives !
              </p>
              <p className="loyalty-info-desc">
                À la manière d'une carte de fidélité papier, le programme de fidélité Giveats permet d'offrir une réduction à vos clients réguliers :
              </p>
              <ul className="loyalty-rules">
                {LOYALTY_RULES.map((rule, i) => (
                  <li key={i}>
                    <span className="rule-discount">{rule.discount}</span>
                    {rule.desc && <span> {rule.desc} </span>}
                    <strong>{rule.condition}</strong>
                  </li>
                ))}
              </ul>
            </div>
          </div>
        </section>

        <section className="custom-promos-section">
          <h2>Offres promotionnelles personnalisées</h2>

          {loading ? (
            <div className="promos-loading">
              <div className="spinner" />
              <span>Chargement des offres...</span>
            </div>
          ) : promotions.length === 0 ? (
            <div className="promos-empty">
              <p className="promos-empty-text">
                Vous n'avez créé aucune promo<br />pour le moment
              </p>
            </div>
          ) : (
            <div className="promos-grid">
              {promotions.map(promo => (
                <OfferCard
                  key={promo.id}
                  offer={promo}
                  onEdit={() => handleEditPromo(promo)}
                  onDelete={() => handleRequestDelete(promo)}
                  confirmDelete={deleteConfirm === promo.id}
                />
              ))}
            </div>
          )}

          <div className="promos-add-row">
            <button
              className="promos-add-btn"
              onClick={() => { setEditingPromo(null); setShowModal(true) }}
            >
              <Plus size={20} />
              <span>Ajouter une offre</span>
            </button>
          </div>
        </section>
      </div>

      {showModal && (
        <OfferModal
          offer={editingPromo}
          onSave={handleSavePromo}
          onClose={() => { setShowModal(false); setEditingPromo(null) }}
        />
      )}

      {deleteConfirm && (
        <div className="delete-confirm-overlay" onClick={() => setDeleteConfirm(null)}>
          <div className="delete-confirm-popup" onClick={e => e.stopPropagation()}>
            <Tag size={28} color="#700CBF" />
            <h3>Supprimer une offre</h3>
            <p>Voulez-vous vraiment supprimer cette offre promotionnelle ? Cette action est irréversible.</p>
            <div className="delete-confirm-actions">
              <button className="btn-cancel" onClick={() => setDeleteConfirm(null)}>Annuler</button>
              <button className="btn-delete" onClick={handleConfirmDelete}>Supprimer</button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

export default OffresPromotionnellesPage
