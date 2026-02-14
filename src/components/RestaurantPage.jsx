import React, { useState, useRef, useMemo, useEffect, useCallback } from 'react'
import {
  Check, X, Plus, Camera, Star, Video, Image,
  ChevronDown, ChevronLeft, ChevronRight, Upload, Edit2,
  CornerDownLeft, FileText, Download, Search, ArrowLeft, Clock, AlertCircle, Shield, CreditCard, CalendarOff
} from 'lucide-react'
import { fetchRestaurantProfile, fetchCuisineTypes, fetchTagsByCuisine, fetchTagRestaurants, mapApiRestaurant } from '../services/restaurantService'
import './RestaurantPage.css'

const TABS = [
  { key: 'etablissement', label: 'Établissement' },
  { key: 'horaires', label: 'Horaires' },
  { key: 'commandes', label: 'Commandes' },
  { key: 'infos', label: 'Infos pratiques' },
  { key: 'equipe', label: 'Équipe' },
  { key: 'feedback', label: 'Feedback client' },
  { key: 'paiement', label: 'Paiement' },
  { key: 'facture', label: 'Facture & abonnement' },
]

const DAYS = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche']

const TIME_OPTS = (() => {
  const opts = []
  for (let h = 0; h < 24; h++) {
    for (let m = 0; m < 60; m += 30) {
      opts.push(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`)
    }
  }
  return opts
})()

const RESTAURANT_TAGS = ['Café', 'Crêpes', 'Bio', 'Brunch', 'Burger', 'Mexicain', 'Pâtes', 'Pizza', 'Sandwiche', 'Sushi', 'Salades']

const TICKET_RESTAURANTS = [
  { key: 'swile', label: 'Swile' },
  { key: 'sodexo', label: 'Sodexo' },
  { key: 'edenred', label: 'Edenred' },
  { key: 'pass_restaurant', label: 'Pass restaurant' },
  { key: 'bimpli', label: 'Bimpli (ex: Apetiz)' },
  { key: 'flash_resto', label: 'Flash resto' },
  { key: 'up_dejeuner', label: 'Up déjeuner' },
  { key: 'ancv', label: 'Ancv - Chèque vacances' },
]

const SAMPLE_REVIEWS = [
  {
    id: 1, name: 'Sophie Martin', date: '12 Juillet 2024', rating: 4,
    text: 'Super restaurant, la cuisine est délicieuse et le service impeccable. Je recommande vivement !',
    tags: ['Pépite de quartier', 'Équipe sympa'],
    response: 'Merci beaucoup Sophie pour votre retour ! Nous sommes ravis que vous ayez apprécié votre expérience.',
    responded: true,
  },
  {
    id: 2, name: 'Pierre Durand', date: '8 Juillet 2024', rating: 3,
    text: 'Bonne cuisine mais le temps d\'attente était un peu long. L\'ambiance est agréable cependant.',
    tags: ['Bonne cuisine'],
    response: '',
    responded: false,
  },
  {
    id: 3, name: 'Marie Leblanc', date: '2 Juillet 2024', rating: 5,
    text: 'Excellent ! Un des meilleurs restaurants du quartier. Les plats sont frais et savoureux.',
    tags: ['Pépite de quartier', 'Plats savoureux'],
    response: '',
    responded: false,
  },
]

const DEFAULT_RESTAURANT = {
  nom: '',
  adresse: '',
  telephone: '',
  telephoneReservation: '',
  email: '',
  siret: '',
  coverImage: null,
  logo: null,
  dishPhotos: [null, null, null, null],
  dishVideos: [null, null, null, null],
  interiorPhotos: [],
  interiorVideos: [],
  dishMediaTab: 'photos',
  interiorMediaTab: 'photos',
  horaires: DAYS.map(day => ({
    jour: day,
    enabled: day !== 'Dimanche',
    reservation: {
      petitDejeuner: { enabled: true, debut: '07:00', fin: '10:00' },
      dejeuner: { enabled: true, debut: '12:00', fin: '14:30' },
      diner: { enabled: true, debut: '19:00', fin: '22:30' },
    },
    emporterLivraison: {
      petitDejeuner: { enabled: false, debut: '07:00', fin: '10:00' },
      dejeuner: { enabled: true, debut: '11:30', fin: '14:30' },
      diner: { enabled: true, debut: '18:30', fin: '22:00' },
    },
  })),
  closedDays: [],
  commandes: {
    reservation: true,
    emporter: true,
    livraison: false,
  },
  ticketsRestaurant: [],
  categorie: '',
  tags: [],
  details: { toilettes: false, terrasse: false, handicape: false },
  precisions: '',
  equipe: [],
  histoire: '',
  paiement: {
    titulaire: '',
    iban: '',
    adresse: '',
    pays: 'France',
    tva: '',
    bic: '',
    mandatSigne: false,
    mandatDate: null,
    rum: '',
  },
  abonnement: {
    type: 'annuel',
    fraisAnnuel: '1079,88',
    fraisMensuel: '89,99',
    prochaineDate: '',
    tablette: true,
    quantiteTablettes: 1,
    subscriptionActive: false,
    cancellationScheduled: false,
    cancellationDate: null,
  },
  modePaiement: [],
  facturation: {
    prenom: '',
    adressePostale: '',
    entreprise: '',
    hasTVA: false,
    tvaNumber: '',
    autreEmail: false,
    autreEmailAddress: '',
  },
  factures: [],
}

function RestaurantPage() {
  const [activeTab, setActiveTab] = useState('etablissement')
  const [saved, setSaved] = useState(false)
  const [loading, setLoading] = useState(true)

  const [restaurant, setRestaurant] = useState(DEFAULT_RESTAURANT)
  const [cuisineTypes, setCuisineTypes] = useState([])
  const [availableTags, setAvailableTags] = useState([])

  const loadRestaurantData = useCallback(async () => {
    setLoading(true)
    try {
      const [res, cuisineRes, tagsRes] = await Promise.all([
        fetchRestaurantProfile(),
        fetchCuisineTypes(),
        fetchTagRestaurants(),
      ])

      if (cuisineRes.ok && cuisineRes.data) {
        const items = Array.isArray(cuisineRes.data) ? cuisineRes.data : cuisineRes.data['hydra:member'] || cuisineRes.data.member || []
        setCuisineTypes(items)
      }

      if (tagsRes.ok && tagsRes.data) {
        const items = Array.isArray(tagsRes.data) ? tagsRes.data : tagsRes.data['hydra:member'] || tagsRes.data.member || []
        setAvailableTags(items)
      }

      if (res.ok && res.data) {
        const mapped = mapApiRestaurant(res.data)
        if (mapped) {
          setRestaurant(prev => ({
            ...prev,
            nom: mapped.nom || prev.nom,
            adresse: mapped.adresse || prev.adresse,
            telephone: mapped.telephone || prev.telephone,
            telephoneReservation: mapped.telephoneReservation || prev.telephoneReservation,
            email: mapped.email || prev.email,
            siret: mapped.siret || prev.siret,
            coverImage: mapped.coverImage || prev.coverImage,
            logo: mapped.logo || prev.logo,
            dishPhotos: mapped.dishPhotos.some(p => p) ? mapped.dishPhotos : prev.dishPhotos,
            interiorPhotos: mapped.interiorPhotos.length > 0 ? mapped.interiorPhotos : prev.interiorPhotos,
            horaires: mapped.horaires || prev.horaires,
            closedDays: mapped.closedDays || prev.closedDays,
            commandes: mapped.commandes || prev.commandes,
            ticketsRestaurant: mapped.ticketsRestaurant.length > 0 ? mapped.ticketsRestaurant : prev.ticketsRestaurant,
            categorie: mapped.categorie || prev.categorie,
            tags: mapped.tags.length > 0 ? mapped.tags : prev.tags,
            equipe: mapped.equipe.length > 0 ? mapped.equipe : prev.equipe,
          }))
          console.log('[Restaurant] Loaded profile from API:', mapped.nom)

          if (mapped._apiData?.type?.id || mapped._apiData?.type?.['@id']) {
            const cuisineId = mapped._apiData.type.id || mapped._apiData.type['@id']
            try {
              const tagsByCuisine = await fetchTagsByCuisine(cuisineId)
              if (tagsByCuisine.ok && tagsByCuisine.data) {
                const items = Array.isArray(tagsByCuisine.data) ? tagsByCuisine.data : tagsByCuisine.data['hydra:member'] || tagsByCuisine.data.member || []
                if (items.length > 0) setAvailableTags(items)
              }
            } catch (err) {
              console.error('[Restaurant] Failed to load tags by cuisine:', err)
            }
          }
        }
      }
    } catch (err) {
      console.error('[Restaurant] Load error:', err)
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => { loadRestaurantData() }, [loadRestaurantData])

  const [selectedDay, setSelectedDay] = useState(0)
  const [calendarDate, setCalendarDate] = useState(new Date())
  const [reviewFilter, setReviewFilter] = useState('recent')
  const [reviews, setReviews] = useState(SAMPLE_REVIEWS)
  const [replyDrafts, setReplyDrafts] = useState({})
  const [replyingTo, setReplyingTo] = useState(null)
  const [factureSubTab, setFactureSubTab] = useState('abonnement')
  const [showCancelPopup, setShowCancelPopup] = useState(false)
  const [showConfirmPopup, setShowConfirmPopup] = useState(false)
  const [showAddPaymentPopup, setShowAddPaymentPopup] = useState(false)
  const [newCard, setNewCard] = useState({ titulaire: '', numero: '', mois: '', annee: '', cvv: '', defaut: false })
  const [showTimePicker, setShowTimePicker] = useState(false)
  const [timePickerTarget, setTimePickerTarget] = useState(null)
  const [tempHour, setTempHour] = useState(0)
  const [tempMinute, setTempMinute] = useState(0)
  const [sepaAuthorized, setSepaAuthorized] = useState(false)
  const [showSepaConfirm, setShowSepaConfirm] = useState(false)
  const [showSubscribeOptions, setShowSubscribeOptions] = useState(false)

  const coverRef = useRef(null)
  const logoRef = useRef(null)
  const dishPhotoRefs = useRef([])
  const dishVideoRefs = useRef([])
  const interiorPhotoRef = useRef(null)
  const interiorVideoRef = useRef(null)
  const memberPhotoRefs = useRef({})

  const handleChange = (field, value) => {
    setRestaurant(prev => ({ ...prev, [field]: value }))
  }

  const handleCategorieChange = async (value) => {
    handleChange('categorie', value)
    const selectedCuisine = cuisineTypes.find(c => (c.titre || c.nom || c.name || '') === value)
    if (selectedCuisine) {
      const cuisineId = selectedCuisine.id || selectedCuisine['@id']
      if (cuisineId) {
        try {
          const res = await fetchTagsByCuisine(cuisineId)
          if (res.ok && res.data) {
            const items = Array.isArray(res.data) ? res.data : res.data['hydra:member'] || res.data.member || []
            if (items.length > 0) setAvailableTags(items)
          }
        } catch (err) {
          console.error('[Restaurant] Failed to load tags for cuisine:', err)
        }
      }
    }
  }

  const handleNestedChange = (path, value) => {
    setRestaurant(prev => {
      const keys = path.split('.')
      const newState = { ...prev }
      let current = newState
      for (let i = 0; i < keys.length - 1; i++) {
        current[keys[i]] = Array.isArray(current[keys[i]]) ? [...current[keys[i]]] : { ...current[keys[i]] }
        current = current[keys[i]]
      }
      current[keys[keys.length - 1]] = value
      return newState
    })
  }

  const handleImageUpload = (field, e) => {
    const file = e.target.files?.[0]
    if (file) {
      const reader = new FileReader()
      reader.onload = (ev) => handleChange(field, ev.target.result)
      reader.readAsDataURL(file)
    }
  }

  const handleDishPhotoUpload = (index, e) => {
    const file = e.target.files?.[0]
    if (file) {
      const reader = new FileReader()
      reader.onload = (ev) => {
        setRestaurant(prev => {
          const newPhotos = [...prev.dishPhotos]
          newPhotos[index] = ev.target.result
          return { ...prev, dishPhotos: newPhotos }
        })
      }
      reader.readAsDataURL(file)
    }
  }

  const removeDishPhoto = (index) => {
    setRestaurant(prev => {
      const newPhotos = [...prev.dishPhotos]
      newPhotos[index] = null
      return { ...prev, dishPhotos: newPhotos }
    })
  }

  const handleInteriorPhotoAdd = (e) => {
    const files = Array.from(e.target.files || [])
    files.forEach(file => {
      const reader = new FileReader()
      reader.onload = (ev) => {
        setRestaurant(prev => {
          if (prev.interiorPhotos.length >= 12) return prev
          return { ...prev, interiorPhotos: [...prev.interiorPhotos, { id: Date.now() + Math.random(), url: ev.target.result }] }
        })
      }
      reader.readAsDataURL(file)
    })
  }

  const removeInteriorPhoto = (id) => {
    setRestaurant(prev => ({ ...prev, interiorPhotos: prev.interiorPhotos.filter(p => p.id !== id) }))
  }

  const handleDishVideoUpload = (index, e) => {
    const file = e.target.files?.[0]
    if (file) {
      const url = URL.createObjectURL(file)
      setRestaurant(prev => {
        const newVideos = [...prev.dishVideos]
        newVideos[index] = { url, name: file.name }
        return { ...prev, dishVideos: newVideos }
      })
    }
  }

  const removeDishVideo = (index) => {
    setRestaurant(prev => {
      const newVideos = [...prev.dishVideos]
      if (newVideos[index]?.url) URL.revokeObjectURL(newVideos[index].url)
      newVideos[index] = null
      return { ...prev, dishVideos: newVideos }
    })
  }

  const handleInteriorVideoAdd = (e) => {
    const files = Array.from(e.target.files || [])
    files.forEach(file => {
      const url = URL.createObjectURL(file)
      setRestaurant(prev => {
        if (prev.interiorVideos.length >= 12) return prev
        return { ...prev, interiorVideos: [...prev.interiorVideos, { id: Date.now() + Math.random(), url, name: file.name }] }
      })
    })
  }

  const removeInteriorVideo = (id) => {
    setRestaurant(prev => {
      const vid = prev.interiorVideos.find(v => v.id === id)
      if (vid?.url) URL.revokeObjectURL(vid.url)
      return { ...prev, interiorVideos: prev.interiorVideos.filter(v => v.id !== id) }
    })
  }

  const toggleTicket = (key) => {
    setRestaurant(prev => ({
      ...prev,
      ticketsRestaurant: prev.ticketsRestaurant.includes(key)
        ? prev.ticketsRestaurant.filter(t => t !== key)
        : [...prev.ticketsRestaurant, key]
    }))
  }

  const toggleTag = (tag) => {
    setRestaurant(prev => {
      if (prev.tags.includes(tag)) {
        return { ...prev, tags: prev.tags.filter(t => t !== tag) }
      }
      if (prev.tags.length >= 5) return prev
      return { ...prev, tags: [...prev.tags, tag] }
    })
  }

  const updateHoraireService = (dayIndex, serviceType, mealType, field, value) => {
    setRestaurant(prev => {
      const horaires = [...prev.horaires]
      const day = { ...horaires[dayIndex] }
      const service = { ...day[serviceType] }
      service[mealType] = { ...service[mealType], [field]: value }
      day[serviceType] = service
      horaires[dayIndex] = day
      return { ...prev, horaires }
    })
  }

  const toggleDayEnabled = (dayIndex) => {
    setRestaurant(prev => {
      const horaires = [...prev.horaires]
      horaires[dayIndex] = { ...horaires[dayIndex], enabled: !horaires[dayIndex].enabled }
      return { ...prev, horaires }
    })
  }

  const handleMemberPhotoUpload = (memberId, e) => {
    const file = e.target.files?.[0]
    if (file) {
      const reader = new FileReader()
      reader.onload = (ev) => {
        setRestaurant(prev => ({
          ...prev,
          equipe: prev.equipe.map(m => m.id === memberId ? { ...m, photo: ev.target.result } : m)
        }))
      }
      reader.readAsDataURL(file)
    }
  }

  const addTeamMember = () => {
    setRestaurant(prev => ({
      ...prev,
      equipe: [...prev.equipe, { id: Date.now(), nom: 'Nouveau membre', role: 'Rôle', photo: null }]
    }))
  }

  const toggleClosedDay = (dateStr) => {
    setRestaurant(prev => ({
      ...prev,
      closedDays: prev.closedDays.includes(dateStr)
        ? prev.closedDays.filter(d => d !== dateStr)
        : [...prev.closedDays, dateStr]
    }))
  }

  const handleSave = () => {
    setSaved(true)
    setTimeout(() => setSaved(false), 3000)
  }

  const openTimePicker = (target, currentValue) => {
    const [h, m] = currentValue.split(':').map(Number)
    setTempHour(h)
    setTempMinute(m)
    setTimePickerTarget(target)
    setShowTimePicker(true)
  }

  const validateTimePicker = () => {
    if (timePickerTarget) {
      const timeStr = `${String(tempHour).padStart(2, '0')}:${String(tempMinute).padStart(2, '0')}`
      const { dayIndex, serviceType, mealType, field } = timePickerTarget
      updateHoraireService(dayIndex, serviceType, mealType, field, timeStr)
    }
    setShowTimePicker(false)
    setTimePickerTarget(null)
  }

  const calendarDays = useMemo(() => {
    const year = calendarDate.getFullYear()
    const month = calendarDate.getMonth()
    const firstDay = new Date(year, month, 1)
    const lastDay = new Date(year, month + 1, 0)
    let startDay = firstDay.getDay() - 1
    if (startDay < 0) startDay = 6
    const days = []
    for (let i = startDay - 1; i >= 0; i--) {
      const d = new Date(year, month, -i)
      days.push({ date: d, outside: true })
    }
    for (let i = 1; i <= lastDay.getDate(); i++) {
      days.push({ date: new Date(year, month, i), outside: false })
    }
    const remaining = 42 - days.length
    for (let i = 1; i <= remaining; i++) {
      days.push({ date: new Date(year, month + 1, i), outside: true })
    }
    return days
  }, [calendarDate])

  const formatMonth = (date) => {
    const months = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre']
    return `${months[date.getMonth()]} ${date.getFullYear()}`
  }

  const isToday = (date) => {
    const today = new Date()
    return date.getDate() === today.getDate() && date.getMonth() === today.getMonth() && date.getFullYear() === today.getFullYear()
  }

  const dateToStr = (d) => `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`

  const ratingBreakdown = { 5: 18, 4: 33, 3: 4, 2: 1, 1: 0 }
  const totalRatings = 56
  const averageRating = 3.4

  const renderPurpleCheckbox = (checked, onClick, disabled = false) => (
    <div
      className={`rp-checkbox ${checked ? 'checked' : ''} ${disabled ? 'disabled' : ''}`}
      onClick={disabled ? undefined : onClick}
    >
      {checked && <Check size={14} />}
    </div>
  )

  const renderEtablissement = () => (
    <div className="rp-tab-content">
      <div className="rp-two-col">
        <div className="rp-col-left">
          <div className="rp-field">
            <label>Nom du restaurant</label>
            <input type="text" value={restaurant.nom} onChange={e => handleChange('nom', e.target.value)} className="rp-input rp-input-pill" />
          </div>
          <div className="rp-field">
            <label>Adresse</label>
            <input type="text" value={restaurant.adresse} onChange={e => handleChange('adresse', e.target.value)} className="rp-input rp-input-pill" />
          </div>
          <div className="rp-field">
            <label>Votre numéro de téléphone</label>
            <div className="rp-phone-input">
              <div className="rp-phone-flag">🇫🇷</div>
              <input type="tel" value={restaurant.telephone} onChange={e => handleChange('telephone', e.target.value)} className="rp-input rp-input-pill rp-input-phone" />
            </div>
          </div>
          <div className="rp-field">
            <label>Votre numéro de téléphone de réservation</label>
            <div className="rp-phone-input">
              <div className="rp-phone-flag">🇫🇷</div>
              <input type="tel" value={restaurant.telephoneReservation} onChange={e => handleChange('telephoneReservation', e.target.value)} className="rp-input rp-input-pill rp-input-phone" />
            </div>
          </div>
          <div className="rp-field">
            <label>Votre mail</label>
            <input type="email" value={restaurant.email} onChange={e => handleChange('email', e.target.value)} className="rp-input rp-input-pill" />
          </div>
          <div className="rp-field">
            <label>Numéro de SIRET</label>
            <input type="text" value={restaurant.siret} onChange={e => handleChange('siret', e.target.value)} className="rp-input rp-input-pill" />
          </div>
        </div>

        <div className="rp-col-right">
          <div className="rp-media-section">
            <h3>Photo du restaurant principale</h3>
            <p className="rp-media-desc">Choisissez une photo qui illustrera votre page restaurant sur l'application</p>
            <input type="file" ref={coverRef} style={{ display: 'none' }} accept="image/*" onChange={(e) => handleImageUpload('coverImage', e)} />
            <div className="rp-cover-photo" onClick={() => coverRef.current?.click()}>
              {restaurant.coverImage ? (
                <>
                  <img src={restaurant.coverImage} alt="cover" />
                  <button className="rp-cover-delete" onClick={(e) => { e.stopPropagation(); handleChange('coverImage', null) }}><X size={14} /></button>
                </>
              ) : (
                <div className="rp-cover-empty">
                  <Camera size={32} color="#ccc" />
                  <span>Cliquez pour ajouter une photo</span>
                </div>
              )}
              <div className="rp-cover-logo-overlay">
                <span>R</span>
              </div>
            </div>
          </div>

          <div className="rp-media-section">
            <h3>Plats à la une</h3>
            <p className="rp-media-desc">Choisissez 4 {restaurant.dishMediaTab === 'photos' ? 'photos de plats' : 'vidéos de plats'} qui seront mis en avant sur votre page restaurant</p>
            <div className="rp-media-toggle">
              <button className={`rp-media-toggle-btn ${restaurant.dishMediaTab === 'photos' ? 'active' : ''}`} onClick={() => handleChange('dishMediaTab', 'photos')}>Photos</button>
              <button className={`rp-media-toggle-btn ${restaurant.dishMediaTab === 'videos' ? 'active' : ''}`} onClick={() => handleChange('dishMediaTab', 'videos')}>Vidéos 10s</button>
            </div>
            <div className="rp-dish-grid">
              {restaurant.dishMediaTab === 'photos' ? (
                restaurant.dishPhotos.map((photo, i) => (
                  <div key={`photo-${i}`} className="rp-dish-slot">
                    <input type="file" ref={el => dishPhotoRefs.current[i] = el} style={{ display: 'none' }} accept="image/*" onChange={(e) => handleDishPhotoUpload(i, e)} />
                    {photo ? (
                      <>
                        <img src={photo} alt={`Plat ${i + 1}`} />
                        <button className="rp-dish-delete" onClick={() => removeDishPhoto(i)}><X size={12} /></button>
                      </>
                    ) : (
                      <div className="rp-dish-empty" onClick={() => dishPhotoRefs.current[i]?.click()}>
                        <Camera size={28} color="#bbb" />
                        <span className="rp-slot-label">Photo plat</span>
                      </div>
                    )}
                  </div>
                ))
              ) : (
                restaurant.dishVideos.map((video, i) => (
                  <div key={`video-${i}`} className="rp-dish-slot">
                    <input type="file" ref={el => dishVideoRefs.current[i] = el} style={{ display: 'none' }} accept="video/*" onChange={(e) => handleDishVideoUpload(i, e)} />
                    {video ? (
                      <>
                        <video src={video.url} className="rp-slot-video" muted />
                        <button className="rp-dish-delete" onClick={() => removeDishVideo(i)}><X size={12} /></button>
                        <div className="rp-video-badge"><Video size={12} /></div>
                      </>
                    ) : (
                      <div className="rp-dish-empty" onClick={() => dishVideoRefs.current[i]?.click()}>
                        <Video size={28} color="#bbb" />
                        <span className="rp-slot-label">Vidéo plat</span>
                      </div>
                    )}
                  </div>
                ))
              )}
            </div>
          </div>

          <div className="rp-media-section">
            <h3>Logos du restaurant</h3>
            <input type="file" ref={logoRef} style={{ display: 'none' }} accept="image/*" onChange={(e) => handleImageUpload('logo', e)} />
            <div className="rp-logo-upload" onClick={() => logoRef.current?.click()}>
              {restaurant.logo ? (
                <>
                  <img src={restaurant.logo} alt="logo" className="rp-logo-preview" />
                  <button className="rp-logo-delete" onClick={(e) => { e.stopPropagation(); handleChange('logo', null) }}><X size={14} /></button>
                </>
              ) : (
                <div className="rp-logo-empty">
                  <Upload size={24} color="#ccc" />
                  <span>Télécharger un logo</span>
                </div>
              )}
            </div>
          </div>

          <div className="rp-media-section">
            <h3>12 {restaurant.interiorMediaTab === 'photos' ? 'Photos' : 'Vidéos'} de l'intérieur de votre restaurant</h3>
            <p className="rp-media-desc">Choisissez 12 {restaurant.interiorMediaTab === 'photos' ? 'photos' : 'vidéos'} de l'intérieur de votre restaurant</p>
            <div className="rp-media-toggle">
              <button className={`rp-media-toggle-btn ${restaurant.interiorMediaTab === 'photos' ? 'active' : ''}`} onClick={() => handleChange('interiorMediaTab', 'photos')}>Photos</button>
              <button className={`rp-media-toggle-btn ${restaurant.interiorMediaTab === 'videos' ? 'active' : ''}`} onClick={() => handleChange('interiorMediaTab', 'videos')}>Vidéos</button>
            </div>
            {restaurant.interiorMediaTab === 'photos' ? (
              <>
                <input type="file" ref={interiorPhotoRef} style={{ display: 'none' }} accept="image/*" multiple onChange={handleInteriorPhotoAdd} />
                <div className="rp-interior-grid-full">
                  {restaurant.interiorPhotos.map((photo) => (
                    <div key={photo.id} className="rp-interior-slot-card">
                      <img src={photo.url} alt="intérieur" />
                      <button className="rp-dish-delete" onClick={() => removeInteriorPhoto(photo.id)}><X size={12} /></button>
                    </div>
                  ))}
                  {Array.from({ length: Math.max(0, 12 - restaurant.interiorPhotos.length) }).map((_, i) => (
                    <div key={`empty-photo-${i}`} className="rp-interior-slot-card rp-interior-slot-empty" onClick={() => interiorPhotoRef.current?.click()}>
                      <Image size={24} color="#bbb" />
                      <span className="rp-slot-label">Média</span>
                    </div>
                  ))}
                </div>
              </>
            ) : (
              <>
                <input type="file" ref={interiorVideoRef} style={{ display: 'none' }} accept="video/*" multiple onChange={handleInteriorVideoAdd} />
                <div className="rp-interior-grid-full">
                  {restaurant.interiorVideos.map((video) => (
                    <div key={video.id} className="rp-interior-slot-card">
                      <video src={video.url} className="rp-slot-video" muted />
                      <button className="rp-dish-delete" onClick={() => removeInteriorVideo(video.id)}><X size={12} /></button>
                      <div className="rp-video-badge"><Video size={12} /></div>
                    </div>
                  ))}
                  {Array.from({ length: Math.max(0, 12 - restaurant.interiorVideos.length) }).map((_, i) => (
                    <div key={`empty-video-${i}`} className="rp-interior-slot-card rp-interior-slot-empty" onClick={() => interiorVideoRef.current?.click()}>
                      <Video size={24} color="#bbb" />
                      <span className="rp-slot-label">Média</span>
                    </div>
                  ))}
                </div>
              </>
            )}
          </div>
        </div>
      </div>
    </div>
  )

  const renderTimeButton = (value, dayIndex, serviceType, mealType, field) => (
    <button
      type="button"
      className="rp-time-btn"
      onClick={() => openTimePicker({ dayIndex, serviceType, mealType, field }, value)}
    >
      <Clock size={14} />
      {value}
    </button>
  )

  const renderTimePicker = () => {
    if (!showTimePicker) return null
    return (
      <div className="rp-popup-overlay" onClick={() => setShowTimePicker(false)}>
        <div className="rp-time-picker-modal" onClick={e => e.stopPropagation()}>
          <h3>Choisir l'heure</h3>
          <div className="rp-time-picker-content">
            <div className="rp-time-picker-col">
              <div className="rp-time-picker-label">Heure</div>
              <div className="rp-time-picker-hours">
                {Array.from({ length: 24 }, (_, i) => i).map(h => (
                  <button
                    key={h}
                    type="button"
                    className={`rp-time-pill ${tempHour === h ? 'active' : ''}`}
                    onClick={() => setTempHour(h)}
                  >
                    {String(h).padStart(2, '0')}
                  </button>
                ))}
              </div>
            </div>
            <div className="rp-time-picker-col">
              <div className="rp-time-picker-label">Minutes</div>
              <div className="rp-time-picker-minutes">
                {[0, 15, 30, 45].map(m => (
                  <button
                    key={m}
                    type="button"
                    className={`rp-time-pill-lg ${tempMinute === m ? 'active' : ''}`}
                    onClick={() => setTempMinute(m)}
                  >
                    {String(m).padStart(2, '0')}
                  </button>
                ))}
              </div>
            </div>
          </div>
          <div className="rp-time-picker-preview">
            {String(tempHour).padStart(2, '0')}:{String(tempMinute).padStart(2, '0')}
          </div>
          <button type="button" className="rp-btn rp-btn-purple rp-btn-full" onClick={validateTimePicker}>
            Valider
          </button>
        </div>
      </div>
    )
  }

  const renderHoraires = () => {
    const currentDay = restaurant.horaires[selectedDay]
    return (
      <div className="rp-tab-content">
        <h2 className="rp-section-title">Ouverture/fermeture & Les Horaires de service</h2>
        <div className="rp-two-col">
          <div className="rp-col-left rp-days-list">
            {DAYS.map((day, i) => (
              <div
                key={day}
                className={`rp-day-item ${selectedDay === i ? 'active' : ''} ${!restaurant.horaires[i].enabled ? 'day-closed' : ''}`}
                onClick={() => setSelectedDay(i)}
              >
                {renderPurpleCheckbox(restaurant.horaires[i].enabled, (e) => { e && e.stopPropagation && e.stopPropagation(); toggleDayEnabled(i) })}
                <span>{day}</span>
                {!restaurant.horaires[i].enabled && <span className="rp-day-closed-badge">Fermé</span>}
              </div>
            ))}
          </div>

          <div className="rp-col-right">
            <h3 className="rp-day-title">{currentDay.jour}</h3>

            <div className="rp-schedule-section">
              <h4>Horaires du service de reservation de table</h4>
              {[
                { key: 'petitDejeuner', label: 'Petit dejeuner' },
                { key: 'dejeuner', label: 'Dejeuner' },
                { key: 'diner', label: 'Diner' },
              ].map(meal => (
                <div key={meal.key} className="rp-schedule-row">
                  {renderPurpleCheckbox(
                    currentDay.reservation[meal.key].enabled,
                    () => updateHoraireService(selectedDay, 'reservation', meal.key, 'enabled', !currentDay.reservation[meal.key].enabled)
                  )}
                  <span className="rp-schedule-label">{meal.label}</span>
                  {renderTimeButton(currentDay.reservation[meal.key].debut, selectedDay, 'reservation', meal.key, 'debut')}
                  <span className="rp-time-sep">—</span>
                  {renderTimeButton(currentDay.reservation[meal.key].fin, selectedDay, 'reservation', meal.key, 'fin')}
                </div>
              ))}
            </div>

            <div className="rp-schedule-section">
              <h4>Horaires du service à emporter et de livraison à domicile</h4>
              {[
                { key: 'petitDejeuner', label: 'Petit dejeuner' },
                { key: 'dejeuner', label: 'Dejeuner' },
                { key: 'diner', label: 'Diner' },
              ].map(meal => (
                <div key={meal.key} className="rp-schedule-row">
                  {renderPurpleCheckbox(
                    currentDay.emporterLivraison[meal.key].enabled,
                    () => updateHoraireService(selectedDay, 'emporterLivraison', meal.key, 'enabled', !currentDay.emporterLivraison[meal.key].enabled)
                  )}
                  <span className="rp-schedule-label">{meal.label}</span>
                  {renderTimeButton(currentDay.emporterLivraison[meal.key].debut, selectedDay, 'emporterLivraison', meal.key, 'debut')}
                  <span className="rp-time-sep">—</span>
                  {renderTimeButton(currentDay.emporterLivraison[meal.key].fin, selectedDay, 'emporterLivraison', meal.key, 'fin')}
                </div>
              ))}
            </div>
          </div>
        </div>

        <div className="rp-calendar-section">
          <h3>Jours de fermeture de l'année</h3>
          <p className="rp-calendar-legend"><CalendarOff size={14} /> Cliquez sur une date pour marquer une fermeture exceptionnelle</p>
          <div className="rp-calendar">
            <div className="rp-calendar-header">
              <button className="rp-cal-arrow" onClick={() => setCalendarDate(new Date(calendarDate.getFullYear(), calendarDate.getMonth() - 1, 1))}>
                <ChevronLeft size={18} />
              </button>
              <span className="rp-cal-month">{formatMonth(calendarDate)}</span>
              <button className="rp-cal-arrow" onClick={() => setCalendarDate(new Date(calendarDate.getFullYear(), calendarDate.getMonth() + 1, 1))}>
                <ChevronRight size={18} />
              </button>
            </div>
            <div className="rp-calendar-weekdays">
              {['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'].map(d => (
                <div key={d} className="rp-cal-weekday">{d}</div>
              ))}
            </div>
            <div className="rp-calendar-grid">
              {calendarDays.map((d, i) => {
                const dStr = dateToStr(d.date)
                const isClosed = restaurant.closedDays.includes(dStr)
                const jsDay = d.date.getDay()
                const dayIndexMap = [6, 0, 1, 2, 3, 4, 5]
                const horaireIndex = dayIndexMap[jsDay]
                const isDisabledWeekday = !restaurant.horaires[horaireIndex]?.enabled
                const showAsRed = (isClosed || isDisabledWeekday) && !d.outside
                return (
                  <div
                    key={i}
                    className={`rp-cal-day ${d.outside ? 'outside' : ''} ${isToday(d.date) ? 'today' : ''} ${showAsRed ? 'closed' : ''}`}
                    onClick={() => !d.outside && !isDisabledWeekday && toggleClosedDay(dStr)}
                    style={{
                      ...(showAsRed ? { background: '#e53935', color: '#fff', borderRadius: '50%' } : {}),
                      ...(isDisabledWeekday && !d.outside ? { cursor: 'default' } : {}),
                    }}
                    title={isDisabledWeekday && !d.outside ? 'Fermé (jour désactivé)' : ''}
                  >
                    {d.date.getDate()}
                  </div>
                )
              })}
            </div>
          </div>
        </div>

        {renderTimePicker()}
      </div>
    )
  }

  const renderCommandes = () => (
    <div className="rp-tab-content">
      <div className="rp-two-col">
        <div className="rp-col-left">
          <h3 className="rp-section-title-sm">Mode de commande proposés</h3>

          <div className="rp-commande-option">
            {renderPurpleCheckbox(restaurant.commandes.reservation, () => handleNestedChange('commandes.reservation', !restaurant.commandes.reservation))}
            <div className="rp-commande-text">
              <strong>Réservation de table / Commande à table</strong>
              <p>Commande à table QR code + réservation de table avec choix des plats à tout moment 12h avant ou avec un acompte de 5€ si pas paiement des plats</p>
            </div>
          </div>

          <div className="rp-commande-option">
            {renderPurpleCheckbox(restaurant.commandes.emporter, () => handleNestedChange('commandes.emporter', !restaurant.commandes.emporter))}
            <div className="rp-commande-text">
              <strong>A emporter</strong>
              <p>Vos clients viennent chercher leur commande directement dans votre restaurant</p>
            </div>
          </div>

          <div className="rp-commande-option">
            {renderPurpleCheckbox(restaurant.commandes.livraison, () => handleNestedChange('commandes.livraison', !restaurant.commandes.livraison))}
            <div className="rp-commande-text">
              <strong>Livraison</strong>
              <p>Livraison de la commande via nos coursiers</p>
              <span className="rp-commande-note">(bloqué côté backend si non disponible)</span>
            </div>
          </div>
        </div>

        <div className="rp-col-right">
          <h3 className="rp-section-title-sm">Tickets restaurant dématérialisés acceptés</h3>
          <div className="rp-tickets-grid">
            {TICKET_RESTAURANTS.map(ticket => (
              <div key={ticket.key} className="rp-ticket-item">
                {renderPurpleCheckbox(
                  restaurant.ticketsRestaurant.includes(ticket.key),
                  () => toggleTicket(ticket.key)
                )}
                <span>{ticket.label}</span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  )

  const renderInfosPratiques = () => (
    <div className="rp-tab-content">
      <div className="rp-two-col">
        <div className="rp-col-left">
          <div className="rp-field">
            <label>Catégorie du restaurant</label>
            <div className="rp-select-wrapper">
              <select value={restaurant.categorie} onChange={e => handleCategorieChange(e.target.value)} className="rp-input rp-input-pill rp-select">
                {cuisineTypes.length > 0 ? (
                  <>
                    <option value="">Sélectionner une catégorie</option>
                    {cuisineTypes.map(ct => {
                      const label = ct.titre || ct.nom || ct.name || ''
                      return <option key={ct.id || ct['@id'] || label} value={label}>{label}</option>
                    })}
                  </>
                ) : (
                  <>
                    <option>Cuisine française</option>
                    <option>Cuisine italienne</option>
                    <option>Cuisine japonaise</option>
                    <option>Cuisine chinoise</option>
                    <option>Cuisine mexicaine</option>
                    <option>Cuisine indienne</option>
                    <option>Cuisine thaïlandaise</option>
                    <option>Cuisine libanaise</option>
                    <option>Fast-food</option>
                    <option>Gastronomique</option>
                  </>
                )}
              </select>
              <ChevronDown size={16} className="rp-select-icon" />
            </div>
          </div>

          <div className="rp-field">
            <label>Tags du restaurant (5 tags maximum)</label>
            <div className="rp-tags-grid">
              {(availableTags.length > 0 ? availableTags.map(t => {
                const tagName = typeof t === 'string' ? t : (t.titre || t.nom || t.name || '')
                return (
                  <div
                    key={t.id || t['@id'] || tagName}
                    className={`rp-tag-chip ${restaurant.tags.includes(tagName) ? 'active' : ''}`}
                    onClick={() => toggleTag(tagName)}
                  >
                    {tagName}
                  </div>
                )
              }) : RESTAURANT_TAGS.map(tag => (
                <div
                  key={tag}
                  className={`rp-tag-chip ${restaurant.tags.includes(tag) ? 'active' : ''}`}
                  onClick={() => toggleTag(tag)}
                >
                  {tag}
                </div>
              )))}
            </div>
          </div>
        </div>

        <div className="rp-col-right">
          <div className="rp-field">
            <label>Détails</label>
            <div className="rp-details-checks">
              <div className="rp-detail-item">
                {renderPurpleCheckbox(restaurant.details.toilettes, () => handleNestedChange('details.toilettes', !restaurant.details.toilettes))}
                <span>Toilettes</span>
              </div>
              <div className="rp-detail-item">
                {renderPurpleCheckbox(restaurant.details.terrasse, () => handleNestedChange('details.terrasse', !restaurant.details.terrasse))}
                <span>Terrasse</span>
              </div>
              <div className="rp-detail-item">
                {renderPurpleCheckbox(restaurant.details.handicape, () => handleNestedChange('details.handicape', !restaurant.details.handicape))}
                <span>Accès handicapé</span>
              </div>
            </div>
          </div>

          <div className="rp-field">
            <label>Des précisions à ajouter sur votre établissement ?</label>
            <p className="rp-field-desc">Ces informations seront visibles par les clients sur votre page restaurant.</p>
            <textarea
              value={restaurant.precisions}
              onChange={e => { if (e.target.value.length <= 500) handleChange('precisions', e.target.value) }}
              className="rp-textarea"
              rows={6}
              placeholder="Ajoutez des précisions..."
            />
            <div className="rp-char-count">500 caractères max.</div>
          </div>
        </div>
      </div>
    </div>
  )

  const renderEquipe = () => (
    <div className="rp-tab-content">
      <div className="rp-two-col">
        <div className="rp-col-left">
          <h3 className="rp-section-title-sm">Votre équipe</h3>
          <div className="rp-team-grid">
            {restaurant.equipe.map(member => (
              <div key={member.id} className="rp-team-member">
                <input
                  type="file"
                  ref={el => memberPhotoRefs.current[member.id] = el}
                  style={{ display: 'none' }}
                  accept="image/*"
                  onChange={(e) => handleMemberPhotoUpload(member.id, e)}
                />
                <div className="rp-team-photo" onClick={() => memberPhotoRefs.current[member.id]?.click()}>
                  {member.photo ? (
                    <img src={member.photo} alt={member.nom} />
                  ) : (
                    <div className="rp-team-photo-placeholder">
                      <span>{member.nom.split(' ').map(n => n[0]).join('').toUpperCase()}</span>
                    </div>
                  )}
                </div>
                <div className="rp-team-name">{member.nom}</div>
                <div className="rp-team-role">{member.role}</div>
              </div>
            ))}
            {Array.from({ length: Math.max(0, 6 - restaurant.equipe.length) }).map((_, i) => (
              <div key={`empty-${i}`} className="rp-team-member">
                <div className="rp-team-photo rp-team-photo-empty" onClick={addTeamMember}>
                  <Plus size={24} color="#ccc" />
                </div>
                <div className="rp-team-add-label">Ajouter une photo</div>
                <div className="rp-team-name-placeholder">Nom</div>
                <div className="rp-team-role-placeholder">Rôle</div>
              </div>
            ))}
          </div>
        </div>

        <div className="rp-col-right">
          <div className="rp-field">
            <label>Racontez-en un peu plus sur votre établissement, son histoire, votre cuisine...</label>
            <textarea
              value={restaurant.histoire}
              onChange={e => { if (e.target.value.length <= 500) handleChange('histoire', e.target.value) }}
              className="rp-textarea"
              rows={10}
              placeholder="Parlez de votre établissement..."
            />
            <div className="rp-char-count">500 caractères max.</div>
          </div>
        </div>
      </div>
    </div>
  )

  const renderFeedback = () => (
    <div className="rp-tab-content">
      <div className="rp-feedback-layout">
        <div className="rp-feedback-sidebar">
          <div className="rp-rating-big">
            <span className="rp-rating-number">{String(averageRating).replace('.', ',')}</span>
            <div className="rp-rating-stars">
              {[1, 2, 3, 4, 5].map(s => (
                <Star key={s} size={20} fill={s <= Math.round(averageRating) ? '#FF9239' : '#ddd'} color={s <= Math.round(averageRating) ? '#FF9239' : '#ddd'} />
              ))}
            </div>
            <span className="rp-rating-count">{totalRatings} notes</span>
          </div>

          <div className="rp-rating-bars">
            {[5, 4, 3, 2, 1].map(star => {
              const count = ratingBreakdown[star]
              const pct = totalRatings > 0 ? (count / totalRatings) * 100 : 0
              return (
                <div key={star} className="rp-rating-bar-row">
                  <span className="rp-bar-label">{star}★</span>
                  <div className="rp-bar-track">
                    <div className="rp-bar-fill" style={{ width: `${pct}%` }} />
                  </div>
                  <span className="rp-bar-count">{count}</span>
                </div>
              )
            })}
          </div>

          <div className="rp-filter-tabs">
            <button className={`rp-filter-btn ${reviewFilter === 'unanswered' ? 'active' : ''}`} onClick={() => setReviewFilter('unanswered')}>Non répondu</button>
            <button className={`rp-filter-btn ${reviewFilter === 'recent' ? 'active' : ''}`} onClick={() => setReviewFilter('recent')}>Plus récent</button>
          </div>
        </div>

        <div className="rp-feedback-list">
          {reviews
            .filter(r => reviewFilter === 'unanswered' ? !r.responded : true)
            .map(review => (
              <div key={review.id} className="rp-review-card">
                <div className="rp-review-header">
                  <div className="rp-review-avatar">
                    <span>{review.name.split(' ').map(n => n[0]).join('')}</span>
                  </div>
                  <div className="rp-review-meta">
                    <div className="rp-review-name">{review.name}</div>
                    <div className="rp-review-date">{review.date}</div>
                  </div>
                </div>
                <div className="rp-review-stars">
                  {[1, 2, 3, 4, 5].map(s => (
                    <Star key={s} size={14} fill={s <= review.rating ? '#FF9239' : '#ddd'} color={s <= review.rating ? '#FF9239' : '#ddd'} />
                  ))}
                </div>
                <p className="rp-review-text">{review.text}</p>
                {review.tags.length > 0 && (
                  <div className="rp-review-tags">
                    {review.tags.map(tag => (
                      <span key={tag} className="rp-review-tag">{tag}</span>
                    ))}
                  </div>
                )}

                {review.responded && review.response ? (
                  <div className="rp-review-response">
                    <div className="rp-response-header">
                      <span>Votre réponse</span>
                      <button className="rp-response-edit"><Edit2 size={14} /></button>
                    </div>
                    <p>{review.response}</p>
                  </div>
                ) : replyingTo === review.id ? (
                  <div className="rp-review-reply-box">
                    <textarea
                      value={replyDrafts[review.id] || ''}
                      onChange={e => setReplyDrafts(prev => ({ ...prev, [review.id]: e.target.value }))}
                      placeholder="Écrivez votre réponse..."
                      className="rp-reply-textarea"
                      rows={3}
                    />
                    <button
                      className="rp-reply-publish"
                      onClick={() => {
                        setReviews(prev => prev.map(r => r.id === review.id ? { ...r, response: replyDrafts[review.id] || '', responded: true } : r))
                        setReplyingTo(null)
                      }}
                    >
                      <CornerDownLeft size={14} /> Publier
                    </button>
                  </div>
                ) : (
                  <button className="rp-reply-btn" onClick={() => setReplyingTo(review.id)}>
                    <CornerDownLeft size={14} /> Répondre
                  </button>
                )}
              </div>
            ))}
        </div>
      </div>
    </div>
  )

  const renderPaiement = () => (
    <div className="rp-tab-content">
      <div className="rp-sepa-header">
        <Shield size={24} color="#700CBF" />
        <h2 className="rp-section-title" style={{ margin: 0 }}>Mandat de prélèvement SEPA</h2>
      </div>

      <div className="rp-sepa-status">
        {restaurant.paiement.mandatSigne ? (
          <div className="rp-sepa-status-active">
            <Check size={16} />
            <span>Mandat actif — signé le {restaurant.paiement.mandatDate}</span>
          </div>
        ) : (
          <div className="rp-sepa-status-none">
            <AlertCircle size={16} />
            <span>Aucun mandat actif</span>
          </div>
        )}
      </div>

      <div className="rp-sepa-info-box">
        <p>En signant ce mandat, vous autorisez Giveats à envoyer des instructions à votre banque pour débiter votre compte conformément aux instructions. Vous bénéficiez du droit d'être remboursé selon les conditions convenues avec votre banque.</p>
      </div>

      <div className="rp-sepa-creditor">
        <span>Créancier : Giveats SAS, ICS : FR12ZZZ123456</span>
      </div>

      <div className="rp-paiement-form">
        <div className="rp-field">
          <label>Référence unique du mandat (RUM)</label>
          <input type="text" value={restaurant.paiement.rum} className="rp-input rp-input-pill" readOnly style={{ background: '#f0ecf5', color: '#888' }} />
        </div>
        <div className="rp-field">
          <label>Titulaire du compte</label>
          <input type="text" value={restaurant.paiement.titulaire} onChange={e => handleNestedChange('paiement.titulaire', e.target.value)} className="rp-input rp-input-pill" placeholder="Nom du titulaire" />
        </div>
        <div className="rp-field">
          <label>IBAN</label>
          <input type="text" value={restaurant.paiement.iban} onChange={e => handleNestedChange('paiement.iban', e.target.value)} className="rp-input rp-input-pill" placeholder="FR76 XXXX XXXX XXXX XXXX XXXX XXX" />
          <p className="rp-field-desc">27 caractères alpha-numériques. Les deux premiers caractères représentent le code du pays (FR pour la France). Ils sont suivis d'une clé de contrôle à 2 chiffres puis du numéro de compte.</p>
        </div>
        <div className="rp-field">
          <label>BIC</label>
          <input type="text" value={restaurant.paiement.bic} onChange={e => handleNestedChange('paiement.bic', e.target.value)} className="rp-input rp-input-pill" placeholder="BNPAFRPPXXX" />
        </div>
        <div className="rp-field">
          <label>Adresse du titulaire</label>
          <input type="text" value={restaurant.paiement.adresse} onChange={e => handleNestedChange('paiement.adresse', e.target.value)} className="rp-input rp-input-pill" placeholder="Adresse complète" />
        </div>
        <div className="rp-field">
          <label>Pays</label>
          <input type="text" value={restaurant.paiement.pays} onChange={e => handleNestedChange('paiement.pays', e.target.value)} className="rp-input rp-input-pill" placeholder="France" />
        </div>
        <div className="rp-field">
          <label>N° de TVA <span className="rp-hint">(11 chiffres)</span></label>
          <input type="text" value={restaurant.paiement.tva} onChange={e => handleNestedChange('paiement.tva', e.target.value)} className="rp-input rp-input-pill" placeholder="FR12345678901" />
        </div>
        <div className="rp-field">
          <label>Date de signature</label>
          <input type="text" value={new Date().toLocaleDateString('fr-FR')} className="rp-input rp-input-pill" readOnly style={{ background: '#f0ecf5', color: '#888' }} />
        </div>

        <div className="rp-sepa-authorize">
          {renderPurpleCheckbox(sepaAuthorized, () => setSepaAuthorized(!sepaAuthorized))}
          <span>J'autorise Giveats à effectuer des prélèvements SEPA sur mon compte</span>
        </div>

        <button
          className="rp-btn rp-btn-purple rp-btn-full"
          style={{ marginTop: 16 }}
          onClick={() => {
            if (!sepaAuthorized) return
            if (!restaurant.paiement.iban || !restaurant.paiement.titulaire) return
            setShowSepaConfirm(true)
          }}
          disabled={!sepaAuthorized || !restaurant.paiement.iban || !restaurant.paiement.titulaire}
        >
          <Shield size={16} /> Signer le mandat SEPA
        </button>
      </div>

      {showSepaConfirm && (
        <div className="rp-modal-overlay" onClick={() => setShowSepaConfirm(false)}>
          <div className="rp-modal-card" onClick={e => e.stopPropagation()} style={{ maxWidth: 500 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 16 }}>
              <Shield size={28} color="#700CBF" />
              <h3 style={{ margin: 0, color: '#700CBF' }}>Confirmer la signature du mandat SEPA</h3>
            </div>
            <div style={{ background: '#f9f5ff', borderRadius: 12, padding: 16, marginBottom: 16 }}>
              <p style={{ margin: '0 0 8px', fontSize: 14 }}>Vous êtes sur le point de signer un mandat de prélèvement SEPA avec les informations suivantes :</p>
              <div style={{ fontSize: 13, lineHeight: 1.8 }}>
                <div><strong>Titulaire :</strong> {restaurant.paiement.titulaire}</div>
                <div><strong>IBAN :</strong> {restaurant.paiement.iban}</div>
                {restaurant.paiement.bic && <div><strong>BIC :</strong> {restaurant.paiement.bic}</div>}
                <div><strong>Créancier :</strong> Giveats SAS</div>
                <div><strong>RUM :</strong> {restaurant.paiement.rum || 'Sera généré automatiquement'}</div>
                <div><strong>Date :</strong> {new Date().toLocaleDateString('fr-FR')}</div>
              </div>
            </div>
            <p style={{ fontSize: 12, color: '#666', margin: '0 0 16px' }}>
              En confirmant, vous autorisez Giveats SAS à envoyer des instructions à votre banque pour débiter votre compte. Vous bénéficiez du droit d'être remboursé selon les conditions convenues avec votre banque.
            </p>
            <div style={{ display: 'flex', gap: 12, justifyContent: 'flex-end' }}>
              <button className="rp-btn rp-btn-outline" onClick={() => setShowSepaConfirm(false)}>Annuler</button>
              <button className="rp-btn rp-btn-purple" onClick={() => {
                handleNestedChange('paiement.mandatSigne', true)
                handleNestedChange('paiement.mandatDate', new Date().toLocaleDateString('fr-FR'))
                setShowSepaConfirm(false)
                handleSave()
              }}>
                <Shield size={16} /> Confirmer et signer
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )

  const getStatusClass = (statut) => {
    if (statut === 'en cours de transfert') return 'rp-status-orange'
    if (statut === 'payée') return 'rp-status-green'
    if (statut === 'payée par Giveats') return 'rp-status-purple'
    if (statut === 'Vous avez payée') return 'rp-status-orange-red'
    return ''
  }

  const toggleFactureSelected = (index) => {
    setRestaurant(prev => {
      const factures = [...prev.factures]
      factures[index] = { ...factures[index], selected: !factures[index].selected }
      return { ...prev, factures }
    })
  }

  const selectedFacturesCount = restaurant.factures.filter(f => f.selected).length

  const renderFacture = () => (
    <div className="rp-tab-content">
      <div className="rp-facture-subtabs">
        {[
          { key: 'abonnement', label: 'Abonnement Annuel' },
          { key: 'paiement_mode', label: 'Mode de paiement' },
          { key: 'facturation_info', label: 'Infos de facturation' },
          { key: 'historique', label: 'Historique de facturation' },
        ].map(st => (
          <button
            key={st.key}
            className={`rp-facture-subtab ${factureSubTab === st.key ? 'active' : ''}`}
            onClick={() => setFactureSubTab(st.key)}
          >
            {st.label}
          </button>
        ))}
      </div>

      {factureSubTab === 'abonnement' && (
        <div className="rp-facture-section">
          {!restaurant.abonnement.subscriptionActive && !showSubscribeOptions && (
            <div className="rp-subscription-cta">
              <div className="rp-subscription-cta-icon">
                <CreditCard size={40} color="#FF9239" />
              </div>
              <h3>Pas encore adhérent</h3>
              <p className="rp-facture-desc">Rejoignez GiveEats pour bénéficier de la plateforme de commande en ligne, du système de réservation, de la gestion de votre restaurant et bien plus encore.</p>
              <button className="rp-btn rp-btn-orange" onClick={() => setShowSubscribeOptions(true)}>Souscrire à l'abonnement</button>
            </div>
          )}

          {!restaurant.abonnement.subscriptionActive && showSubscribeOptions && (
            <>
              <p className="rp-facture-desc">Choisissez votre formule d'abonnement :</p>
              <p className="rp-facture-desc rp-engagement-text">Engagement minimum de 12 mois, renouvelable automatiquement</p>

              <div className="rp-radio-group">
                <div className={`rp-radio-item ${restaurant.abonnement.type === 'annuel' ? 'active' : ''}`} onClick={() => handleNestedChange('abonnement.type', 'annuel')}>
                  <div className={`rp-radio-circle ${restaurant.abonnement.type === 'annuel' ? 'checked' : ''}`}>
                    {restaurant.abonnement.type === 'annuel' && <Check size={12} />}
                  </div>
                  <span>Frais d'adhésion annuel de: <span className="rp-text-orange">{restaurant.abonnement.fraisAnnuel}€ HT</span></span>
                </div>
                <div className={`rp-radio-item ${restaurant.abonnement.type === 'mensuel' ? 'active' : ''}`} onClick={() => handleNestedChange('abonnement.type', 'mensuel')}>
                  <div className={`rp-radio-circle ${restaurant.abonnement.type === 'mensuel' ? 'checked' : ''}`}>
                    {restaurant.abonnement.type === 'mensuel' && <Check size={12} />}
                  </div>
                  <span>Frais d'adhésion mensuel de: <span className="rp-text-orange">{restaurant.abonnement.fraisMensuel}€ HT</span></span>
                </div>
              </div>

              <div className="rp-tablette-section">
                <div className="rp-tablette-header">
                  {renderPurpleCheckbox(restaurant.abonnement.tablette, () => handleNestedChange('abonnement.tablette', !restaurant.abonnement.tablette))}
                  <span>Tablette Apple ou Android + garantie de 36 mois (optionnel) :</span>
                </div>
                {restaurant.abonnement.tablette && (
                  <div className="rp-tablette-details">
                    <p>45,00 € / mois par tablette</p>
                    <p>1er versement : 107,12 € puis 36 loyers de 45,00 € /mois</p>
                    <p>Livré en 10 jours max</p>
                    <div className="rp-tablette-qty">
                      <span>Quantité :</span>
                      <div className="rp-radio-group rp-radio-inline">
                        {[1, 2, 3].map(q => (
                          <div key={q} className={`rp-radio-item compact ${restaurant.abonnement.quantiteTablettes === q ? 'active' : ''}`} onClick={() => handleNestedChange('abonnement.quantiteTablettes', q)}>
                            <div className={`rp-radio-circle ${restaurant.abonnement.quantiteTablettes === q ? 'checked' : ''}`}>
                              {restaurant.abonnement.quantiteTablettes === q && <Check size={12} />}
                            </div>
                            <span>{q} tablette{q > 1 ? 's' : ''}</span>
                          </div>
                        ))}
                      </div>
                    </div>
                  </div>
                )}
              </div>

              <div className="rp-facture-actions">
                <button className="rp-btn rp-btn-orange" onClick={() => setFactureSubTab('paiement_mode')}>Suivant</button>
                <button className="rp-btn rp-btn-orange-outline" onClick={() => setShowSubscribeOptions(false)}>Retour</button>
              </div>
            </>
          )}

          {restaurant.abonnement.subscriptionActive && (
            <>
              <p className="rp-facture-desc">Chaque année votre abonnement annuel sera renouvelé via un prélèvement automatique.</p>
              <p className="rp-facture-desc">Engagement minimum de 12 mois, renouvelable automatiquement</p>
              <p className="rp-facture-desc">La prochaine date de renouvellement est prévue pour le <span className="rp-text-orange">{restaurant.abonnement.prochaineDate}</span></p>

              {restaurant.abonnement.cancellationScheduled && (
                <div className="rp-cancellation-scheduled">
                  <AlertCircle size={16} />
                  <span>Annulation programmée pour le {restaurant.abonnement.cancellationDate}</span>
                  <button className="rp-link-purple" onClick={() => {
                    handleNestedChange('abonnement.cancellationScheduled', false)
                    handleNestedChange('abonnement.cancellationDate', null)
                  }}>Réactiver l'abonnement</button>
                </div>
              )}

              <div className="rp-radio-group">
                <div className={`rp-radio-item ${restaurant.abonnement.type === 'annuel' ? 'active' : ''}`} onClick={() => handleNestedChange('abonnement.type', 'annuel')}>
                  <div className={`rp-radio-circle ${restaurant.abonnement.type === 'annuel' ? 'checked' : ''}`}>
                    {restaurant.abonnement.type === 'annuel' && <Check size={12} />}
                  </div>
                  <span>Frais d'adhésion annuel de: <span className="rp-text-orange">{restaurant.abonnement.fraisAnnuel}€ HT</span></span>
                </div>
                <div className={`rp-radio-item ${restaurant.abonnement.type === 'mensuel' ? 'active' : ''}`} onClick={() => handleNestedChange('abonnement.type', 'mensuel')}>
                  <div className={`rp-radio-circle ${restaurant.abonnement.type === 'mensuel' ? 'checked' : ''}`}>
                    {restaurant.abonnement.type === 'mensuel' && <Check size={12} />}
                  </div>
                  <span>Frais d'adhésion mensuel de: <span className="rp-text-orange">{restaurant.abonnement.fraisMensuel}€ HT</span></span>
                </div>
              </div>

              <div className="rp-tablette-section">
                <div className="rp-tablette-header">
                  {renderPurpleCheckbox(restaurant.abonnement.tablette, () => handleNestedChange('abonnement.tablette', !restaurant.abonnement.tablette))}
                  <span>Tablette Apple ou Android + garantie de 36 mois (optionnel) :</span>
                </div>
                {restaurant.abonnement.tablette && (
                  <div className="rp-tablette-details">
                    <p>45,00 € / mois par tablette</p>
                    <p>1er versement : 107,12 € puis 36 loyers de 45,00 € /mois</p>
                    <p>Livré en 10 jours max</p>
                    <div className="rp-tablette-qty">
                      <span>Quantité :</span>
                      <div className="rp-radio-group rp-radio-inline">
                        {[1, 2, 3].map(q => (
                          <div key={q} className={`rp-radio-item compact ${restaurant.abonnement.quantiteTablettes === q ? 'active' : ''}`} onClick={() => handleNestedChange('abonnement.quantiteTablettes', q)}>
                            <div className={`rp-radio-circle ${restaurant.abonnement.quantiteTablettes === q ? 'checked' : ''}`}>
                              {restaurant.abonnement.quantiteTablettes === q && <Check size={12} />}
                            </div>
                            <span>{q} tablette{q > 1 ? 's' : ''}</span>
                          </div>
                        ))}
                      </div>
                    </div>
                  </div>
                )}
              </div>

              <div className="rp-facture-actions">
                <button className="rp-btn rp-btn-orange" onClick={() => setFactureSubTab('paiement_mode')}>Suivant</button>
                {!restaurant.abonnement.cancellationScheduled && (
                  <button className="rp-btn rp-btn-orange-outline" onClick={() => setShowCancelPopup(true)}>Annuler l'abonnement</button>
                )}
                <button className="rp-btn rp-btn-purple" onClick={handleSave}>Enregistrer les modifications</button>
              </div>

              {showCancelPopup && (
                <div className="rp-popup-overlay" onClick={() => setShowCancelPopup(false)}>
                  <div className="rp-popup" onClick={e => e.stopPropagation()}>
                    <h3>Annuler votre abonnement</h3>
                    <p>Attention, en annulant votre abonnement, vous perdrez l'accès à tous les services Giveats. Votre restaurant ne sera plus visible sur l'application.</p>
                    <p>Votre abonnement sera maintenu jusqu'à la fin de la période en cours ({restaurant.abonnement.prochaineDate}).</p>
                    <p className="rp-popup-question">Confirmer l'annulation ?</p>
                    <div className="rp-popup-actions">
                      <button className="rp-btn rp-btn-orange" onClick={() => {
                        handleNestedChange('abonnement.cancellationScheduled', true)
                        handleNestedChange('abonnement.cancellationDate', restaurant.abonnement.prochaineDate)
                        setShowCancelPopup(false)
                      }}>OUI</button>
                      <button className="rp-btn rp-btn-purple" onClick={() => setShowCancelPopup(false)}>NON</button>
                    </div>
                  </div>
                </div>
              )}
            </>
          )}
        </div>
      )}

      {factureSubTab === 'paiement_mode' && (
        <div className="rp-facture-section">
          <div className="rp-paiement-mode-header">
            <h3>Moyen de paiement</h3>
            <button className="rp-btn rp-btn-purple-outline" onClick={() => setShowAddPaymentPopup(true)}>Ajouter un moyen de paiement</button>
          </div>

          <table className="rp-facture-table">
            <thead>
              <tr>
                <th></th>
                <th>Type</th>
                <th>Détails</th>
                <th>Statut</th>
                <th>Expire le</th>
              </tr>
            </thead>
            <tbody>
              {restaurant.modePaiement.map(mp => (
                <tr key={mp.id}>
                  <td>{renderPurpleCheckbox(mp.defaut, () => {
                    setRestaurant(prev => ({
                      ...prev,
                      modePaiement: prev.modePaiement.map(m => ({ ...m, defaut: m.id === mp.id ? !m.defaut : m.defaut }))
                    }))
                  })}</td>
                  <td>{mp.type}</td>
                  <td>{mp.details}</td>
                  <td><span className={mp.statut === 'Valide' ? 'rp-status-green' : 'rp-status-red'}>{mp.statut}</span></td>
                  <td>{mp.expire}</td>
                </tr>
              ))}
            </tbody>
          </table>

          <div className="rp-paiement-links">
            <a href="#" className="rp-link-purple">Conditions générales de vente</a>
            <span className="rp-link-sep">/</span>
            <a href="#" className="rp-link-purple">Politique de confidentialité</a>
          </div>

          <div className="rp-facture-actions">
            <button className="rp-btn rp-btn-orange" onClick={() => setShowConfirmPopup(true)}>Valider l'adhésion</button>
          </div>

          {showConfirmPopup && (
            <div className="rp-popup-overlay" onClick={() => setShowConfirmPopup(false)}>
              <div className="rp-popup" onClick={e => e.stopPropagation()}>
                <h3>Confirmer votre adhésion.</h3>
                <p>En validant votre adhésion, vous confirmez votre abonnement aux services Giveats selon les conditions choisies.</p>
                <p className="rp-popup-question">Valider l'adhésion ?</p>
                <div className="rp-popup-actions">
                  <button className="rp-btn rp-btn-orange" onClick={() => {
                    handleNestedChange('abonnement.subscriptionActive', true)
                    setShowConfirmPopup(false)
                    setShowSubscribeOptions(false)
                  }}>OUI</button>
                  <button className="rp-btn rp-btn-purple" onClick={() => setShowConfirmPopup(false)}>NON</button>
                </div>
              </div>
            </div>
          )}

          {showAddPaymentPopup && (
            <div className="rp-popup-overlay" onClick={() => setShowAddPaymentPopup(false)}>
              <div className="rp-popup rp-payment-form" onClick={e => e.stopPropagation()}>
                <div className="rp-payment-form-header">
                  <button className="rp-payment-back" onClick={() => setShowAddPaymentPopup(false)}><ArrowLeft size={18} /></button>
                  <h3>Ajouter un moyen de paiement</h3>
                  <button className="rp-payment-close" onClick={() => setShowAddPaymentPopup(false)}><X size={18} /></button>
                </div>
                <div className="rp-field">
                  <label>Titulaire du compte</label>
                  <input type="text" value={newCard.titulaire} onChange={e => setNewCard(prev => ({ ...prev, titulaire: e.target.value }))} className="rp-input rp-input-pill" placeholder="Nom du titulaire" />
                </div>
                <div className="rp-field">
                  <label>Numéro de carte</label>
                  <input type="text" value={newCard.numero} onChange={e => setNewCard(prev => ({ ...prev, numero: e.target.value }))} className="rp-input rp-input-pill" placeholder="1234 5678 9012 3456" />
                </div>
                <div className="rp-payment-row">
                  <div className="rp-field rp-field-half">
                    <label>Date d'expiration</label>
                    <div className="rp-expiry-row">
                      <input type="text" value={newCard.mois} onChange={e => setNewCard(prev => ({ ...prev, mois: e.target.value }))} className="rp-input rp-input-pill" placeholder="MM" maxLength={2} />
                      <span className="rp-time-sep">/</span>
                      <input type="text" value={newCard.annee} onChange={e => setNewCard(prev => ({ ...prev, annee: e.target.value }))} className="rp-input rp-input-pill" placeholder="AA" maxLength={2} />
                    </div>
                  </div>
                  <div className="rp-field rp-field-half">
                    <label>Cryptogramme visuel</label>
                    <input type="text" value={newCard.cvv} onChange={e => setNewCard(prev => ({ ...prev, cvv: e.target.value }))} className="rp-input rp-input-pill" placeholder="CVV" maxLength={4} />
                  </div>
                </div>
                <div className="rp-toggle-row">
                  <div className={`rp-toggle ${newCard.defaut ? 'active' : ''}`} onClick={() => setNewCard(prev => ({ ...prev, defaut: !prev.defaut }))}>
                    <div className="rp-toggle-knob" />
                  </div>
                  <span>Choisir ce moyen de paiement comme carte par défaut</span>
                </div>
                <button className="rp-btn rp-btn-orange rp-btn-full" onClick={() => {
                  if (newCard.titulaire && newCard.numero) {
                    setRestaurant(prev => ({
                      ...prev,
                      modePaiement: [...prev.modePaiement, {
                        id: Date.now(),
                        type: 'Carte',
                        details: `Card **** **** **** **${newCard.numero.slice(-4)}`,
                        statut: 'Valide',
                        expire: `${newCard.mois}/${newCard.annee}`,
                        defaut: newCard.defaut,
                      }]
                    }))
                    setNewCard({ titulaire: '', numero: '', mois: '', annee: '', cvv: '', defaut: false })
                    setShowAddPaymentPopup(false)
                  }
                }}>Enregistrer</button>
              </div>
            </div>
          )}
        </div>
      )}

      {factureSubTab === 'facturation_info' && (
        <div className="rp-facture-section">
          <p className="rp-facture-desc">Vos informations de facturation peuvent être différentes des informations indiqué sur votre formulaire profil. Les informations de facturations apparaissement sur la factures</p>
          <div className="rp-two-col">
            <div className="rp-col-left">
              <div className="rp-field">
                <label>Prénom et nom</label>
                <input type="text" value={restaurant.facturation.prenom} onChange={e => handleNestedChange('facturation.prenom', e.target.value)} className="rp-input rp-input-pill" />
              </div>
              <div className="rp-field">
                <label>Nom de l'entreprise</label>
                <input type="text" value={restaurant.facturation.entreprise} onChange={e => handleNestedChange('facturation.entreprise', e.target.value)} className="rp-input rp-input-pill" />
              </div>
            </div>
            <div className="rp-col-right">
              <div className="rp-field">
                <label>Adresse postale</label>
                <input type="text" value={restaurant.facturation.adressePostale} onChange={e => handleNestedChange('facturation.adressePostale', e.target.value)} className="rp-input rp-input-pill" />
              </div>
              <div className="rp-field">
                <div className="rp-detail-item" style={{ marginBottom: 12 }}>
                  {renderPurpleCheckbox(restaurant.facturation.hasTVA, () => handleNestedChange('facturation.hasTVA', !restaurant.facturation.hasTVA))}
                  <span>J'ai un numéro de TVA</span>
                </div>
                {restaurant.facturation.hasTVA && (
                  <input type="text" value={restaurant.facturation.tvaNumber} onChange={e => handleNestedChange('facturation.tvaNumber', e.target.value)} className="rp-input rp-input-pill" placeholder="Numéro de TVA" />
                )}
              </div>
            </div>
          </div>

          <div className="rp-detail-item" style={{ marginTop: 20, marginBottom: 12 }}>
            {renderPurpleCheckbox(restaurant.facturation.autreEmail, () => handleNestedChange('facturation.autreEmail', !restaurant.facturation.autreEmail))}
            <span>Je souhaite recevoir les factures sur une autre adresse email également.</span>
          </div>
          {restaurant.facturation.autreEmail && (
            <div className="rp-field" style={{ maxWidth: 500 }}>
              <label>Autre adresse email de facturation</label>
              <input type="email" value={restaurant.facturation.autreEmailAddress} onChange={e => handleNestedChange('facturation.autreEmailAddress', e.target.value)} className="rp-input rp-input-pill" />
            </div>
          )}

          <div className="rp-facture-actions">
            <button className="rp-btn rp-btn-purple" onClick={handleSave}>Enregistrer</button>
          </div>
        </div>
      )}

      {factureSubTab === 'historique' && (
        <div className="rp-facture-section">
          <h3 className="rp-section-title-sm">Mes Factures</h3>
          <div className="rp-historique-filters">
            <select className="rp-input rp-input-pill rp-select rp-filter-select">
              <option>Statut</option>
              <option>payée</option>
              <option>en cours de transfert</option>
              <option>payée par Giveats</option>
            </select>
            <select className="rp-input rp-input-pill rp-select rp-filter-select">
              <option>Par mois</option>
              {['Janvier','Février','Mars','Avril','Mai','Juin','Juillet','Août','Septembre','Octobre','Novembre','Décembre'].map(m => (
                <option key={m}>{m}</option>
              ))}
            </select>
            <select className="rp-input rp-input-pill rp-select rp-filter-select">
              <option>Par an</option>
              <option>2023</option>
              <option>2024</option>
              <option>2025</option>
            </select>
            <div className="rp-search-input-wrap">
              <Search size={16} className="rp-search-icon" />
              <input type="text" className="rp-input rp-input-pill rp-search-input" placeholder="Entrer numéro de facture" />
            </div>
          </div>

          <table className="rp-facture-table">
            <thead>
              <tr>
                <th></th>
                <th>N° Facture</th>
                <th>Date</th>
                <th>Total</th>
                <th>Statut</th>
                <th>Export</th>
              </tr>
            </thead>
            <tbody>
              {restaurant.factures.map((facture, i) => (
                <tr key={i}>
                  <td>{renderPurpleCheckbox(facture.selected, () => toggleFactureSelected(i))}</td>
                  <td>{facture.id}</td>
                  <td>{facture.date}</td>
                  <td>{facture.total}</td>
                  <td><span className={getStatusClass(facture.statut)}>{facture.statut}</span></td>
                  <td><button className="rp-export-btn"><FileText size={16} /></button></td>
                </tr>
              ))}
            </tbody>
          </table>

          <div className="rp-facture-actions">
            <button className="rp-btn rp-btn-purple">
              <Download size={16} /> Télécharger ({selectedFacturesCount})
            </button>
          </div>
        </div>
      )}
    </div>
  )

  const renderContent = () => {
    switch (activeTab) {
      case 'etablissement': return renderEtablissement()
      case 'horaires': return renderHoraires()
      case 'commandes': return renderCommandes()
      case 'infos': return renderInfosPratiques()
      case 'equipe': return renderEquipe()
      case 'feedback': return renderFeedback()
      case 'paiement': return renderPaiement()
      case 'facture': return renderFacture()
      default: return null
    }
  }

  return (
    <div className="rp-page">
      {saved && (
        <div className="rp-toast">
          <Check size={16} />
          Vos modifications ont bien été enregistrées !
          <button className="rp-toast-close" onClick={() => setSaved(false)}><X size={14} /></button>
        </div>
      )}

      <div className="rp-tabs-bar">
        <div className="rp-tabs-scroll">
          {TABS.map(tab => (
            <button
              key={tab.key}
              className={`rp-tab ${activeTab === tab.key ? 'active' : ''}`}
              onClick={() => setActiveTab(tab.key)}
            >
              {tab.label}
            </button>
          ))}
        </div>
      </div>

      <div className="rp-content-area">
        {renderContent()}
      </div>

      <div className="rp-save-bar">
        <button className="rp-btn rp-btn-save" onClick={handleSave}>
          Enregistrer les modifications
        </button>
      </div>
    </div>
  )
}

export default RestaurantPage