import React, { useState, useEffect, useCallback, useRef } from 'react'
import {
  UtensilsCrossed, Plus, Edit2, Trash2, ChevronLeft, ChevronRight,
  Check, Upload, GripVertical, Layers, Tag, Clock,
  AlertTriangle, Copy, Eye, X, Search,
  ChevronDown, Sun, Package, ArrowUpDown, Filter
} from 'lucide-react'
import * as menusApi from '../services/menusService'
import { sampleMenus, sampleCategories, sampleDishes, sampleSupplements, sampleSuppGroups } from '../data/sampleMenus'
import './MenusPage.css'

const STEPS = [
  { id: 'overview', label: "Vue d'ensemble" },
  { id: 'menu', label: 'Menus' },
  { id: 'categories', label: 'Catégories' },
  { id: 'dishes', label: 'Plats / suppléments' },
  { id: 'groups', label: 'Groupes extras & suppléments' },
]

const getCatMenuIds = (cat) => cat.menuIds || (cat.menuId ? [cat.menuId] : [])

const DAYS = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche']
const DAYS_SHORT = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim']

const TIME_OPTIONS = (() => {
  const opts = []
  for (let h = 0; h < 24; h++) {
    for (let m = 0; m < 60; m += 30) {
      opts.push(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`)
    }
  }
  return opts
})()

const ALLERGENS = [
  'Gluten', 'Crustacés', 'Œufs', 'Poisson', 'Arachides',
  'Soja', 'Lait', 'Fruits à coque', 'Céleri', 'Moutarde',
  'Sésame', 'Sulfites', 'Lupin', 'Mollusques',
]

const SUMMER_MONTHS = ['Mai', 'Juin', 'Juillet', 'Août', 'Septembre']
const DIET_OPTIONS = ['Halal', 'Vegan', 'Végétarien', 'Sans gluten', 'Kasher']
const ITEM_TYPES = ['Entrée', 'Plat', 'Dessert', 'Boisson']

function MenusPage() {
  const [activeStep, setActiveStep] = useState('overview')
  const [loading, setLoading] = useState(true)

  const [menus, setMenus] = useState([])
  const [categories, setCategories] = useState([])
  const [dishes, setDishes] = useState([])
  const [supplements, setSupplements] = useState([])
  const [suppGroups, setSuppGroups] = useState([])

  const [editingMenu, setEditingMenu] = useState(null)
  const [editingCategory, setEditingCategory] = useState(null)
  const [editingDish, setEditingDish] = useState(null)
  const [editingSupplement, setEditingSupplement] = useState(null)
  const [editingGroup, setEditingGroup] = useState(null)

  const [deleteConfirm, setDeleteConfirm] = useState(null)
  const [selectedMenuId, setSelectedMenuId] = useState(null)
  const [selectedCategoryId, setSelectedCategoryId] = useState(null)
  const [dishExtrasView, setDishExtrasView] = useState(null)
  const [conditionEditorView, setConditionEditorView] = useState(null)
  const [savedConditions, setSavedConditions] = useState([])
  const [savedConditionPricesMap, setSavedConditionPricesMap] = useState({})

  const fileInputRef = useRef(null)

  const [toasts, setToasts] = useState([])
  const addToast = useCallback((message, type = 'success') => {
    const id = Date.now() + Math.random()
    setToasts(prev => [...prev, { id, message, type }])
    setTimeout(() => setToasts(prev => prev.filter(t => t.id !== id)), 4000)
  }, [])

  const loadData = useCallback(async () => {
    setLoading(true)
    try {
      const [menusRes, catsRes, dishesRes, suppRes, groupsRes] = await Promise.all([
        menusApi.fetchMenus(),
        menusApi.fetchCategories(),
        menusApi.fetchDishes(),
        menusApi.fetchSupplements(),
        menusApi.fetchSupplementGroups(),
      ])

      const extract = (res, mapper) => {
        const list = menusApi.extractList(res)
        return list.map(mapper)
      }

      const apiMenus = extract(menusRes, menusApi.mapApiMenu)
      const apiCats = extract(catsRes, menusApi.mapApiCategory)
      const apiDishes = extract(dishesRes, menusApi.mapApiDish)
      const apiSupps = extract(suppRes, menusApi.mapApiSupplement)
      const apiGroups = extract(groupsRes, menusApi.mapApiSupplementGroup)

      setMenus(apiMenus.length > 0 ? apiMenus : sampleMenus)
      setCategories(apiCats.length > 0 ? apiCats : sampleCategories)
      setDishes(apiDishes.length > 0 ? apiDishes : sampleDishes)
      setSupplements(apiSupps.length > 0 ? apiSupps : sampleSupplements)
      setSuppGroups(apiGroups.length > 0 ? apiGroups : sampleSuppGroups)
    } catch (err) {
      console.error('[Menus] Load error:', err)
      setMenus(sampleMenus)
      setCategories(sampleCategories)
      setDishes(sampleDishes)
      setSupplements(sampleSupplements)
      setSuppGroups(sampleSuppGroups)
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => { loadData() }, [loadData])

  const handleDeleteConfirm = async () => {
    if (!deleteConfirm) return
    if (deleteConfirm.type === 'menu') {
      const m = menus.find(x => x.id === deleteConfirm.id)
      if (m?._default) { setDeleteConfirm(null); addToast('Les menus par défaut ne peuvent pas être supprimés', 'error'); return }
    }
    if (deleteConfirm.type === 'category') {
      const c = categories.find(x => x.id === deleteConfirm.id)
      if (c?._default) { setDeleteConfirm(null); addToast('Les catégories par défaut ne peuvent pas être supprimées', 'error'); return }
    }
    const { type, id, apiId } = deleteConfirm
    try {
      if (apiId) {
        if (type === 'menu') await menusApi.deleteMenu(apiId)
        else if (type === 'category') await menusApi.deleteCategory(apiId)
        else if (type === 'dish') await menusApi.deleteDish(apiId)
        else if (type === 'supplement') await menusApi.deleteSupplement(apiId)
        else if (type === 'group') await menusApi.deleteSupplementGroup(apiId)
      }
      if (type === 'menu') setMenus(p => p.filter(m => m.id !== id))
      else if (type === 'category') setCategories(p => p.filter(c => c.id !== id))
      else if (type === 'dish') setDishes(p => p.filter(d => d.id !== id))
      else if (type === 'supplement') setSupplements(p => p.filter(s => s.id !== id))
      else if (type === 'group') setSuppGroups(p => p.filter(g => g.id !== id))
    } catch (err) {
      console.error('[Menus] Delete error:', err)
    }
    setDeleteConfirm(null)
    addToast('Élément supprimé avec succès')
  }

  const saveMenu = async (menuData) => {
    try {
      const payload = menusApi.buildMenuPayload(menuData)
      if (menuData.apiId) {
        const res = await menusApi.updateMenu(menuData.apiId, payload)
        if (res.ok) setMenus(p => p.map(m => m.apiId === menuData.apiId ? { ...m, ...menuData } : m))
      } else {
        const res = await menusApi.createMenu(payload)
        if (res.ok && res.data) {
          setMenus(p => [...p, menusApi.mapApiMenu(res.data)])
        } else {
          setMenus(p => [...p, { ...menuData, id: `local-${Date.now()}`, _source: 'local' }])
        }
      }
    } catch (err) {
      console.error('[Menus] Save menu error:', err)
      setMenus(p => [...p, { ...menuData, id: `local-${Date.now()}`, _source: 'local' }])
    }
    setEditingMenu(null)
    addToast('Menu enregistré avec succès')
  }

  const saveCategory = async (catData) => {
    try {
      const payload = menusApi.buildCategoryPayload(catData)
      if (catData.apiId) {
        const res = await menusApi.updateCategory(catData.apiId, payload)
        if (res.ok) setCategories(p => p.map(c => c.apiId === catData.apiId ? { ...c, ...catData } : c))
      } else {
        const res = await menusApi.createCategory(payload)
        if (res.ok && res.data) {
          setCategories(p => [...p, menusApi.mapApiCategory(res.data)])
        } else {
          setCategories(p => [...p, { ...catData, id: `local-${Date.now()}`, _source: 'local' }])
        }
      }
    } catch (err) {
      console.error('[Menus] Save category error:', err)
      setCategories(p => [...p, { ...catData, id: `local-${Date.now()}`, _source: 'local' }])
    }
    setEditingCategory(null)
    addToast('Catégorie enregistrée avec succès')
  }

  const saveDish = async (dishData) => {
    const catIds = dishData.categorieIds || (dishData.categorieId ? [dishData.categorieId] : [])
    const enriched = { ...dishData, categorieIds: catIds, categorieId: catIds[0] || dishData.categorieId || '' }
    try {
      const payload = menusApi.buildDishPayload(enriched)
      if (enriched.apiId) {
        const res = await menusApi.updateDish(enriched.apiId, payload)
        if (res.ok) {
          setDishes(p => p.map(d => d.apiId === enriched.apiId ? { ...d, ...enriched } : d))
          if (enriched._imageFile) {
            try { await menusApi.uploadDishImage(enriched.apiId, enriched._imageFile) } catch {}
          }
        }
      } else {
        const res = await menusApi.createDish(payload)
        if (res.ok && res.data) {
          const mapped = menusApi.mapApiDish(res.data)
          setDishes(p => [...p, { ...mapped, categorieId: enriched.categorieId, categorieIds: catIds }])
          if (enriched._imageFile && mapped.apiId) {
            try { await menusApi.uploadDishImage(mapped.apiId, enriched._imageFile) } catch {}
          }
        } else {
          setDishes(p => [...p, { ...enriched, id: `local-${Date.now()}`, _source: 'local' }])
        }
      }
    } catch (err) {
      console.error('[Menus] Save dish error:', err)
      setDishes(p => [...p, { ...enriched, id: `local-${Date.now()}`, _source: 'local' }])
    }
    setEditingDish(null)
    addToast('Plat enregistré avec succès')
  }

  const saveSupplement = async (suppData) => {
    try {
      const payload = menusApi.buildSupplementPayload(suppData)
      if (suppData.apiId) {
        const res = await menusApi.updateSupplement(suppData.apiId, payload)
        if (res.ok) setSupplements(p => p.map(s => s.apiId === suppData.apiId ? { ...s, ...suppData } : s))
      } else {
        const res = await menusApi.createSupplement(payload)
        if (res.ok && res.data) {
          setSupplements(p => [...p, menusApi.mapApiSupplement(res.data)])
        } else {
          setSupplements(p => [...p, { ...suppData, id: `local-${Date.now()}`, _source: 'local' }])
        }
      }
    } catch (err) {
      console.error('[Menus] Save supplement error:', err)
      setSupplements(p => [...p, { ...suppData, id: `local-${Date.now()}`, _source: 'local' }])
    }
    setEditingSupplement(null)
    addToast('Supplément enregistré avec succès')
  }

  const saveGroup = async (groupData) => {
    try {
      const payload = menusApi.buildSupplementGroupPayload(groupData)
      if (groupData.apiId) {
        const res = await menusApi.updateSupplementGroup(groupData.apiId, payload)
        if (res.ok) setSuppGroups(p => p.map(g => g.apiId === groupData.apiId ? { ...g, ...groupData } : g))
      } else {
        const res = await menusApi.createSupplementGroup(payload)
        if (res.ok && res.data) {
          setSuppGroups(p => [...p, menusApi.mapApiSupplementGroup(res.data)])
        } else {
          setSuppGroups(p => [...p, { ...groupData, id: `local-${Date.now()}`, _source: 'local' }])
        }
      }
    } catch (err) {
      console.error('[Menus] Save group error:', err)
      setSuppGroups(p => [...p, { ...groupData, id: `local-${Date.now()}`, _source: 'local' }])
    }
    setEditingGroup(null)
    addToast('Groupe enregistré avec succès')
  }

  const newMenuDefaults = { nom: '', description: '', actif: true, categorieIds: [], jours: [...DAYS], heureDebut: '12:00', heureFin: '15:00', types: ['livraison_emporter', 'sur_place'] }
  const newCatDefaults = { nom: '', description: '', actif: true }
  const newDishDefaults = { nom: '', description: '', prix: 0, actif: true, disponible: true, allergenes: [] }
  const newSuppDefaults = { nom: '', description: '', prix: 0, actif: true }
  const newGroupDefaults = { nom: '', description: '', type: 'multiple', obligatoire: false, min: 0, max: null, actif: true, supplementIds: [], platIds: [] }

  const renderStepper = () => (
    <div className="mp-stepper">
      <div className="mp-stepper-tabs-center">
        {STEPS.map((step) => (
          <button
            key={step.id}
            className={`mp-stepper-tab ${activeStep === step.id ? 'active' : ''}`}
            onClick={() => {
              setActiveStep(step.id)
              setSelectedMenuId(null)
              setSelectedCategoryId(null)
            }}
          >
            {step.label}
          </button>
        ))}
      </div>
      <div className="mp-stepper-right">
        <button className="mp-preview-btn">
          <Eye size={14} /> voir un aperçu
        </button>
        <span className="mp-help-link">aide</span>
      </div>
    </div>
  )

  const renderContent = () => {
    if (loading) {
      return <div className="mp-loading"><div className="mp-spinner"></div><span>Chargement des données...</span></div>
    }

    if (editingMenu !== null) return <MenuForm menu={editingMenu} onSave={saveMenu} onCancel={() => setEditingMenu(null)} categories={categories} onDelete={(m) => { setDeleteConfirm({ type: 'menu', id: m.id, apiId: m.apiId }); setEditingMenu(null) }} />
    if (editingCategory !== null) return <CategoryForm category={editingCategory} onSave={saveCategory} onCancel={() => setEditingCategory(null)} menus={menus} dishes={dishes} categories={categories} onEditDish={(dish) => setEditingDish(dish)} onDeleteDish={(dish) => setDeleteConfirm({ type: 'dish', id: dish.id, apiId: dish.apiId })} />

    if (conditionEditorView) return <ConditionEditorPage
      dishName={conditionEditorView.dishName}
      dishId={conditionEditorView.dishId}
      suppGroups={suppGroups}
      supplements={supplements}
      existingConditions={savedConditions}
      existingPricesMap={savedConditionPricesMap}
      onBack={() => setConditionEditorView(null)}
      onSave={(data) => {
        if (data) {
          const mergedConditions = [...savedConditions]
          ;(data.conditions || []).forEach(newCond => {
            if (!mergedConditions.find(c => c.id === newCond.id)) {
              mergedConditions.push(newCond)
            }
          })
          setSavedConditions(mergedConditions)

          const mergedPrices = JSON.parse(JSON.stringify(savedConditionPricesMap))
          const newPrices = data.conditionPricesMap || {}
          Object.keys(newPrices).forEach(suppId => {
            if (!mergedPrices[suppId]) mergedPrices[suppId] = {}
            Object.keys(newPrices[suppId]).forEach(condId => {
              mergedPrices[suppId][condId] = { ...(mergedPrices[suppId][condId] || {}), ...newPrices[suppId][condId] }
            })
          })
          setSavedConditionPricesMap(mergedPrices)
        }
        setConditionEditorView(null)
      }}
    />
    if (dishExtrasView) return <DishExtrasPage
      dishName={dishExtrasView.dishName}
      dishId={dishExtrasView.dishId}
      suppGroups={suppGroups}
      supplements={supplements}
      conditions={savedConditions}
      conditionPricesMap={savedConditionPricesMap}
      onBack={() => setDishExtrasView(null)}
      onSave={() => setDishExtrasView(null)}
      onEditCondition={() => setConditionEditorView({ dishId: dishExtrasView.dishId, dishName: dishExtrasView.dishName })}
      onUpdateConditionPrice={(suppId, condId, compId, value) => {
        setSavedConditionPricesMap(prev => {
          const updated = JSON.parse(JSON.stringify(prev))
          if (!updated[suppId]) updated[suppId] = {}
          if (!updated[suppId][condId]) updated[suppId][condId] = {}
          updated[suppId][condId][compId] = parseFloat(value) || 0
          return updated
        })
      }}
      onRemoveConditionComponent={(suppId, condId, compId) => {
        setSavedConditionPricesMap(prev => {
          const updated = JSON.parse(JSON.stringify(prev))
          if (updated[suppId]?.[condId]) {
            delete updated[suppId][condId][compId]
            if (Object.keys(updated[suppId][condId]).length === 0) {
              delete updated[suppId][condId]
            }
            if (Object.keys(updated[suppId]).length === 0) {
              delete updated[suppId]
            }
          }
          return updated
        })
      }}
    />

    if (editingDish !== null) return <DishForm dish={editingDish} onSave={saveDish} onCancel={() => setEditingDish(null)} categories={categories} onEditExtras={(dish) => setDishExtrasView({ dishId: dish.apiId || dish.id || 'new', dishName: dish.nom || 'Nouveau plat' })} />
    if (editingSupplement !== null) return <SupplementForm supplement={editingSupplement} onSave={saveSupplement} onCancel={() => setEditingSupplement(null)} groups={suppGroups} categories={categories} />
    if (editingGroup !== null) return <GroupForm group={editingGroup} onSave={saveGroup} onCancel={() => setEditingGroup(null)} supplements={supplements} dishes={dishes} groups={suppGroups} />

    if (selectedMenuId) {
      const menu = menus.find(m => String(m.id) === String(selectedMenuId) || String(m.apiId) === String(selectedMenuId))
      return <MenuDetailView
        menu={menu}
        categories={categories}
        dishes={dishes}
        onBack={() => setSelectedMenuId(null)}
        onEditMenu={() => setEditingMenu(menu)}
        onAddCategory={() => { setEditingCategory({ ...newCatDefaults, menuId: menu?.apiId || menu?.id }) }}
        onEditCategory={(cat) => setEditingCategory(cat)}
        onDeleteCategory={(cat) => setDeleteConfirm({ type: 'category', id: cat.id, apiId: cat.apiId })}
        onSelectCategory={(catId) => { setSelectedCategoryId(catId); setActiveStep('dishes') }}
        onAddDish={(catId) => { setEditingDish({ ...newDishDefaults, categorieId: catId }) }}
        onUpdateCategories={(newCats) => setCategories(newCats)}
      />
    }

    if (selectedCategoryId && activeStep === 'dishes') {
      const cat = categories.find(c => String(c.id) === String(selectedCategoryId) || String(c.apiId) === String(selectedCategoryId))
      const catDishes = dishes.filter(d => {
        const dCatIds = d.categorieIds || (d.categorieId ? [d.categorieId] : [])
        return dCatIds.some(cid => String(cid) === String(selectedCategoryId) || String(cid) === String(cat?.apiId))
      })
      return <CategoryDishesView
        category={cat}
        dishes={catDishes}
        onBack={() => { setSelectedCategoryId(null); setActiveStep('categories') }}
        onAddDish={() => { setEditingDish({ ...newDishDefaults, categorieId: cat?.apiId || cat?.id }) }}
        onEditDish={(dish) => setEditingDish(dish)}
        onDeleteDish={(dish) => setDeleteConfirm({ type: 'dish', id: dish.id, apiId: dish.apiId })}
      />
    }

    switch (activeStep) {
      case 'overview': return <OverviewStep menus={menus} categories={categories} dishes={dishes} supplements={supplements} suppGroups={suppGroups} onSelectMenu={(id) => setSelectedMenuId(id)} onAddMenu={() => setEditingMenu(newMenuDefaults)} onDeleteMenu={(m) => setDeleteConfirm({ type: 'menu', id: m.id, apiId: m.apiId })} onEditMenu={(m) => setEditingMenu(m)} onUpdateCategories={(cats) => setCategories(cats)} onUpdateDishes={(d) => setDishes(d)} />
      case 'menu': return <MenusListStep menus={menus} categories={categories} onAdd={() => setEditingMenu(newMenuDefaults)} onEdit={(m) => setEditingMenu(m)} onDelete={(m) => setDeleteConfirm({ type: 'menu', id: m.id, apiId: m.apiId })} onSelect={(id) => setSelectedMenuId(id)} onToggleOnline={(m) => { setMenus(p => p.map(x => x.id === m.id ? { ...x, actif: !x.actif } : x)); addToast(m.actif ? 'Menu mis hors ligne' : 'Menu mis en ligne') }} />
      case 'categories': return <CategoriesStep categories={categories} menus={menus} dishes={dishes} onAdd={() => setEditingCategory(newCatDefaults)} onEdit={(c) => setEditingCategory(c)} onDelete={(c) => setDeleteConfirm({ type: 'category', id: c.id, apiId: c.apiId })} onSelect={(id) => { setSelectedCategoryId(id); setActiveStep('dishes') }} onToggleOnline={(c) => { setCategories(p => p.map(x => x.id === c.id ? { ...x, actif: !x.actif } : x)); addToast(c.actif ? 'Catégorie mise hors ligne' : 'Catégorie mise en ligne') }} />
      case 'dishes': return <DishesAndSupplementsStep dishes={dishes} categories={categories} supplements={supplements} groups={suppGroups} menus={menus} onAddDish={() => setEditingDish(newDishDefaults)} onEditDish={(d) => setEditingDish(d)} onDeleteDish={(d) => setDeleteConfirm({ type: 'dish', id: d.id, apiId: d.apiId })} onAddSupplement={() => setEditingSupplement(newSuppDefaults)} onEditSupplement={(s) => setEditingSupplement(s)} onDeleteSupplement={(s) => setDeleteConfirm({ type: 'supplement', id: s.id, apiId: s.apiId })} onUpdateDishes={(newDishes) => setDishes(newDishes)} />
      case 'groups': return <GroupsStep groups={suppGroups} supplements={supplements} dishes={dishes} onAdd={() => setEditingGroup(newGroupDefaults)} onEdit={(g) => setEditingGroup(g)} onDelete={(g) => setDeleteConfirm({ type: 'group', id: g.id, apiId: g.apiId })} onAddSupplement={() => setEditingSupplement(newSuppDefaults)} onEditSupplement={(s) => setEditingSupplement(s)} onDeleteSupplement={(s) => setDeleteConfirm({ type: 'supplement', id: s.id, apiId: s.apiId })} />
      default: return null
    }
  }

  return (
    <div className="mp-page">
      <div className="mp-toasts-container">
        {toasts.map((t, i) => (
          <div key={t.id} className={`mp-toast mp-toast-${t.type}`} style={{ top: 16 + i * 56 }}>
            {t.type === 'success' && <Check size={16} />}
            {t.type === 'error' && <AlertTriangle size={16} />}
            <span>{t.message}</span>
          </div>
        ))}
      </div>
      {renderStepper()}
      <div className="mp-content">
        {renderContent()}
      </div>
      <input type="file" ref={fileInputRef} style={{ display: 'none' }} accept="image/*" />
      {deleteConfirm && (
        <div className="mp-overlay" onClick={() => setDeleteConfirm(null)}>
          <div className="mp-modal" onClick={e => e.stopPropagation()}>
            <div className="mp-modal-icon"><AlertTriangle size={32} color="#e53935" /></div>
            <h3>Supprimer cet élément ?</h3>
            <p>Cette action est irréversible. Toutes les données associées seront supprimées.</p>
            <div className="mp-modal-actions">
              <button className="mp-btn mp-btn-outline" onClick={() => setDeleteConfirm(null)}>Annuler</button>
              <button className="mp-btn mp-btn-danger" onClick={handleDeleteConfirm}>Supprimer</button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

function OverviewStep({ menus, categories, dishes, supplements, suppGroups, onSelectMenu, onAddMenu, onDeleteMenu, onEditMenu, onUpdateCategories, onUpdateDishes }) {
  const [selectedMenuFilter, setSelectedMenuFilter] = useState('all')
  const [expandedCats, setExpandedCats] = useState({})
  const [dropdownOpen, setDropdownOpen] = useState(false)
  const [channelLivraison, setChannelLivraison] = useState(true)
  const [channelSurPlace, setChannelSurPlace] = useState(true)
  const [onlineFilter, setOnlineFilter] = useState(false)
  const [dragCatIdx, setDragCatIdx] = useState(null)
  const [dragDishData, setDragDishData] = useState(null)

  const allCategories = categories

  const filteredByMenu = selectedMenuFilter === 'all'
    ? allCategories
    : allCategories.filter(c => {
        if (c._default) return true
        return getCatMenuIds(c).some(mid => String(mid) === String(selectedMenuFilter))
      })

  const filteredCategories = filteredByMenu.filter(c => {
    if (c._default) {
      if (channelLivraison && !channelSurPlace) return c.channel === 'livraison_emporter'
      if (channelSurPlace && !channelLivraison) return c.channel === 'sur_place'
      return true
    }
    const ch = c.channel || 'sur_place'
    if (channelLivraison && channelSurPlace) return true
    if (channelLivraison && !channelSurPlace) return ch === 'livraison_emporter'
    if (channelSurPlace && !channelLivraison) return ch === 'sur_place'
    return true
  }).filter(c => {
    if (!onlineFilter) return true
    const catMenuIds = getCatMenuIds(c)
    if (catMenuIds.length === 0) return false
    return catMenuIds.some(mid => {
      const menu = menus.find(m => String(m.id) === String(mid) || String(m.apiId) === String(mid))
      return menu && menu.actif
    })
  })

  const selectedMenu = menus.find(m => String(m.id) === String(selectedMenuFilter) || String(m.apiId) === String(selectedMenuFilter))

  const toggleCat = (catId) => {
    setExpandedCats(prev => ({ ...prev, [catId]: !prev[catId] }))
  }

  const expandAll = () => {
    const all = {}
    filteredCategories.forEach(cat => { all[cat.apiId || cat.id] = true })
    setExpandedCats(all)
  }
  const collapseAll = () => setExpandedCats({})

  const canDrag = (channelLivraison && !channelSurPlace) || (!channelLivraison && channelSurPlace)

  const handleCatDragStart = (idx) => {
    if (canDrag && !filteredCategories[idx]?._default) setDragCatIdx(idx)
  }
  const handleCatDragOver = (e) => { if (canDrag) e.preventDefault() }
  const handleCatDrop = (targetIdx) => {
    if (filteredCategories[targetIdx]?._default) return
    if (!canDrag || dragCatIdx === null || dragCatIdx === targetIdx) return
    const arr = [...filteredCategories]
    const [moved] = arr.splice(dragCatIdx, 1)
    arr.splice(targetIdx, 0, moved)
    const filteredIds = new Set(filteredCategories.map(c => c.id))
    const result = []
    let fi = 0
    for (let i = 0; i < categories.length; i++) {
      if (filteredIds.has(categories[i].id)) {
        result.push(arr[fi++])
      } else {
        result.push(categories[i])
      }
    }
    if (onUpdateCategories) onUpdateCategories(result)
    setDragCatIdx(null)
  }

  const handleDishDragStart = (catId, dishIdx) => { if (canDrag) setDragDishData({ catId, idx: dishIdx }) }
  const handleDishDragOver = (e) => { if (canDrag) e.preventDefault() }
  const handleDishDrop = (catId, targetIdx) => {
    if (!canDrag || !dragDishData || dragDishData.catId !== catId || dragDishData.idx === targetIdx) return
    const cat = filteredCategories.find(c => (c.apiId || c.id) === catId)
    if (!cat) return
    const catDishes = dishes.filter(d =>
      String(d.categorieId) === String(cat.apiId) || String(d.categorieId) === String(cat.id)
    )
    const arr = [...catDishes]
    const [moved] = arr.splice(dragDishData.idx, 1)
    arr.splice(targetIdx, 0, moved)
    const movedIds = new Set(arr.map(d => d.id))
    const newDishes = dishes.filter(d => !movedIds.has(d.id)).concat(arr)
    if (onUpdateDishes) onUpdateDishes(newDishes)
    setDragDishData(null)
  }

  const getMenuDisplayName = (menu) => {
    const types = menu.types || []
    const typeLabel = types.includes('sur_place') && types.includes('livraison_emporter')
      ? '(Sur place / Livraison / À emporter)'
      : types.includes('sur_place') ? '(Sur place)'
      : types.includes('livraison_emporter') ? '(Livraison / À emporter)'
      : ''
    return `${menu.nom} ${typeLabel}`
  }

  const dropdownOptions = [
    { value: 'all', label: 'Tous les Menus' },
    ...menus.map(m => ({ value: m.apiId || m.id, label: getMenuDisplayName(m) })),
  ]

  const selectedLabel = dropdownOptions.find(o => String(o.value) === String(selectedMenuFilter))?.label || 'Tous les Menus'

  return (
    <div className="mp-overview">
      <div className="mp-overview-header">
        <h2>Vue d'ensemble</h2>
        <button className="mp-btn mp-btn-cta-orange" onClick={onAddMenu}>
          <Plus size={16} /> Ajouter un menu
        </button>
      </div>

      <div className="mp-overview-toolbar">
        <div className="mp-dropdown" onClick={() => setDropdownOpen(!dropdownOpen)}>
          <span className="mp-dropdown-label">{selectedLabel}</span>
          <ChevronDown size={16} className={`mp-dropdown-arrow ${dropdownOpen ? 'open' : ''}`} />
          {dropdownOpen && (
            <div className="mp-dropdown-list" onClick={e => e.stopPropagation()}>
              {dropdownOptions.map(opt => (
                <div
                  key={opt.value}
                  className={`mp-dropdown-item ${String(selectedMenuFilter) === String(opt.value) ? 'selected' : ''}`}
                  onClick={() => { setSelectedMenuFilter(opt.value); setDropdownOpen(false) }}
                >
                  {opt.label}
                  {String(selectedMenuFilter) === String(opt.value) && <Check size={14} />}
                </div>
              ))}
            </div>
          )}
        </div>

        <div className="mp-horaires-group">
          <Clock size={14} />
          <span className="mp-horaires-label">Horaires du menu</span>
          {selectedMenu && <span className="mp-horaires-edit" onClick={() => onEditMenu(selectedMenu)}>Éditer</span>}
        </div>

        <div className="mp-type-toggles">
          <label className="mp-checkbox-label">
            <input type="checkbox" checked={channelLivraison} onChange={e => setChannelLivraison(e.target.checked)} />
            <span>Livraison / à emporter</span>
          </label>
          <label className="mp-checkbox-label">
            <input type="checkbox" checked={channelSurPlace} onChange={e => setChannelSurPlace(e.target.checked)} />
            <span>Sur place</span>
          </label>
        </div>

        <label className="mp-checkbox-label mp-online-filter">
          <input type="checkbox" checked={onlineFilter} onChange={e => setOnlineFilter(e.target.checked)} />
          <span>Menus en ligne</span>
        </label>
      </div>

      <div className="mp-overview-actions-row">
        <span className="mp-edit-link" onClick={expandAll}>Tout déplier</span>
        <span style={{ color: '#ccc' }}>|</span>
        <span className="mp-edit-link" onClick={collapseAll}>Tout replier</span>
        {!canDrag && (channelLivraison && channelSurPlace) && (
          <span className="mp-drag-hint">Sélectionnez un seul canal pour réorganiser</span>
        )}
      </div>

      <div className="mp-category-list">
        {filteredCategories.map((cat, catIdx) => {
          const catId = cat.apiId || cat.id
          const isExpanded = expandedCats[catId]
          const isDefault = cat._default || cat.parDefaut
          const catDishes = isDefault ? [] : dishes.filter(d =>
            String(d.categorieId) === String(cat.apiId) || String(d.categorieId) === String(cat.id)
          )
          const displayName = isDefault
            ? `${cat.nom} ${cat.typeLabel || ''}`
            : cat.nom

          return (
            <div key={catId} className={`mp-cat-row ${isExpanded ? 'expanded' : ''}`}
              draggable={canDrag && !isDefault}
              onDragStart={() => handleCatDragStart(catIdx)}
              onDragOver={handleCatDragOver}
              onDrop={() => handleCatDrop(catIdx)}
            >
              <div className="mp-cat-header" onClick={() => toggleCat(catId)}>
                <GripVertical size={16} className={`mp-drag ${canDrag && !isDefault ? 'active' : ''}`} />
                <ChevronRight size={16} className={`mp-cat-chevron ${isExpanded ? 'rotated' : ''}`} />
                <span className="mp-cat-name">{displayName}</span>
                {isDefault && <span className="mp-cat-default-badge">par défaut</span>}
                <span className="mp-cat-count">{catDishes.length} plat{catDishes.length !== 1 ? 's' : ''}</span>
              </div>
              {isExpanded && (
                <div className="mp-cat-dishes">
                  {isDefault || catDishes.length === 0 ? (
                    <div className="mp-cat-empty">Aucun plat dans cette catégorie</div>
                  ) : (
                    catDishes.map((dish, dishIdx) => (
                      <div key={dish.id} className="mp-cat-dish"
                        draggable={canDrag}
                        onDragStart={() => handleDishDragStart(catId, dishIdx)}
                        onDragOver={handleDishDragOver}
                        onDrop={() => handleDishDrop(catId, dishIdx)}
                      >
                        <GripVertical size={14} className={`mp-drag ${canDrag ? 'active' : ''}`} />
                        <div className="mp-cat-dish-thumb">
                          {dish.image ? <img src={dish.image} alt="" /> : <UtensilsCrossed size={14} color="#aaa" />}
                        </div>
                        <span className="mp-cat-dish-name">{dish.nom}</span>
                        <span className="mp-cat-dish-price">{Number(dish.prix).toFixed(2)} €</span>
                      </div>
                    ))
                  )}
                </div>
              )}
            </div>
          )
        })}
      </div>

      {menus.length === 0 && (
        <div className="mp-empty">
          <div className="mp-empty-icon"><UtensilsCrossed size={32} color="#700CBF" /></div>
          <h3>Aucun menu créé</h3>
          <p>Commencez par créer votre premier menu pour organiser vos plats.</p>
          <button className="mp-btn mp-btn-cta-orange" onClick={onAddMenu}>
            <Plus size={16} /> Créer un menu
          </button>
        </div>
      )}
    </div>
  )
}

function MenusListStep({ menus, categories, onAdd, onEdit, onDelete, onSelect, onToggleOnline }) {
  const [modeFilter, setModeFilter] = useState('all')
  const [searchTerm, setSearchTerm] = useState('')
  const [activeFilter, setActiveFilter] = useState('all')

  const filteredMenus = menus.filter(m => {
    if (searchTerm.trim()) {
      if (!m.nom.toLowerCase().includes(searchTerm.toLowerCase())) return false
    }
    if (activeFilter === 'actif' && !m.actif) return false
    if (activeFilter === 'inactif' && m.actif) return false
    if (modeFilter === 'all') return true
    const types = m.types || []
    if (modeFilter === 'sur_place') return types.includes('sur_place')
    if (modeFilter === 'livraison_emporter') return types.includes('livraison_emporter')
    if (modeFilter === 'both') return types.includes('sur_place') && types.includes('livraison_emporter')
    return true
  })

  return (
    <div>
      <div className="mp-section-header">
        <div>
          <h2 className="mp-section-title">Menus</h2>
          <p className="mp-section-sub">{menus.length} menu{menus.length !== 1 ? 's' : ''} créé{menus.length !== 1 ? 's' : ''}</p>
        </div>
        <button className="mp-btn mp-btn-cta-orange" onClick={onAdd}>
          <Plus size={16} /> Ajouter un menu
        </button>
      </div>

      <div className="mp-search-box" style={{ marginBottom: 12, maxWidth: 400 }}>
        <Search size={16} />
        <input type="text" placeholder="Rechercher un menu..." value={searchTerm} onChange={e => setSearchTerm(e.target.value)} />
        {searchTerm && <X size={14} className="mp-search-clear" onClick={() => setSearchTerm('')} />}
      </div>

      <div className="mp-mode-filter-row">
        <button className={`mp-mode-filter-btn ${modeFilter === 'all' ? 'active' : ''}`} onClick={() => setModeFilter('all')}>Tous</button>
        <button className={`mp-mode-filter-btn ${modeFilter === 'sur_place' ? 'active' : ''}`} onClick={() => setModeFilter('sur_place')}>Sur place</button>
        <button className={`mp-mode-filter-btn ${modeFilter === 'livraison_emporter' ? 'active' : ''}`} onClick={() => setModeFilter('livraison_emporter')}>À emporter / Livraison</button>
        <button className={`mp-mode-filter-btn ${modeFilter === 'both' ? 'active' : ''}`} onClick={() => setModeFilter('both')}>Les deux</button>
      </div>

      <div className="mp-mode-filter-row" style={{ marginTop: 8 }}>
        <button className={`mp-mode-filter-btn ${activeFilter === 'all' ? 'active' : ''}`} onClick={() => setActiveFilter('all')}>Tous</button>
        <button className={`mp-mode-filter-btn ${activeFilter === 'actif' ? 'active' : ''}`} onClick={() => setActiveFilter('actif')}>Actif</button>
        <button className={`mp-mode-filter-btn ${activeFilter === 'inactif' ? 'active' : ''}`} onClick={() => setActiveFilter('inactif')}>Inactif</button>
      </div>

      {filteredMenus.length === 0 ? (
        <div className="mp-empty">
          <div className="mp-empty-icon"><UtensilsCrossed size={32} color="#700CBF" /></div>
          <h3>Aucun menu</h3>
          <p>{menus.length > 0 ? 'Aucun menu ne correspond au filtre sélectionné.' : 'Créez votre premier menu pour commencer à organiser vos plats.'}</p>
          {menus.length === 0 && <button className="mp-btn mp-btn-cta-orange" onClick={onAdd}><Plus size={16} /> Créer un menu</button>}
        </div>
      ) : (
        <div className="mp-cards-grid">
          {filteredMenus.map(menu => {
            const menuCats = categories.filter(c => getCatMenuIds(c).some(mid => String(mid) === String(menu.apiId) || String(mid) === String(menu.id)))
            const types = menu.types || []
            return (
              <div key={menu.id} className="mp-card" onClick={() => onSelect(menu.id)}>
                <div className="mp-card-top">
                  <div className="mp-card-icon"><UtensilsCrossed size={20} color="#700CBF" /></div>
                  <span className={`mp-status-badge ${menu.actif ? 'active' : 'inactive'}`}>
                    {menu.actif ? 'Actif' : 'Inactif'}
                  </span>
                </div>
                <h3 className="mp-card-title" style={{ display: 'flex', alignItems: 'center' }}>
                  {menu.nom || 'Sans nom'}
                  {(menu._source === 'api' || menu._default) && (
                    <span style={{ background: '#FF9239', color: 'white', fontSize: 10, padding: '2px 8px', borderRadius: 12, marginLeft: 8, fontWeight: 600 }}>par défaut</span>
                  )}
                </h3>
                <p className="mp-card-desc">{menu.description || 'Aucune description'}</p>
                <div className="mp-card-meta">
                  <span><Layers size={12} /> {menuCats.length} catégorie{menuCats.length !== 1 ? 's' : ''}</span>
                  {types.includes('sur_place') && <span className="mp-card-tag">Sur place</span>}
                  {types.includes('livraison_emporter') && <span className="mp-card-tag">Livraison</span>}
                </div>
                <div className="mp-card-toggle-row" onClick={e => e.stopPropagation()}>
                  <label className="mp-switch">
                    <input type="checkbox" checked={menu.actif} onChange={() => onToggleOnline && onToggleOnline(menu)} />
                    <span className="mp-switch-slider"></span>
                  </label>
                  <span style={{ fontSize: 11, color: menu.actif ? '#4caf50' : '#999' }}>{menu.actif ? 'En ligne' : 'Hors ligne'}</span>
                </div>
                <div className="mp-card-actions" onClick={e => e.stopPropagation()}>
                  <button className="mp-icon-btn" onClick={() => onEdit(menu)} title="Modifier"><Edit2 size={14} /></button>
                  {!menu._default && menu._source !== 'api' && <button className="mp-icon-btn danger" onClick={() => onDelete(menu)} title="Supprimer"><Trash2 size={14} /></button>}
                </div>
              </div>
            )
          })}
        </div>
      )}
    </div>
  )
}

function MenuDetailView({ menu, categories, dishes, onBack, onEditMenu, onAddCategory, onEditCategory, onDeleteCategory, onSelectCategory, onAddDish, onUpdateCategories }) {
  const [dragIdx, setDragIdx] = useState(null)
  if (!menu) return <div className="mp-empty"><p>Menu introuvable</p></div>

  const menuCats = categories.filter(c =>
    getCatMenuIds(c).some(mid => String(mid) === String(menu.apiId) || String(mid) === String(menu.id)) ||
    (menu.categorieIds || []).some(cid => String(cid) === String(c.apiId) || String(cid) === String(c.id))
  )

  const handleDragStart = (idx) => setDragIdx(idx)
  const handleDragOver = (e) => e.preventDefault()
  const handleDrop = (targetIdx) => {
    if (dragIdx === null || dragIdx === targetIdx) return
    const arr = [...menuCats]
    const [moved] = arr.splice(dragIdx, 1)
    arr.splice(targetIdx, 0, moved)
    if (onUpdateCategories) onUpdateCategories(arr)
    setDragIdx(null)
  }

  const types = menu.types || []
  const modeLabel = types.includes('sur_place') && types.includes('livraison_emporter')
    ? 'Sur place, À emporter / Livraison'
    : types.includes('sur_place') ? 'Sur place'
    : types.includes('livraison_emporter') ? 'À emporter / Livraison'
    : ''

  return (
    <div>
      <button className="mp-back" onClick={onBack}>
        <ChevronLeft size={16} /> Retour aux menus
      </button>

      <div className="mp-detail-header">
        <div>
          <h2>{menu.nom}</h2>
          {menu.description && <p className="mp-detail-desc">{menu.description}</p>}
          {modeLabel && <div className="mp-detail-mode-tags">
            {types.includes('sur_place') && <span className="mp-card-tag">Sur place</span>}
            {types.includes('livraison_emporter') && <span className="mp-card-tag">Livraison / À emporter</span>}
          </div>}
        </div>
        <button className="mp-btn mp-btn-outline" onClick={onEditMenu}>
          <Edit2 size={14} /> Modifier le menu
        </button>
      </div>

      <div className="mp-section-header" style={{ marginTop: 24 }}>
        <div>
          <h3 className="mp-section-title">Catégories</h3>
          <p className="mp-section-sub">{menuCats.length} catégorie{menuCats.length !== 1 ? 's' : ''}</p>
        </div>
        <button className="mp-btn mp-btn-primary-sm" onClick={onAddCategory}>
          <Plus size={14} /> Ajouter
        </button>
      </div>

      {menuCats.length === 0 ? (
        <div className="mp-empty mp-empty-sm">
          <Layers size={24} color="#FF9800" />
          <p>Aucune catégorie dans ce menu</p>
          <button className="mp-btn mp-btn-orange-sm" onClick={onAddCategory}><Plus size={14} /> Ajouter une catégorie</button>
        </div>
      ) : (
        menuCats.map((cat, idx) => {
          const catDishes = dishes.filter(d => {
            const dCatIds = d.categorieIds || (d.categorieId ? [d.categorieId] : [])
            return dCatIds.some(cid => String(cid) === String(cat.apiId) || String(cid) === String(cat.id))
          })
          return (
            <div key={cat.id} className="mp-list-item"
              draggable
              onDragStart={() => handleDragStart(idx)}
              onDragOver={handleDragOver}
              onDrop={() => handleDrop(idx)}
              onClick={() => onSelectCategory(cat.id)}
            >
              <GripVertical size={14} color="#ccc" className="mp-drag-handle" />
              <div className="mp-list-icon" style={{ background: '#fff3e0' }}><Layers size={18} color="#FF9800" /></div>
              <div className="mp-list-info">
                <div className="mp-list-name">{cat.nom}</div>
                <div className="mp-list-sub">{catDishes.length} plat{catDishes.length !== 1 ? 's' : ''}</div>
              </div>
              <span className={`mp-status-badge ${cat.actif ? 'active' : 'inactive'}`}>
                {cat.actif ? 'Active' : 'Inactive'}
              </span>
              <div className="mp-list-actions" onClick={e => e.stopPropagation()}>
                <button className="mp-icon-btn" onClick={() => onEditCategory(cat)}><Edit2 size={13} /></button>
                <button className="mp-icon-btn danger" onClick={() => onDeleteCategory(cat)}><Trash2 size={13} /></button>
              </div>
              <ChevronRight size={16} className="mp-list-chevron" />
            </div>
          )
        })
      )}
    </div>
  )
}

function CategoryDishesView({ category, dishes, onBack, onAddDish, onEditDish, onDeleteDish }) {
  if (!category) return null

  return (
    <div>
      <button className="mp-back" onClick={onBack}>
        <ChevronLeft size={16} /> Retour aux catégories
      </button>

      <div className="mp-detail-header">
        <div>
          <h2>{category.nom}</h2>
          {category.description && <p className="mp-detail-desc">{category.description}</p>}
        </div>
        <button className="mp-btn mp-btn-primary-sm" onClick={onAddDish}>
          <Plus size={14} /> Ajouter un plat
        </button>
      </div>

      {dishes.length === 0 ? (
        <div className="mp-empty mp-empty-sm">
          <UtensilsCrossed size={24} color="#4caf50" />
          <p>Aucun plat dans cette catégorie</p>
          <button className="mp-btn mp-btn-orange-sm" onClick={onAddDish}><Plus size={14} /> Ajouter un plat</button>
        </div>
      ) : (
        dishes.map(dish => (
          <div key={dish.id} className="mp-list-item">
            <div className="mp-list-thumb">
              {dish.image ? <img src={dish.image} alt={dish.nom} /> : <UtensilsCrossed size={16} color="#ccc" />}
            </div>
            <div className="mp-list-info">
              <div className="mp-list-name">{dish.nom}</div>
              <div className="mp-list-sub">{dish.description || 'Aucune description'}</div>
            </div>
            <span className="mp-list-price">{Number(dish.prix).toFixed(2)} €</span>
            <span className={`mp-status-badge small ${dish.disponible ? 'active' : 'inactive'}`}>
              {dish.disponible ? 'Dispo' : 'Indispo'}
            </span>
            <div className="mp-list-actions">
              <button className="mp-icon-btn" onClick={() => onEditDish(dish)}><Edit2 size={13} /></button>
              <button className="mp-icon-btn danger" onClick={() => onDeleteDish(dish)}><Trash2 size={13} /></button>
            </div>
          </div>
        ))
      )}
    </div>
  )
}

function CategoriesStep({ categories, menus, dishes, onAdd, onEdit, onDelete, onSelect, onToggleOnline }) {
  const [searchSurPlace, setSearchSurPlace] = useState('')
  const [searchLivraison, setSearchLivraison] = useState('')
  const [confirmToggleCat, setConfirmToggleCat] = useState(null)

  const surPlaceCats = categories.filter(c => (c.channel || 'sur_place') === 'sur_place')
  const livraisonCats = categories.filter(c => c.channel === 'livraison_emporter')

  const filterCats = (cats, search) => {
    if (!search.trim()) return cats
    const s = search.toLowerCase()
    return cats.filter(c => c.nom.toLowerCase().includes(s))
  }

  const filteredSurPlace = filterCats(surPlaceCats, searchSurPlace)
  const filteredLivraison = filterCats(livraisonCats, searchLivraison)

  const userCats = categories.filter(c => !c._default)

  const renderCatRow = (cat) => (
    <div key={cat.id} className="mp-cat-row">
      <label className="mp-switch mp-cat-toggle" onClick={e => { e.stopPropagation(); setConfirmToggleCat(cat) }}>
        <input type="checkbox" checked={cat.actif} readOnly />
        <span className="mp-switch-slider"></span>
      </label>
      <span className={`mp-cat-color-dot ${cat.actif ? 'active' : ''}`}></span>
      <span className="mp-cat-name" onClick={() => onEdit(cat)}>{cat.nom}</span>
      {cat._default && <span className="mp-cat-default-label">(par défaut)</span>}
      <div className="mp-cat-actions">
        {!cat._default && <span className="mp-cat-drag-handle"><GripVertical size={14} /></span>}
        <button className="mp-icon-btn" onClick={() => onEdit(cat)}><Edit2 size={13} /></button>
        {!cat._default && <button className="mp-icon-btn danger" onClick={() => onDelete(cat)}><Trash2 size={13} /></button>}
      </div>
    </div>
  )

  const renderColumn = (title, cats, search, setSearch) => (
    <div className="mp-categories-column">
      <div className="mp-categories-column-title">{title}</div>
      <div className="mp-cat-search-bar">
        <Search size={14} className="mp-cat-search-icon" />
        <input type="text" value={search} onChange={e => setSearch(e.target.value)} placeholder="Rechercher..." className="mp-cat-search-input" />
        {search && <button className="mp-cat-search-clear" onClick={() => setSearch('')}><X size={14} /></button>}
      </div>
      {cats.length === 0 ? (
        <div className="mp-cat-empty-msg">Aucune catégorie trouvée.</div>
      ) : (
        cats.map(cat => renderCatRow(cat))
      )}
    </div>
  )

  return (
    <div className="mp-ge-wrapper">
      <div className="mp-section-header">
        <div>
          <h2 className="mp-section-title">Catégories</h2>
        </div>
      </div>

      <div className="mp-categories-columns mp-ge-scrollable">
        {renderColumn('Catégorie - sur place', filteredSurPlace, searchSurPlace, setSearchSurPlace)}
        {renderColumn('Catégorie - livraison / à emporter', filteredLivraison, searchLivraison, setSearchLivraison)}
      </div>

      {userCats.length === 0 && (
        <div className="mp-cat-empty-msg" style={{ textAlign: 'center', marginTop: 16 }}>
          Vous n'avez pas encore ajouté de catégorie.
        </div>
      )}

      <div className="mp-ge-sticky-footer">
        <button className="mp-btn mp-btn-cta-orange" onClick={onAdd}>
          <Plus size={16} /> Ajouter une catégorie
        </button>
      </div>

      {confirmToggleCat && (
        <div className="mp-overlay" onClick={() => setConfirmToggleCat(null)}>
          <div className="mp-modal" onClick={e => e.stopPropagation()}>
            <div className="mp-modal-icon"><AlertTriangle size={40} color="#FF9800" /></div>
            <h3>Confirmation</h3>
            <p>Voulez-vous mettre cette catégorie {confirmToggleCat.actif ? 'hors ligne' : 'en ligne'} ?</p>
            <div className="mp-modal-actions">
              <button className="mp-btn mp-btn-outline" onClick={() => setConfirmToggleCat(null)}>Annuler</button>
              <button className="mp-btn mp-btn-primary" onClick={() => {
                if (onToggleOnline) onToggleOnline(confirmToggleCat)
                setConfirmToggleCat(null)
              }}>Confirmer</button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

function DishesAndSupplementsStep({ dishes, categories, supplements, groups, menus, onAddDish, onEditDish, onDeleteDish, onAddSupplement, onEditSupplement, onDeleteSupplement, onUpdateDishes }) {
  const [search, setSearch] = useState('')
  const [filterCat, setFilterCat] = useState('all')
  const [sortField, setSortField] = useState('nom')
  const [sortDir, setSortDir] = useState('asc')
  const [catDropdownOpen, setCatDropdownOpen] = useState(false)
  const [dragIdx, setDragIdx] = useState(null)
  const [indispoPopup, setIndispoPopup] = useState(null)
  const [offlineConfirm, setOfflineConfirm] = useState(null)
  const [filterPlats, setFilterPlats] = useState(false)
  const [filterSupplements, setFilterSupplements] = useState(false)

  const allItems = [
    ...dishes.map(d => ({ ...d, _type: 'dish' })),
    ...supplements.map(s => ({ ...s, _type: 'supplement' })),
  ]

  const filtered = allItems.filter(item => {
    if (search && !item.nom.toLowerCase().includes(search.toLowerCase())) return false
    if (filterCat !== 'all') {
      if (item._type === 'dish') {
        const catIds = item.categorieIds || (item.categorieId ? [item.categorieId] : [])
        if (!catIds.some(cid => String(cid) === String(filterCat))) return false
      }
      if (item._type === 'supplement') return false
    }
    if (filterPlats && !filterSupplements) {
      if (item._type !== 'dish') return false
    } else if (filterSupplements && !filterPlats) {
      if (item._type !== 'supplement') return false
    }
    return true
  })

  const sorted = [...filtered].sort((a, b) => {
    let av = '', bv = ''
    if (sortField === 'nom') { av = a.nom || ''; bv = b.nom || '' }
    else if (sortField === 'prix') { av = a.prix || 0; bv = b.prix || 0; return sortDir === 'asc' ? av - bv : bv - av }
    return sortDir === 'asc' ? av.localeCompare(bv) : bv.localeCompare(av)
  })

  const toggleSort = (field) => {
    if (sortField === field) setSortDir(d => d === 'asc' ? 'desc' : 'asc')
    else { setSortField(field); setSortDir('asc') }
  }

  const getCategoryNames = (item) => {
    if (item._type === 'supplement') return 'Supplément'
    const catIds = item.categorieIds || (item.categorieId ? [item.categorieId] : [])
    const names = catIds.map(cid => {
      const cat = categories.find(c => String(c.apiId) === String(cid) || String(c.id) === String(cid))
      return cat ? cat.nom : null
    }).filter(Boolean)
    return names.length > 0 ? names.join(', ') : '—'
  }

  const getItemType = (item) => {
    if (item._type === 'supplement') return 'Supplément'
    if (item.typeItem) return item.typeItem
    const catIds = item.categorieIds || (item.categorieId ? [item.categorieId] : [])
    if (catIds.length > 0) {
      const cat = categories.find(c => String(c.apiId) === String(catIds[0]) || String(c.id) === String(catIds[0]))
      if (cat) {
        const n = cat.nom.toLowerCase()
        if (n.includes('entrée')) return 'Entrée'
        if (n.includes('dessert')) return 'Dessert'
        if (n.includes('boisson')) return 'Boisson'
      }
    }
    return 'Plat'
  }

  const getMenusForItem = (item) => {
    if (item._type === 'supplement') {
      const group = groups.find(g => (g.supplementIds || []).some(sid => String(sid) === String(item.apiId) || String(sid) === String(item.id)))
      if (group) {
        const linkedDishes = dishes.filter(d => (group.platIds || []).some(pid => String(pid) === String(d.apiId) || String(pid) === String(d.id)))
        const menuNames = new Set()
        linkedDishes.forEach(d => {
          const cIds = d.categorieIds || (d.categorieId ? [d.categorieId] : [])
          cIds.forEach(cid => {
            const cat = categories.find(c => String(c.apiId) === String(cid) || String(c.id) === String(cid))
            if (cat) {
              const catMids = getCatMenuIds(cat)
              catMids.forEach(mid => {
                const m = menus?.find(menu => String(menu.apiId) === String(mid) || String(menu.id) === String(mid))
                if (m) menuNames.add(m.nom)
              })
            }
          })
        })
        return [...menuNames]
      }
      return []
    }
    const catIds = item.categorieIds || (item.categorieId ? [item.categorieId] : [])
    const menuNames = new Set()
    catIds.forEach(cid => {
      const cat = categories.find(c => String(c.apiId) === String(cid) || String(c.id) === String(cid))
      if (!cat) return
      const catMids2 = getCatMenuIds(cat)
      const matched = (menus || []).filter(m =>
        catMids2.some(mid => String(m.apiId) === String(mid) || String(m.id) === String(mid)) ||
        (m.categorieIds || []).some(mcid => String(mcid) === String(cat.apiId) || String(mcid) === String(cat.id))
      )
      matched.forEach(m => menuNames.add(m.nom))
    })
    return [...menuNames]
  }

  const getClassement = (item) => {
    if (item._type === 'supplement') return '—'
    const catIds = item.categorieIds || (item.categorieId ? [item.categorieId] : [])
    if (catIds.length === 0) return '—'
    const cat = categories.find(c => String(c.apiId) === String(catIds[0]) || String(c.id) === String(catIds[0]))
    if (!cat) return '—'
    const catDishes = dishes.filter(d => {
      const dCatIds = d.categorieIds || (d.categorieId ? [d.categorieId] : [])
      return dCatIds.some(cid => String(cid) === String(cat.apiId) || String(cid) === String(cat.id))
    })
    const idx = catDishes.findIndex(d => String(d.id) === String(item.id))
    return `${idx + 1}/${catDishes.length}`
  }

  const getChannels = (item) => {
    if (item._type === 'supplement') return '—'
    const catIds = item.categorieIds || (item.categorieId ? [item.categorieId] : [])
    if (catIds.length === 0) return 'Sur place'
    const parts = new Set()
    catIds.forEach(cid => {
      const cat = categories.find(c => String(c.apiId) === String(cid) || String(c.id) === String(cid))
      if (!cat) return
      const catMids3 = getCatMenuIds(cat)
      catMids3.forEach(mid => {
        const m = (menus || []).find(menu => String(menu.apiId) === String(mid) || String(menu.id) === String(mid))
        if (!m) return
        if (m.types?.includes('sur_place')) parts.add('Sur place')
        if (m.types?.includes('livraison_emporter')) parts.add('À emporter ; livraison')
      })
    })
    return parts.size > 0 ? [...parts].join(', ') : 'Sur place'
  }

  const handleDragStart = (idx) => setDragIdx(idx)
  const handleDragOver = (e) => e.preventDefault()
  const handleDrop = (targetIdx) => {
    if (dragIdx === null || dragIdx === targetIdx) return
    const dishOnly = sorted.filter(i => i._type === 'dish')
    const arr = [...dishOnly]
    const [moved] = arr.splice(dragIdx, 1)
    arr.splice(targetIdx, 0, moved)
    if (onUpdateDishes) onUpdateDishes(arr)
    setDragIdx(null)
  }

  const toggleOnline = (e, item) => {
    e.stopPropagation()
    if (item.actif !== false) {
      setOfflineConfirm(item)
    } else {
      const updated = dishes.map(d => d.id === item.id ? { ...d, actif: true } : d)
      if (onUpdateDishes) onUpdateDishes(updated)
    }
  }

  const confirmOffline = () => {
    if (!offlineConfirm) return
    const updated = dishes.map(d => d.id === offlineConfirm.id ? { ...d, actif: false } : d)
    if (onUpdateDishes) onUpdateDishes(updated)
    setOfflineConfirm(null)
  }

  const handleIndispo = (item, type) => {
    const updated = dishes.map(d => d.id === item.id ? { ...d, indisponible: true, indispoType: type } : d)
    if (onUpdateDishes) onUpdateDishes(updated)
    setIndispoPopup(null)
  }

  const selectedCatLabel = filterCat === 'all' ? 'Filtre catégorie' : (categories.find(c => String(c.apiId || c.id) === String(filterCat))?.nom || 'Filtre catégorie')

  return (
    <div>
      <h2 className="mp-section-title" style={{ marginBottom: 6 }}>Plats & suppléments - listes des plats & suppléments</h2>

      <div className="mp-filters-row" style={{ marginBottom: 10 }}>
        <div className="mp-search-box">
          <Search size={16} />
          <input type="text" placeholder="Rechercher..." value={search} onChange={e => setSearch(e.target.value)} />
          {search && <X size={14} className="mp-search-clear" onClick={() => setSearch('')} />}
        </div>
        <div className="mp-dropdown" onClick={() => setCatDropdownOpen(!catDropdownOpen)} style={{ minWidth: 180 }}>
          <Filter size={14} />
          <span className="mp-dropdown-label">{selectedCatLabel}</span>
          <ChevronDown size={14} className={`mp-dropdown-arrow ${catDropdownOpen ? 'open' : ''}`} />
          {catDropdownOpen && (
            <div className="mp-dropdown-list" onClick={e => e.stopPropagation()}>
              <div className={`mp-dropdown-item ${filterCat === 'all' ? 'selected' : ''}`} onClick={() => { setFilterCat('all'); setCatDropdownOpen(false) }}>Toutes les catégories {filterCat === 'all' && <Check size={14} />}</div>
              {categories.map(c => (
                <div key={c.id} className={`mp-dropdown-item ${String(filterCat) === String(c.apiId || c.id) ? 'selected' : ''}`} onClick={() => { setFilterCat(c.apiId || c.id); setCatDropdownOpen(false) }}>
                  {c.nom} {String(filterCat) === String(c.apiId || c.id) && <Check size={14} />}
                </div>
              ))}
            </div>
          )}
        </div>
      </div>

      <div style={{ display: 'flex', gap: 8, marginBottom: 14 }}>
        <button
          className="mp-type-filter-pill"
          style={{
            padding: '6px 16px',
            borderRadius: 90,
            border: filterPlats ? '2px solid #FF9239' : '1px solid #e0e0e0',
            background: filterPlats ? '#FFF3E0' : '#fff',
            color: filterPlats ? '#FF9239' : '#666',
            fontWeight: filterPlats ? 600 : 500,
            fontSize: 13,
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            gap: 6,
            transition: 'all 0.2s',
          }}
          onClick={() => setFilterPlats(!filterPlats)}
        >
          {filterPlats && <Check size={13} />}
          Plats
        </button>
        <button
          className="mp-type-filter-pill"
          style={{
            padding: '6px 16px',
            borderRadius: 90,
            border: filterSupplements ? '2px solid #FF9239' : '1px solid #e0e0e0',
            background: filterSupplements ? '#FFF3E0' : '#fff',
            color: filterSupplements ? '#FF9239' : '#666',
            fontWeight: filterSupplements ? 600 : 500,
            fontSize: 13,
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            gap: 6,
            transition: 'all 0.2s',
          }}
          onClick={() => setFilterSupplements(!filterSupplements)}
        >
          {filterSupplements && <Check size={13} />}
          Suppléments
        </button>
      </div>

      <div className="mp-floating-add-buttons">
        <button className="mp-btn mp-btn-primary" style={{ background: '#700CBF', gap: 8 }} onClick={onAddDish}>
          <Plus size={16} /> Ajouter un plat
        </button>
        <button className="mp-btn mp-btn-outline" style={{ borderColor: '#FF9239', color: '#FF9239' }} onClick={onAddSupplement}>
          <Plus size={16} /> Ajouter un supplément
        </button>
      </div>

      <div className="mp-table-wrapper">
        <table className="mp-dishes-table">
          <thead>
            <tr>
              <th style={{ width: 30 }}></th>
              <th style={{ width: 50 }}>Photo</th>
              <th style={{ width: '18%' }}><span className="mp-th-sortable" onClick={() => toggleSort('nom')}>Nom <ArrowUpDown size={12} /></span></th>
              <th style={{ width: '8%' }}><span className="mp-th-sortable" onClick={() => toggleSort('prix')}>Prix € <ArrowUpDown size={12} /></span></th>
              <th style={{ width: '16%' }}>Menus</th>
              <th style={{ width: '8%', textAlign: 'center' }}>Classement</th>
              <th style={{ width: '14%' }}>Catégories</th>
              <th style={{ width: '14%' }}>Canaux de vente</th>
              <th style={{ width: 110, textAlign: 'center' }}>Actions</th>
            </tr>
          </thead>
          <tbody>
            {sorted.length === 0 ? (
              <tr><td colSpan={9} style={{ textAlign: 'center', padding: 40, color: '#999' }}>Aucun élément trouvé</td></tr>
            ) : sorted.map((item, idx) => {
              const menuNames = getMenusForItem(item)
              const isInactive = item.actif === false
              const isIndispo = item.indisponible === true
              return (
                <tr key={item.id}
                  draggable={item._type === 'dish'}
                  onDragStart={() => handleDragStart(idx)}
                  onDragOver={handleDragOver}
                  onDrop={() => handleDrop(idx)}
                  onClick={() => item._type === 'dish' ? onEditDish(item) : onEditSupplement(item)}
                  className={`${isInactive ? 'mp-row-offline' : ''} ${isIndispo ? 'mp-row-indispo' : ''}`}
                >
                  <td>
                    {item._type === 'dish' && <GripVertical size={14} color="#ccc" className="mp-drag-handle" />}
                  </td>
                  <td>
                    <div className="mp-dish-photo-cell">
                      {item.image ? <img src={item.image} alt="" /> : <UtensilsCrossed size={14} color="#bbb" />}
                    </div>
                  </td>
                  <td>
                    <span className="mp-table-dish-name">{item.nom}</span>
                    {isIndispo && <span className="mp-indispo-badge">indisponible</span>}
                  </td>
                  <td>{Number(item.prix || 0).toFixed(2).replace('.', ',')}</td>
                  <td>
                    <div className="mp-table-menus-list">
                      {menuNames.length > 0 ? menuNames.map((n, i) => <div key={i}>- {n}</div>) : <span style={{ color: '#ccc' }}>—</span>}
                    </div>
                  </td>
                  <td style={{ textAlign: 'center' }}>{getClassement(item)}</td>
                  <td>{getCategoryNames(item)}</td>
                  <td>{getChannels(item)}</td>
                  <td onClick={e => e.stopPropagation()}>
                    <div className="mp-table-actions">
                      {item._type === 'dish' && (
                        <>
                          <button className={`mp-icon-btn-sm ${isInactive ? 'offline' : 'online'}`} onClick={(e) => toggleOnline(e, item)} title={isInactive ? 'Mettre en ligne' : 'Mettre hors ligne'}>
                            <Eye size={13} />
                          </button>
                          <div className="mp-indispo-trigger-wrap">
                            <button className="mp-icon-btn-sm indispo" onClick={(e) => { e.stopPropagation(); setIndispoPopup(indispoPopup === item.id ? null : item.id) }} title="Indisponibilité">
                              <AlertTriangle size={13} />
                            </button>
                            {indispoPopup === item.id && (
                              <div className="mp-indispo-float-popup" onClick={e => e.stopPropagation()}>
                                <div className="mp-indispo-float-header">
                                  <span>Indisponibilité</span>
                                  <ChevronDown size={14} />
                                </div>
                                <div className="mp-indispo-float-option" onClick={() => handleIndispo(item, 'aujourdhui')}>Indisponible aujourd'hui</div>
                                <div className="mp-indispo-float-option" onClick={() => handleIndispo(item, 'nouvel_ordre')}>Indisponible jusqu'à nouvel ordre</div>
                              </div>
                            )}
                          </div>
                        </>
                      )}
                      <button className="mp-icon-btn-sm danger" onClick={(e) => { e.stopPropagation(); item._type === 'dish' ? onDeleteDish(item) : onDeleteSupplement(item) }} title="Supprimer">
                        <Trash2 size={13} />
                      </button>
                    </div>
                  </td>
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>


      {offlineConfirm && (
        <div className="mp-modal-overlay" onClick={() => setOfflineConfirm(null)}>
          <div className="mp-offline-confirm-popup" onClick={e => e.stopPropagation()}>
            <button className="mp-popup-close" onClick={() => setOfflineConfirm(null)}><X size={16} /></button>
            <p>Êtes-vous sûr de vouloir mettre hors ligne<br />Le plat <strong>{offlineConfirm.nom}</strong></p>
            <div className="mp-popup-actions">
              <button className="mp-popup-btn oui" onClick={confirmOffline}>OUI</button>
              <button className="mp-popup-btn non" onClick={() => setOfflineConfirm(null)}>NON</button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

function SupplementsStep({ supplements, groups, onAdd, onEdit, onDelete }) {
  return (
    <div>
      <div className="mp-section-header">
        <div>
          <h2 className="mp-section-title">Suppléments</h2>
          <p className="mp-section-sub">{supplements.length} supplément{supplements.length !== 1 ? 's' : ''}</p>
        </div>
        <button className="mp-btn mp-btn-cta-orange" onClick={onAdd}>
          <Plus size={16} /> Ajouter un supplément
        </button>
      </div>

      {supplements.length === 0 ? (
        <div className="mp-empty mp-empty-sm">
          <Tag size={24} color="#2196f3" />
          <p>Aucun supplément créé.</p>
          <button className="mp-btn mp-btn-orange-sm" onClick={onAdd}><Plus size={14} /> Créer un supplément</button>
        </div>
      ) : (
        supplements.map(supp => {
          const group = groups.find(g => String(g.apiId) === String(supp.groupeId) || String(g.id) === String(supp.groupeId))
          return (
            <div key={supp.id} className="mp-list-item">
              <div className="mp-list-icon" style={{ background: '#e3f2fd' }}><Tag size={16} color="#2196f3" /></div>
              <div className="mp-list-info">
                <div className="mp-list-name">{supp.nom}</div>
                <div className="mp-list-sub">{group ? group.nom : 'Aucun groupe'}{supp.description ? ` · ${supp.description}` : ''}</div>
              </div>
              <span className="mp-list-price">{supp.prix > 0 ? `+${Number(supp.prix).toFixed(2)} €` : 'Gratuit'}</span>
              <span className={`mp-status-badge small ${supp.actif ? 'active' : 'inactive'}`}>
                {supp.actif ? 'Actif' : 'Inactif'}
              </span>
              <div className="mp-list-actions">
                <button className="mp-icon-btn" onClick={() => onEdit(supp)}><Edit2 size={13} /></button>
                <button className="mp-icon-btn danger" onClick={() => onDelete(supp)}><Trash2 size={13} /></button>
              </div>
            </div>
          )
        })
      )}
    </div>
  )
}

function GroupsStep({ groups, supplements, dishes, onAdd, onEdit, onDelete, onAddSupplement, onEditSupplement, onDeleteSupplement }) {
  const [searchSupp, setSearchSupp] = useState('')
  const [searchGroup, setSearchGroup] = useState('')
  const [filterType, setFilterType] = useState('all')

  const filteredSupps = supplements.filter(s => {
    if (searchSupp.trim() && !s.nom.toLowerCase().includes(searchSupp.toLowerCase())) return false
    return true
  })

  const filteredGroups = groups.filter(g => {
    if (searchGroup.trim() && !g.nom.toLowerCase().includes(searchGroup.toLowerCase())) return false
    return true
  })

  const displaySupps = filterType === 'groups' ? [] : filteredSupps
  const displayGroups = filterType === 'supplements' ? [] : filteredGroups

  return (
    <div className="mp-ge-wrapper">
      <div className="mp-section-header" style={{ marginBottom: 4 }}>
        <div>
          <h2 className="mp-section-title" style={{ fontSize: 18 }}>Groupes extras & suppléments</h2>
        </div>
      </div>

      <div className="mp-ge-two-columns mp-ge-scrollable">
        <div className="mp-ge-column mp-ge-column-flex">
          <h3 className="mp-ge-column-title">Liste des suppléments</h3>
          <div className="mp-search-box" style={{ marginBottom: 6 }}>
            <Search size={14} />
            <input type="text" placeholder="Rechercher..." value={searchSupp} onChange={e => setSearchSupp(e.target.value)} style={{ padding: '7px 12px 7px 32px', fontSize: 12 }} />
            {searchSupp && <X size={14} className="mp-search-clear" onClick={() => setSearchSupp('')} />}
          </div>
          <div className="mp-ge-scroll-area">
            {displaySupps.length === 0 ? (
              <div className="mp-ge-empty">Vous n'avez pas encore ajouté de suppléments</div>
            ) : (
              <div className="mp-ge-items-list">
                {displaySupps.map(supp => {
                  const group = groups.find(g => String(g.apiId) === String(supp.groupeId) || String(g.id) === String(supp.groupeId))
                  return (
                    <div key={supp.id} className="mp-ge-item" onClick={() => onEditSupplement && onEditSupplement(supp)}>
                      <span className="mp-ge-item-name">{supp.nom}</span>
                      <span className="mp-ge-item-group">{group ? group.nom : ''}</span>
                      <span className="mp-ge-item-price">{supp.prix > 0 ? `+${Number(supp.prix).toFixed(2)} €` : 'Gratuit'}</span>
                      <div className="mp-ge-item-actions" onClick={e => e.stopPropagation()}>
                        <button className="mp-icon-btn" onClick={() => onEditSupplement && onEditSupplement(supp)}><Edit2 size={13} /></button>
                        <button className="mp-icon-btn danger" onClick={() => onDeleteSupplement && onDeleteSupplement(supp)}><Trash2 size={13} /></button>
                      </div>
                    </div>
                  )
                })}
              </div>
            )}
          </div>
        </div>

        <div className="mp-ge-column mp-ge-column-flex">
          <h3 className="mp-ge-column-title">Liste des groupes extras</h3>
          <div className="mp-search-box" style={{ marginBottom: 6 }}>
            <Search size={14} />
            <input type="text" placeholder="Rechercher..." value={searchGroup} onChange={e => setSearchGroup(e.target.value)} style={{ padding: '7px 12px 7px 32px', fontSize: 12 }} />
            {searchGroup && <X size={14} className="mp-search-clear" onClick={() => setSearchGroup('')} />}
          </div>
          <div className="mp-ge-scroll-area">
            {displayGroups.length === 0 ? (
              <div className="mp-ge-empty">Vous n'avez pas encore créé de groupes extras</div>
            ) : (
              <div className="mp-groups-grid">
                {displayGroups.map(group => {
                  const groupSupps = supplements.filter(s => (group.supplementIds || []).some(sid => String(sid) === String(s.apiId) || String(sid) === String(s.id)))
                  const groupDishes = dishes.filter(d => (group.platIds || []).some(pid => String(pid) === String(d.apiId) || String(pid) === String(d.id)))
                  return (
                    <div key={group.id} className="mp-group-card">
                      <div className="mp-group-top">
                        <h4>{group.nom}</h4>
                        <div className="mp-group-actions">
                          <button className="mp-icon-btn" onClick={() => onEdit(group)}><Edit2 size={14} /></button>
                          <button className="mp-icon-btn danger" onClick={() => onDelete(group)}><Trash2 size={14} /></button>
                        </div>
                      </div>
                      <div className="mp-group-tags">
                        <span className={`mp-group-tag ${group.obligatoire ? 'required' : ''}`}>
                          {group.obligatoire ? 'Obligatoire' : 'Optionnel'}
                        </span>
                        <span className="mp-group-tag">{group.type === 'unique' ? 'Choix unique' : 'Choix multiple'}</span>
                        {group.min > 0 && <span className="mp-group-tag">Min: {group.min}</span>}
                        {group.max && <span className="mp-group-tag">Max: {group.max}</span>}
                      </div>
                      {group.description && <p className="mp-group-desc">{group.description}</p>}
                      <div className="mp-group-supps">
                        {groupSupps.length === 0 ? (
                          <div className="mp-group-empty">Aucun supplément assigné</div>
                        ) : (
                          groupSupps.map(s => (
                            <div key={s.id} className="mp-group-supp-row">
                              <span>{s.nom}</span>
                              <span className="mp-group-supp-price">{s.prix > 0 ? `+${Number(s.prix).toFixed(2)} €` : 'Gratuit'}</span>
                            </div>
                          ))
                        )}
                      </div>
                      {groupDishes.length > 0 && (
                        <div className="mp-group-dishes-info">
                          Appliqué à : {groupDishes.map(d => d.nom).join(', ')}
                        </div>
                      )}
                    </div>
                  )
                })}
              </div>
            )}
          </div>
        </div>
      </div>

      <div className="mp-ge-sticky-footer">
        <button className="mp-btn mp-btn-cta-orange" onClick={onAddSupplement}>
          <Plus size={16} /> Ajouter un supplément
        </button>
        <button className="mp-btn mp-btn-cta-orange" onClick={onAdd}>
          <Plus size={16} /> Créer un groupe
        </button>
      </div>
    </div>
  )
}

function MenuForm({ menu, onSave, onCancel, categories, onDelete }) {
  const [form, setForm] = useState({
    nom: menu?.nom || '',
    description: menu?.description || '',
    actif: menu?.actif ?? true,
    categorieIds: menu?.categorieIds || [],
    jours: menu?.jours || [...DAYS],
    heureDebut: menu?.heureDebut || '12:00',
    heureFin: menu?.heureFin || '15:00',
    types: menu?.types || ['livraison_emporter', 'sur_place'],
    parDefaut: menu?.parDefaut || false,
    showSummerHours: menu?.showSummerHours || false,
    summerJours: menu?.summerJours || [...DAYS],
    summerHeureDebut: menu?.summerHeureDebut || '12:00',
    summerHeureFin: menu?.summerHeureFin || '19:00',
    summerMonths: menu?.summerMonths || [...SUMMER_MONTHS],
    apiId: menu?.apiId || null,
  })

  const isEdit = !!menu?.apiId || !!menu?.id

  const toggleDay = (day) => {
    setForm(f => ({
      ...f,
      jours: f.jours.includes(day) ? f.jours.filter(d => d !== day) : [...f.jours, day]
    }))
  }

  const toggleAllDays = () => {
    setForm(f => ({
      ...f,
      jours: f.jours.length === DAYS.length ? [] : [...DAYS]
    }))
  }

  const toggleType = (type) => {
    setForm(f => ({
      ...f,
      types: f.types.includes(type) ? f.types.filter(t => t !== type) : [...f.types, type]
    }))
  }

  const toggleSummerDay = (day) => {
    setForm(f => ({
      ...f,
      summerJours: f.summerJours.includes(day) ? f.summerJours.filter(d => d !== day) : [...f.summerJours, day]
    }))
  }

  const toggleAllSummerDays = () => {
    setForm(f => ({
      ...f,
      summerJours: f.summerJours.length === DAYS.length ? [] : [...DAYS]
    }))
  }

  const toggleSummerMonth = (month) => {
    setForm(f => ({
      ...f,
      summerMonths: f.summerMonths.includes(month) ? f.summerMonths.filter(m => m !== month) : [...f.summerMonths, month]
    }))
  }

  return (
    <div className="mp-form-page">
      <button className="mp-back" onClick={onCancel}>
        <ChevronLeft size={16} /> Menus
      </button>

      <div className="mp-form-top">
        <div className="mp-form-title-area">
          <span className="mp-form-breadcrumb">Menus</span>
          <h2 className="mp-form-main-title">
            Nom du Menu
            {form.parDefaut && <span className="mp-default-tag">(Par défaut)</span>}
          </h2>
        </div>
        <div className="mp-form-top-right">
          <Clock size={14} />
          <span>Horaires du menu</span>
          <span className="mp-edit-link">Éditer</span>
        </div>
      </div>

      <div className="mp-form-section">
        <label className="mp-form-label">Nom du menu</label>
        <input
          type="text"
          value={form.nom}
          onChange={e => setForm(f => ({ ...f, nom: e.target.value }))}
          placeholder="Ex: Menu déjeuner, Menu du soir..."
          className="mp-input"
        />
      </div>

      <div className="mp-form-section">
        <label className="mp-form-label">Type de service</label>
        <div className="mp-form-types">
          <label className="mp-checkbox-orange">
            <span className={`mp-checkbox-square ${form.types.includes('livraison_emporter') ? 'checked' : ''}`}>
              {form.types.includes('livraison_emporter') && <Check size={12} color="#fff" />}
            </span>
            <input type="checkbox" checked={form.types.includes('livraison_emporter')} onChange={() => toggleType('livraison_emporter')} style={{display:'none'}} />
            <span>Livraison / à emporter</span>
          </label>
          <label className="mp-checkbox-orange">
            <span className={`mp-checkbox-square ${form.types.includes('sur_place') ? 'checked' : ''}`}>
              {form.types.includes('sur_place') && <Check size={12} color="#fff" />}
            </span>
            <input type="checkbox" checked={form.types.includes('sur_place')} onChange={() => toggleType('sur_place')} style={{display:'none'}} />
            <span>Sur place</span>
          </label>
        </div>
      </div>

      <div className="mp-form-card">
        <h3>Jours et horaires</h3>
        <div className="mp-form-select-all">
          <label className="mp-checkbox-label">
            <input type="checkbox" checked={form.jours.length === DAYS.length} onChange={toggleAllDays} />
            <span>Tous sélectionner</span>
          </label>
        </div>
        <div className="mp-day-pills-with-toggles">
          {DAYS.map((day, i) => {
            const isActive = form.jours.includes(day)
            return (
              <div key={day} className="mp-day-col" onClick={() => toggleDay(day)}>
                <div className={`mp-day-pill-full ${isActive ? 'active' : ''}`}>
                  {day}
                </div>
                <div className={`mp-day-toggle-square ${isActive ? 'active' : ''}`} />
              </div>
            )
          })}
        </div>
        <div className="mp-time-row">
          <div className="mp-time-group">
            <label>Début</label>
            <select value={form.heureDebut} onChange={e => setForm(f => ({ ...f, heureDebut: e.target.value }))}>
              {TIME_OPTIONS.map(t => <option key={t} value={t}>{t}</option>)}
            </select>
          </div>
          <span className="mp-time-sep">—</span>
          <div className="mp-time-group">
            <label>Fin</label>
            <select value={form.heureFin} onChange={e => setForm(f => ({ ...f, heureFin: e.target.value }))}>
              {TIME_OPTIONS.map(t => <option key={t} value={t}>{t}</option>)}
            </select>
          </div>
        </div>
      </div>

      <div className="mp-form-summer-toggle">
        <label className="mp-checkbox-label">
          <input type="checkbox" checked={form.showSummerHours} onChange={e => setForm(f => ({ ...f, showSummerHours: e.target.checked, summerMonths: e.target.checked ? [...SUMMER_MONTHS] : f.summerMonths }))} />
          <Sun size={14} />
          <span>Horaires période d'été</span>
        </label>
        {form.showSummerHours && (
          <span className="mp-remove-link" onClick={() => setForm(f => ({ ...f, showSummerHours: false }))}>Supprimer</span>
        )}
      </div>

      {form.showSummerHours && (
        <div className="mp-form-card summer">
          <h3>Horaires d'été</h3>

          <div className="mp-summer-months-row">
            {SUMMER_MONTHS.map(month => (
              <button
                key={month}
                className={`mp-month-pill ${form.summerMonths.includes(month) ? 'active' : ''}`}
                onClick={() => toggleSummerMonth(month)}
              >
                {month}
              </button>
            ))}
          </div>

          <div className="mp-form-select-all">
            <label className="mp-checkbox-label">
              <input type="checkbox" checked={form.summerJours.length === DAYS.length} onChange={toggleAllSummerDays} />
              <span>Tous sélectionner</span>
            </label>
          </div>
          <div className="mp-day-pills-with-toggles">
            {DAYS.map((day, i) => {
              const isActive = form.summerJours.includes(day)
              return (
                <div key={day} className="mp-day-col" onClick={() => toggleSummerDay(day)}>
                  <div className={`mp-day-pill-full ${isActive ? 'active' : ''}`}>
                    {day}
                  </div>
                  <div className={`mp-day-toggle-square ${isActive ? 'active' : ''}`} />
                </div>
              )
            })}
          </div>
          <div className="mp-time-row">
            <div className="mp-time-group">
              <label>Début</label>
              <select value={form.summerHeureDebut} onChange={e => setForm(f => ({ ...f, summerHeureDebut: e.target.value }))}>
                {TIME_OPTIONS.map(t => <option key={t} value={t}>{t}</option>)}
              </select>
            </div>
            <span className="mp-time-sep">—</span>
            <div className="mp-time-group">
              <label>Fin</label>
              <select value={form.summerHeureFin} onChange={e => setForm(f => ({ ...f, summerHeureFin: e.target.value }))}>
                {TIME_OPTIONS.map(t => <option key={t} value={t}>{t}</option>)}
              </select>
            </div>
          </div>
        </div>
      )}

      <div className="mp-form-bottom-actions">
        <button className="mp-btn mp-btn-cta-orange" onClick={() => onSave(form)} disabled={!form.nom.trim()}>
          {isEdit ? 'Modifier' : 'Créer'}
        </button>
        {isEdit && onDelete && (
          <button className="mp-btn mp-btn-cta-purple" onClick={() => onDelete(menu)}>
            Supprimer le menu
          </button>
        )}
      </div>
    </div>
  )
}

function CategoryForm({ category, onSave, onCancel, menus, dishes, categories, onEditDish, onDeleteDish }) {
  const isEdit = !!(category?.apiId || category?.id)
  const isDefault = !!category?._default

  const [form, setForm] = useState({
    nom: category?.nom || '',
    description: category?.description || '',
    actif: category?.actif ?? true,
    menuIds: getCatMenuIds(category || {}),
    channel: category?.channel || 'sur_place',
    apiId: category?.apiId || null,
    id: category?.id || null,
    _default: category?._default || false,
    _source: category?._source || 'local',
  })

  const [searchMenuSurPlace, setSearchMenuSurPlace] = useState('')
  const [searchMenuLivraison, setSearchMenuLivraison] = useState('')
  const [toastMsg, setToastMsg] = useState('')

  const catDishes = (dishes || []).filter(d => {
    const dCatIds = d.categorieIds || (d.categorieId ? [d.categorieId] : [])
    return dCatIds.some(cid => String(cid) === String(category?.apiId) || String(cid) === String(category?.id))
  })

  const surPlaceMenus = (menus || []).filter(m => (m.types || []).includes('sur_place'))
  const livraisonMenus = (menus || []).filter(m => (m.types || []).includes('livraison_emporter'))

  const filterMenusList = (list, search) => {
    if (!search.trim()) return list
    const s = search.toLowerCase()
    return list.filter(m => m.nom.toLowerCase().includes(s))
  }

  const toggleMenuId = (menuId) => {
    setForm(f => {
      const current = f.menuIds || []
      const mid = String(menuId)
      if (current.some(id => String(id) === mid)) {
        return { ...f, menuIds: current.filter(id => String(id) !== mid) }
      }
      return { ...f, menuIds: [...current, menuId] }
    })
  }

  const isMenuSelected = (menuId) => {
    return (form.menuIds || []).some(mid => String(mid) === String(menuId))
  }

  const handleSave = () => {
    onSave(form)
    if (isEdit) {
      setToastMsg('Vos modifications ont bien été enregistrées !')
      setTimeout(() => setToastMsg(''), 3000)
    }
  }

  if (!isEdit) {
    return (
      <div className="mp-form-page">
        <button className="mp-back" onClick={onCancel}>
          <ChevronLeft size={16} /> Retour
        </button>

        <h2 className="mp-form-page-title">Nouvelle catégorie</h2>

        <div className="mp-form-card">
          <h3>Informations</h3>
          <div className="mp-field">
            <label className="mp-form-label">Nom de la catégorie *</label>
            <input type="text" className="mp-input" value={form.nom} onChange={e => setForm(f => ({ ...f, nom: e.target.value }))} placeholder="Ex: Entrées, Plats, Desserts..." />
          </div>
          <div className="mp-field">
            <label className="mp-form-label">Description</label>
            <textarea className="mp-textarea" value={form.description} onChange={e => setForm(f => ({ ...f, description: e.target.value }))} placeholder="Description de la catégorie..." />
          </div>
        </div>

        <div className="mp-form-card">
          <h3>Attribution</h3>
          <div className="mp-field">
            <label className="mp-form-label">Menu associé</label>
            <select className="mp-select" value={(form.menuIds || [])[0] || ''} onChange={e => setForm(f => ({ ...f, menuIds: e.target.value ? [e.target.value] : [] }))}>
              <option value="">Sélectionner un menu</option>
              {(menus || []).filter(m => !m._default).map(m => <option key={m.id} value={m.apiId || m.id}>{m.nom}</option>)}
            </select>
          </div>
          <div className="mp-toggle-row">
            <div>
              <div className="mp-toggle-label">Catégorie active</div>
              <div className="mp-toggle-sub">Rendre cette catégorie visible dans le menu</div>
            </div>
            <label className="mp-switch">
              <input type="checkbox" checked={form.actif} onChange={e => setForm(f => ({ ...f, actif: e.target.checked }))} />
              <span className="mp-switch-slider"></span>
            </label>
          </div>
        </div>

        <div className="mp-form-bottom-actions">
          <button className="mp-btn mp-btn-cta-orange" onClick={handleSave} disabled={!form.nom.trim()}>
            <Check size={16} /> Créer la catégorie
          </button>
          <button className="mp-btn mp-btn-outline" onClick={onCancel}>Annuler</button>
        </div>
      </div>
    )
  }

  const renderMenuRow = (m) => {
    const selected = isMenuSelected(m.apiId || m.id)
    return (
      <div key={m.id} className="mp-cat-menu-row">
        <label className="mp-switch mp-cat-toggle" onClick={e => e.stopPropagation()}>
          <input type="checkbox" checked={selected} onChange={() => toggleMenuId(m.apiId || m.id)} />
          <span className="mp-switch-slider"></span>
        </label>
        <span className={`mp-cat-color-dot ${selected ? 'active' : ''}`}></span>
        <span className="mp-cat-name">{m.nom}</span>
        {m._default && <span className="mp-cat-default-label">(par défaut)</span>}
      </div>
    )
  }

  return (
    <div className="mp-form-page">
      {toastMsg && (
        <div className="mp-cat-toast">
          <Check size={16} /> {toastMsg}
        </div>
      )}

      <button className="mp-back" onClick={onCancel}>
        <ChevronLeft size={16} /> Catégories
      </button>

      <div className="mp-field" style={{ marginBottom: 24 }}>
        <input
          type="text"
          className="mp-input"
          style={{ fontSize: 20, fontWeight: 700 }}
          value={form.nom}
          onChange={e => setForm(f => ({ ...f, nom: e.target.value }))}
          placeholder="Nom de la catégorie"
        />
        <span style={{ fontSize: 12, color: '#999', marginTop: 4, display: 'block' }}>ex : entrée, plat, dessert, boisson, poisson, viande, nos menus, etc</span>
      </div>

      <div className="mp-form-card">
        <h3>Listes des items</h3>
        <p style={{ fontSize: 12, color: '#999', marginTop: -8, marginBottom: 12 }}>(les éléments inclus dans la catégorie)</p>
        <div className="mp-cat-items-list">
          {catDishes.length === 0 ? (
            <div className="mp-cat-empty-msg">Aucun plat dans cette catégorie.</div>
          ) : (
            catDishes.map(dish => (
              <div key={dish.id} className="mp-cat-item-row">
                <span className="mp-cat-drag-handle"><GripVertical size={14} /></span>
                <label className="mp-switch mp-cat-toggle" onClick={e => e.stopPropagation()}>
                  <input type="checkbox" checked={dish.actif} readOnly />
                  <span className="mp-switch-slider"></span>
                </label>
                <span className={`mp-cat-color-dot ${dish.actif ? 'active' : ''}`}></span>
                <span className="mp-cat-name" onClick={() => onEditDish && onEditDish(dish)}>{dish.nom}</span>
                <div className="mp-cat-actions">
                  <button className="mp-icon-btn" onClick={() => onEditDish && onEditDish(dish)}><Edit2 size={13} /></button>
                  {!isDefault && <button className="mp-icon-btn danger" onClick={() => onDeleteDish && onDeleteDish(dish)}><Trash2 size={13} /></button>}
                </div>
              </div>
            ))
          )}
        </div>
      </div>

      <div className="mp-form-card">
        <h3>Sélectionner le(s) menu(s) pour cette catégorie</h3>
        <div className="mp-cat-menus-columns">
          <div className="mp-categories-column">
            <div className="mp-categories-column-title">Menus sur place</div>
            <div className="mp-cat-search-bar">
              <Search size={14} className="mp-cat-search-icon" />
              <input type="text" value={searchMenuSurPlace} onChange={e => setSearchMenuSurPlace(e.target.value)} placeholder="Rechercher..." className="mp-cat-search-input" />
              {searchMenuSurPlace && <button className="mp-cat-search-clear" onClick={() => setSearchMenuSurPlace('')}><X size={14} /></button>}
            </div>
            {filterMenusList(surPlaceMenus, searchMenuSurPlace).map(m => renderMenuRow(m))}
          </div>
          <div className="mp-categories-column">
            <div className="mp-categories-column-title">Menus livraison / à emporter</div>
            <div className="mp-cat-search-bar">
              <Search size={14} className="mp-cat-search-icon" />
              <input type="text" value={searchMenuLivraison} onChange={e => setSearchMenuLivraison(e.target.value)} placeholder="Rechercher..." className="mp-cat-search-input" />
              {searchMenuLivraison && <button className="mp-cat-search-clear" onClick={() => setSearchMenuLivraison('')}><X size={14} /></button>}
            </div>
            {filterMenusList(livraisonMenus, searchMenuLivraison).map(m => renderMenuRow(m))}
          </div>
        </div>
      </div>

      <div className="mp-form-bottom-actions">
        <button className="mp-btn mp-btn-cta-purple" onClick={handleSave} disabled={!form.nom.trim()}>
          Enregistrer
        </button>
        {!isDefault && (
          <button className="mp-btn mp-btn-cta-purple" onClick={onCancel} style={{ background: '#700CBF' }}>
            Supprimer
          </button>
        )}
      </div>
    </div>
  )
}

function DishForm({ dish, onSave, onCancel, categories, onEditExtras }) {
  const DIET_EMOJIS = { 'Halal': '🔴', 'Vegan': '🌱', 'Végétarien': '🥬', 'Sans gluten': '🌾', 'Kasher': '⭐' }

  const initCatIds = dish?.categorieIds || (dish?.categorieId ? [dish.categorieId] : [])

  const [form, setForm] = useState({
    nom: dish?.nom || '',
    description: dish?.description || '',
    prix: dish?.prix || 0,
    image: dish?.image || null,
    actif: dish?.actif ?? true,
    disponible: dish?.disponible ?? true,
    allergenes: dish?.allergenes || [],
    categorieIds: initCatIds,
    categorieId: dish?.categorieId || '',
    tempsPreparation: dish?.tempsPreparation || '',
    tags: dish?.tags || [],
    apiId: dish?.apiId || null,
    mediaTab: 'photos',
    itemType: dish?.itemType || 'plat',
    typeItem: dish?.typeItem || '',
    diet: dish?.diet || [],
    hasExtras: dish?.hasExtras ?? true,
    devise: dish?.devise || '€',
    tva: dish?.tva ?? 10,
    isAlcool: dish?.isAlcool ?? false,
    indisponible: dish?.indisponible ?? false,
    indispoType: dish?.indispoType || null,
    vendreSeul: dish?.vendreSeul ?? false,
    groupeId: dish?.groupeId || '',
  })

  const [imagePreview, setImagePreview] = useState(dish?.image || null)
  const [tagInput, setTagInput] = useState('')
  const [catSearchInput, setCatSearchInput] = useState('')
  const [catDropdownOpen, setCatDropdownOpen] = useState(false)
  const [indispoOpen, setIndispoOpen] = useState(false)
  const localFileRef = useRef(null)

  const isEdit = !!dish?.apiId

  const allCats = categories
  const filteredCats = catSearchInput.trim()
    ? allCats.filter(c => c.nom.toLowerCase().startsWith(catSearchInput.toLowerCase()) || c.nom.toLowerCase().includes(catSearchInput.toLowerCase()))
    : allCats

  const handleImageSelect = () => { if (localFileRef.current) localFileRef.current.click() }

  const handleFileChange = (e) => {
    const file = e.target.files?.[0]
    if (file) {
      const reader = new FileReader()
      reader.onload = (ev) => {
        setImagePreview(ev.target.result)
        setForm(f => ({ ...f, image: ev.target.result, _imageFile: file }))
      }
      reader.readAsDataURL(file)
    }
  }

  const toggleAllergen = (a) => setForm(f => ({ ...f, allergenes: f.allergenes.includes(a) ? f.allergenes.filter(x => x !== a) : [...f.allergenes, a] }))
  const toggleDiet = (d) => setForm(f => ({ ...f, diet: f.diet.includes(d) ? f.diet.filter(x => x !== d) : [...f.diet, d] }))
  const addTag = () => { if (tagInput.trim() && !form.tags.includes(tagInput.trim()) && form.tags.length < 3) { setForm(f => ({ ...f, tags: [...f.tags, tagInput.trim()] })); setTagInput('') } }
  const removeTag = (t) => setForm(f => ({ ...f, tags: f.tags.filter(x => x !== t) }))

  const addCategory = (cat) => {
    const catId = cat.apiId || cat.id
    if (!form.categorieIds.includes(String(catId))) {
      setForm(f => ({ ...f, categorieIds: [...f.categorieIds, String(catId)], categorieId: f.categorieId || String(catId) }))
    }
    setCatSearchInput('')
    setCatDropdownOpen(false)
  }
  const removeCategory = (catId) => {
    setForm(f => {
      const newIds = f.categorieIds.filter(id => String(id) !== String(catId))
      return { ...f, categorieIds: newIds, categorieId: newIds[0] || '' }
    })
  }

  return (
    <div className="mp-form-page">
      <input type="file" ref={localFileRef} style={{ display: 'none' }} accept="image/jpeg,image/png" onChange={handleFileChange} />

      <button className="mp-back" onClick={onCancel}>
        <ChevronLeft size={16} /> Plats / supplément - {isEdit ? 'modifier plat' : 'créer nouveau plat'}
      </button>

      <div className="mp-dish-form-name-section">
        <input type="text" className="mp-dish-form-name-input" value={form.nom} onChange={e => setForm(f => ({ ...f, nom: e.target.value }))} placeholder="Nom du plat" />
        <span className="mp-dish-form-name-hint">(cliquer pour éditer le nom)</span>
      </div>

      <div className="mp-dish-form-media-section">
        <div className="mp-dish-form-media-left">
          <div className="mp-media-tabs">
            <button className={`mp-media-tab ${form.mediaTab === 'photos' ? 'active' : ''}`} onClick={() => setForm(f => ({ ...f, mediaTab: 'photos' }))}>Photos</button>
            <button className={`mp-media-tab ${form.mediaTab === 'videos' ? 'active' : ''}`} onClick={() => setForm(f => ({ ...f, mediaTab: 'videos' }))}>Vidéos 10s</button>
          </div>
          <div className="mp-dish-form-media-content">
            <div className="mp-image-upload-area-compact" onClick={handleImageSelect}>
              {imagePreview ? (
                <img src={imagePreview} alt="preview" />
              ) : (
                <div className="mp-image-placeholder">
                  <Upload size={24} />
                  <span>Télécharger une image</span>
                </div>
              )}
            </div>
            <div className="mp-image-specs-side">
              <span>Up to 12 MB</span>
              <span>JPEG, PNG</span>
              <span>Height: 550 px</span>
              <span>Width: 440 px</span>
            </div>
          </div>
          <div style={{ textAlign: 'center', marginTop: 10 }}>
            <button className="mp-btn mp-btn-outline" style={{ borderColor: '#700CBF', color: '#700CBF' }} onClick={handleImageSelect}>
              <Plus size={14} /> Ajouter / modifier
            </button>
          </div>
        </div>
        <div className="mp-dish-form-media-right">
          <div className="mp-dish-form-type-radios">
            <label className="mp-radio-label">
              <input type="radio" name="itemType" checked={form.itemType === 'plat'} onChange={() => setForm(f => ({ ...f, itemType: 'plat' }))} />
              <span>Plat</span>
            </label>
            <label className="mp-radio-label">
              <input type="radio" name="itemType" checked={form.itemType === 'supplement'} onChange={() => setForm(f => ({ ...f, itemType: 'supplement' }))} />
              <span>Supplément</span>
            </label>
          </div>
          {form.itemType === 'supplement' && (
            <div className="mp-toggle-row" style={{ marginTop: 8, padding: '8px 0' }}>
              <div>
                <div className="mp-toggle-label">Se vend seul</div>
                <div className="mp-toggle-sub">Ce supplément peut être vendu comme plat</div>
              </div>
              <label className="mp-switch">
                <input type="checkbox" checked={form.vendreSeul || false} onChange={e => setForm(f => ({ ...f, vendreSeul: e.target.checked }))} />
                <span className="mp-switch-slider"></span>
              </label>
            </div>
          )}
          {(form.itemType === 'plat' || form.vendreSeul) && (
            <div className="mp-dish-form-extras-link">
              <label className="mp-checkbox-orange">
                <span className={`mp-checkbox-square ${form.hasExtras ? 'checked' : ''}`}>
                  {form.hasExtras && <Check size={10} color="#fff" />}
                </span>
                <input type="checkbox" checked={form.hasExtras} onChange={e => setForm(f => ({ ...f, hasExtras: e.target.checked }))} style={{ display: 'none' }} />
                <span>Groupes extras & suppléments</span>
              </label>
              <span className="mp-edit-link" onClick={() => onEditExtras && onEditExtras(form)}>Editer</span>
            </div>
          )}
        </div>
      </div>

      <div className="mp-form-card">
        <div className="mp-dish-form-desc-header">
          <span className="mp-form-label" style={{ marginBottom: 0 }}>Description (optionnel)</span>
          <div className="mp-diet-row" style={{ marginTop: 0 }}>
            {DIET_OPTIONS.map(d => (
              <label key={d} className="mp-checkbox-orange">
                <span className={`mp-checkbox-square ${form.diet.includes(d) ? 'checked' : ''}`}>
                  {form.diet.includes(d) && <Check size={10} color="#fff" />}
                </span>
                <input type="checkbox" checked={form.diet.includes(d)} onChange={() => toggleDiet(d)} style={{ display: 'none' }} />
                <span className="mp-diet-label">{DIET_EMOJIS[d] || ''} {d}</span>
              </label>
            ))}
          </div>
        </div>
        <textarea className="mp-textarea" value={form.description} onChange={e => setForm(f => ({ ...f, description: e.target.value }))} placeholder="Tagliatelle, tomates, mozzarella, champignons, etc..." />
      </div>

      <div className="mp-form-card">
        <h3>saisir 3 tags de recherche pour ce plat</h3>
        <div className="mp-dish-form-tag-row">
          <div className="mp-search-box" style={{ flex: 1 }}>
            <Search size={16} />
            <input type="text" value={tagInput} onChange={e => setTagInput(e.target.value)} onKeyDown={e => e.key === 'Enter' && (e.preventDefault(), addTag())} placeholder="Rechercher un tag..." />
          </div>
          {form.tags.map(tag => (
            <span key={tag} className="mp-tag-orange">{tag} <X size={12} onClick={() => removeTag(tag)} /></span>
          ))}
          <button className="mp-dish-form-icon-btn confirm" onClick={addTag}><Check size={14} /></button>
          <button className="mp-dish-form-icon-btn cancel" onClick={() => setTagInput('')}><X size={14} /></button>
        </div>
      </div>

      <div className="mp-form-row-split">
        <div className="mp-form-card" style={{ flex: 1 }}>
          <h3>Type d'item</h3>
          <div className="mp-item-types-row">
            {ITEM_TYPES.map(t => (
              <label key={t} className="mp-radio-label">
                <input type="radio" name="typeItem" checked={form.typeItem === t} onChange={() => setForm(f => ({ ...f, typeItem: t }))} />
                <span>{t}</span>
              </label>
            ))}
          </div>
        </div>
        <div className="mp-form-card" style={{ flex: 1 }}>
          <h3>Liste des allergènes</h3>
          <div className="mp-allergen-list">
            {ALLERGENS.map(a => (
              <label key={a} className="mp-checkbox-orange" onClick={() => toggleAllergen(a)}>
                <span className={`mp-checkbox-square ${form.allergenes.includes(a) ? 'checked' : ''}`}>
                  {form.allergenes.includes(a) && <Check size={10} color="#fff" />}
                </span>
                <span>{a}</span>
              </label>
            ))}
          </div>
        </div>
      </div>

      {(form.itemType === 'plat' || form.vendreSeul) && <div className="mp-form-card">
        <h3>Catégorie</h3>
        <div className="mp-dish-form-tag-row">
          <div className="mp-search-box mp-cat-search-box" style={{ flex: 1, position: 'relative' }}>
            <Search size={16} />
            <input
              type="text"
              value={catSearchInput}
              onChange={e => { setCatSearchInput(e.target.value); setCatDropdownOpen(true) }}
              onFocus={() => setCatDropdownOpen(true)}
              placeholder="Rechercher ou saisir une catégorie pour le plat"
            />
            {catDropdownOpen && (
              <div className="mp-cat-dropdown-list">
                {filteredCats.length === 0 ? (
                  <div className="mp-cat-dropdown-item disabled">Aucune catégorie trouvée</div>
                ) : filteredCats.map(c => {
                  const cId = String(c.apiId || c.id)
                  const isSelected = form.categorieIds.includes(cId)
                  return (
                    <div key={c.id} className={`mp-cat-dropdown-item ${isSelected ? 'selected' : ''}`} onClick={() => addCategory(c)}>
                      {c.nom}{c.typeLabel ? ` ${c.typeLabel}` : ''} {isSelected && <Check size={14} />}
                    </div>
                  )
                })}
              </div>
            )}
          </div>
          <button className="mp-dish-form-icon-btn cancel" onClick={() => { setCatSearchInput(''); setCatDropdownOpen(false) }}><X size={14} /></button>
          <button className="mp-dish-form-icon-btn confirm" onClick={() => setCatDropdownOpen(false)}><Check size={14} /></button>
        </div>
        <div className="mp-tags-list" style={{ marginTop: 10 }}>
          {form.categorieIds.map(catId => {
            const cat = allCats.find(c => String(c.apiId) === String(catId) || String(c.id) === String(catId))
            const label = cat ? `${cat.nom}${cat.typeLabel ? ` ${cat.typeLabel}` : ''}` : catId
            return <span key={catId} className="mp-tag-orange">{label} <X size={12} onClick={() => removeCategory(catId)} /></span>
          })}
        </div>
      </div>}

      {form.itemType === 'supplement' && !form.vendreSeul && (
        <div className="mp-form-card">
          <h3>Groupe de suppléments</h3>
          <select className="mp-select" value={form.groupeId || ''} onChange={e => setForm(f => ({ ...f, groupeId: e.target.value }))}>
            <option value="">Aucun groupe</option>
          </select>
        </div>
      )}

      <div className="mp-form-card">
        <div className="mp-prix-alcool-row">
          <div style={{ flex: 1 }}>
            <h3>Prix TTC</h3>
            <div className="mp-prix-row">
              <div className="mp-prix-field">
                <select className="mp-devise-select mp-devise-select-orange" value={form.devise} onChange={e => setForm(f => ({ ...f, devise: e.target.value }))}>
                  <option value="€">€</option>
                  <option value="$">$</option>
                  <option value="£">£</option>
                </select>
                <input type="number" step="0.01" min="0" className="mp-prix-input" value={form.prix} onChange={e => setForm(f => ({ ...f, prix: parseFloat(e.target.value) || 0 }))} placeholder="12,50" />
              </div>
              <div className="mp-tva-field">
                <label className="mp-form-label">TVA (taxe rate)</label>
                <div className="mp-input-unit">
                  <input type="number" min="0" max="100" value={form.tva} onChange={e => setForm(f => ({ ...f, tva: parseFloat(e.target.value) || 0 }))} />
                  <span className="mp-unit">%</span>
                </div>
              </div>
            </div>
          </div>
          <div className="mp-alcool-section">
            <h3>Cet item est un alcool</h3>
            <div className="mp-radio-row">
              <label className="mp-radio-label">
                <input type="radio" name="isAlcool" checked={form.isAlcool === true} onChange={() => setForm(f => ({ ...f, isAlcool: true }))} />
                <span>Oui</span>
              </label>
              <label className="mp-radio-label">
                <input type="radio" name="isAlcool" checked={form.isAlcool === false} onChange={() => setForm(f => ({ ...f, isAlcool: false }))} />
                <span>Non</span>
              </label>
            </div>
          </div>
        </div>
      </div>

      <div className="mp-form-bottom-actions mp-dish-actions">
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={() => onSave({ ...form })} disabled={!form.nom.trim()}>
          {isEdit ? 'Modifier' : 'Créer'}
        </button>
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={() => {
          if (isEdit) { onCancel() }
        }}>
          <Trash2 size={14} /> Supprimer
        </button>
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={() => {
          const dup = { ...form, apiId: null, nom: form.nom + ' (copie)' }
          onSave(dup)
        }}>
          <Copy size={14} /> Dupliquer
        </button>
      </div>

      <div className="mp-indispo-floating">
        <label className="mp-switch">
          <input type="checkbox" checked={form.indisponible} onChange={e => setForm(f => ({ ...f, indisponible: e.target.checked, indispoType: e.target.checked ? 'nouvel_ordre' : null }))} />
          <span className="mp-switch-slider"></span>
        </label>
        <div className="mp-indispo-floating-label" onClick={() => setIndispoOpen(!indispoOpen)}>
          <span>Indisponibilité</span>
          <ChevronDown size={14} className={indispoOpen ? 'rotated' : ''} />
        </div>
        {indispoOpen && (
          <div className="mp-indispo-floating-options">
            <label className="mp-radio-label">
              <input type="radio" name="indispoType" checked={form.indispoType === 'aujourdhui'} onChange={() => setForm(f => ({ ...f, indisponible: true, indispoType: 'aujourdhui' }))} />
              <span>Indisponible aujourd'hui</span>
            </label>
            <label className="mp-radio-label">
              <input type="radio" name="indispoType" checked={form.indispoType === 'nouvel_ordre'} onChange={() => setForm(f => ({ ...f, indisponible: true, indispoType: 'nouvel_ordre' }))} />
              <span>Indisponible jusqu'à nouvel ordre</span>
            </label>
          </div>
        )}
      </div>
    </div>
  )
}

function SupplementForm({ supplement, onSave, onCancel, groups, categories }) {
  const DIET_EMOJIS = { 'Halal': '🔴', 'Vegan': '🌱', 'Végétarien': '🥬', 'Sans gluten': '🌾', 'Kasher': '⭐' }

  const initCatIds = supplement?.categorieIds || (supplement?.categorieId ? [supplement.categorieId] : [])

  const [form, setForm] = useState({
    nom: supplement?.nom || '',
    description: supplement?.description || '',
    prix: supplement?.prix || 0,
    actif: supplement?.actif ?? true,
    groupeId: supplement?.groupeId || '',
    apiId: supplement?.apiId || null,
    devise: supplement?.devise || '€',
    image: supplement?.image || null,
    tva: supplement?.tva ?? 10,
    diet: supplement?.diet || [],
    allergenes: supplement?.allergenes || [],
    indisponible: supplement?.indisponible ?? false,
    indispoType: supplement?.indispoType || null,
    vendreSeul: supplement?.vendreSeul ?? false,
    categorieIds: initCatIds,
    hasExtras: supplement?.hasExtras ?? false,
    itemType: supplement?.itemType || 'supplement',
    tags: supplement?.tags || [],
  })

  const [imagePreview, setImagePreview] = useState(supplement?.image || null)
  const [tagInput, setTagInput] = useState('')
  const [catSearchInput, setCatSearchInput] = useState('')
  const [catDropdownOpen, setCatDropdownOpen] = useState(false)
  const [indispoOpen, setIndispoOpen] = useState(false)
  const localFileRef = useRef(null)

  const isEdit = !!supplement?.apiId

  const allCats = categories || []
  const filteredCats = catSearchInput.trim()
    ? allCats.filter(c => c.nom.toLowerCase().startsWith(catSearchInput.toLowerCase()) || c.nom.toLowerCase().includes(catSearchInput.toLowerCase()))
    : allCats

  const handleImageSelect = () => { if (localFileRef.current) localFileRef.current.click() }

  const handleFileChange = (e) => {
    const file = e.target.files?.[0]
    if (file) {
      const reader = new FileReader()
      reader.onload = (ev) => {
        setImagePreview(ev.target.result)
        setForm(f => ({ ...f, image: ev.target.result, _imageFile: file }))
      }
      reader.readAsDataURL(file)
    }
  }

  const toggleAllergen = (a) => setForm(f => ({ ...f, allergenes: f.allergenes.includes(a) ? f.allergenes.filter(x => x !== a) : [...f.allergenes, a] }))
  const toggleDiet = (d) => setForm(f => ({ ...f, diet: f.diet.includes(d) ? f.diet.filter(x => x !== d) : [...f.diet, d] }))
  const addTag = () => { if (tagInput.trim() && !form.tags.includes(tagInput.trim()) && form.tags.length < 3) { setForm(f => ({ ...f, tags: [...f.tags, tagInput.trim()] })); setTagInput('') } }
  const removeTag = (t) => setForm(f => ({ ...f, tags: f.tags.filter(x => x !== t) }))

  const addCategory = (cat) => {
    const catId = cat.apiId || cat.id
    if (!form.categorieIds.includes(String(catId))) {
      setForm(f => ({ ...f, categorieIds: [...f.categorieIds, String(catId)] }))
    }
    setCatSearchInput('')
    setCatDropdownOpen(false)
  }
  const removeCategory = (catId) => {
    setForm(f => ({ ...f, categorieIds: f.categorieIds.filter(id => String(id) !== String(catId)) }))
  }

  return (
    <div className="mp-form-page">
      <input type="file" ref={localFileRef} style={{ display: 'none' }} accept="image/jpeg,image/png" onChange={handleFileChange} />

      <button className="mp-back" onClick={onCancel}>
        <ChevronLeft size={16} /> Plats / supplément - {isEdit ? 'modifier supplément' : 'créer nouveau supplément'}
      </button>

      <div className="mp-dish-form-name-section">
        <input type="text" className="mp-dish-form-name-input" value={form.nom} onChange={e => setForm(f => ({ ...f, nom: e.target.value }))} placeholder="Nom du supplément" />
        <span className="mp-dish-form-name-hint">(cliquer pour éditer le nom)</span>
      </div>

      <div className="mp-dish-form-media-section">
        <div className="mp-dish-form-media-left">
          <div className="mp-media-tabs">
            <button className="mp-media-tab active">Photos</button>
          </div>
          <div className="mp-dish-form-media-content">
            <div className="mp-image-upload-area-compact" onClick={handleImageSelect}>
              {imagePreview ? (
                <img src={imagePreview} alt="preview" />
              ) : (
                <div className="mp-image-placeholder">
                  <Upload size={24} />
                  <span>Télécharger une image</span>
                </div>
              )}
            </div>
            <div className="mp-image-specs-side">
              <span>Up to 12 MB</span>
              <span>JPEG, PNG</span>
              <span>Height: 550 px</span>
              <span>Width: 440 px</span>
            </div>
          </div>
          <div style={{ textAlign: 'center', marginTop: 10 }}>
            <button className="mp-btn mp-btn-outline" style={{ borderColor: '#700CBF', color: '#700CBF' }} onClick={handleImageSelect}>
              <Plus size={14} /> Ajouter / modifier
            </button>
          </div>
        </div>
        <div className="mp-dish-form-media-right">
          <div className="mp-dish-form-type-radios">
            <label className="mp-radio-label">
              <input type="radio" name="suppItemType" checked={form.itemType === 'plat'} onChange={() => setForm(f => ({ ...f, itemType: 'plat' }))} />
              <span>Plat</span>
            </label>
            <label className="mp-radio-label">
              <input type="radio" name="suppItemType" checked={form.itemType === 'supplement'} onChange={() => setForm(f => ({ ...f, itemType: 'supplement' }))} />
              <span>Supplément</span>
            </label>
          </div>
          <div className="mp-toggle-row" style={{ marginTop: 16 }}>
            <div>
              <div className="mp-toggle-label">Se vend seul</div>
              <div className="mp-toggle-sub">Ce supplément peut aussi se vendre comme plat</div>
            </div>
            <label className="mp-switch">
              <input type="checkbox" checked={form.vendreSeul} onChange={e => setForm(f => ({ ...f, vendreSeul: e.target.checked }))} />
              <span className="mp-switch-slider"></span>
            </label>
          </div>
          {form.vendreSeul && (
            <div className="mp-dish-form-extras-link" style={{ marginTop: 12 }}>
              <label className="mp-checkbox-orange">
                <span className={`mp-checkbox-square ${form.hasExtras ? 'checked' : ''}`}>
                  {form.hasExtras && <Check size={10} color="#fff" />}
                </span>
                <input type="checkbox" checked={form.hasExtras} onChange={e => setForm(f => ({ ...f, hasExtras: e.target.checked }))} style={{ display: 'none' }} />
                <span>Groupes extras & suppléments</span>
              </label>
              <span className="mp-edit-link">Editer</span>
            </div>
          )}
        </div>
      </div>

      <div className="mp-form-card">
        <div className="mp-dish-form-desc-header">
          <span className="mp-form-label" style={{ marginBottom: 0 }}>Description (optionnel)</span>
          <div className="mp-diet-row" style={{ marginTop: 0 }}>
            {DIET_OPTIONS.map(d => (
              <label key={d} className="mp-checkbox-orange">
                <span className={`mp-checkbox-square ${form.diet.includes(d) ? 'checked' : ''}`}>
                  {form.diet.includes(d) && <Check size={10} color="#fff" />}
                </span>
                <input type="checkbox" checked={form.diet.includes(d)} onChange={() => toggleDiet(d)} style={{ display: 'none' }} />
                <span className="mp-diet-label">{DIET_EMOJIS[d] || ''} {d}</span>
              </label>
            ))}
          </div>
        </div>
        <textarea className="mp-textarea" value={form.description} onChange={e => setForm(f => ({ ...f, description: e.target.value }))} placeholder="Description du supplément..." />
      </div>

      <div className="mp-form-row-split">
        <div className="mp-form-card" style={{ flex: 1 }}>
          <h3>Groupe de suppléments</h3>
          <select className="mp-select" value={form.groupeId} onChange={e => setForm(f => ({ ...f, groupeId: e.target.value }))}>
            <option value="">Aucun groupe</option>
            {groups.map(g => <option key={g.id} value={g.apiId || g.id}>{g.nom}</option>)}
          </select>
          <div className="mp-toggle-row" style={{ marginTop: 16 }}>
            <div>
              <div className="mp-toggle-label">Supplément actif</div>
              <div className="mp-toggle-sub">Rendre ce supplément disponible</div>
            </div>
            <label className="mp-switch">
              <input type="checkbox" checked={form.actif} onChange={e => setForm(f => ({ ...f, actif: e.target.checked }))} />
              <span className="mp-switch-slider"></span>
            </label>
          </div>
        </div>
        <div className="mp-form-card" style={{ flex: 1 }}>
          <h3>Liste des allergènes</h3>
          <div className="mp-allergen-list">
            {ALLERGENS.map(a => (
              <label key={a} className="mp-checkbox-orange" onClick={() => toggleAllergen(a)}>
                <span className={`mp-checkbox-square ${form.allergenes.includes(a) ? 'checked' : ''}`}>
                  {form.allergenes.includes(a) && <Check size={10} color="#fff" />}
                </span>
                <span>{a}</span>
              </label>
            ))}
          </div>
        </div>
      </div>

      <div className="mp-form-card">
        <div className="mp-prix-alcool-row">
          <div style={{ flex: 1 }}>
            <h3>Prix TTC</h3>
            <div className="mp-prix-row">
              <div className="mp-prix-field">
                <select className="mp-devise-select mp-devise-select-orange" value={form.devise} onChange={e => setForm(f => ({ ...f, devise: e.target.value }))}>
                  <option value="€">€</option>
                  <option value="$">$</option>
                  <option value="£">£</option>
                </select>
                <input type="number" step="0.01" min="0" className="mp-prix-input" value={form.prix} onChange={e => setForm(f => ({ ...f, prix: parseFloat(e.target.value) || 0 }))} placeholder="12,50" />
              </div>
              <div className="mp-tva-field">
                <label className="mp-form-label">TVA (taxe rate)</label>
                <div className="mp-input-unit">
                  <input type="number" min="0" max="100" value={form.tva} onChange={e => setForm(f => ({ ...f, tva: parseFloat(e.target.value) || 0 }))} />
                  <span className="mp-unit">%</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {form.vendreSeul && (
        <div className="mp-form-card">
          <h3>Catégorie</h3>
          <div className="mp-dish-form-tag-row">
            <div className="mp-search-box mp-cat-search-box" style={{ flex: 1, position: 'relative' }}>
              <Search size={16} />
              <input
                type="text"
                value={catSearchInput}
                onChange={e => { setCatSearchInput(e.target.value); setCatDropdownOpen(true) }}
                onFocus={() => setCatDropdownOpen(true)}
                placeholder="Rechercher ou saisir une catégorie"
              />
              {catDropdownOpen && (
                <div className="mp-cat-dropdown-list">
                  {filteredCats.length === 0 ? (
                    <div className="mp-cat-dropdown-item disabled">Aucune catégorie trouvée</div>
                  ) : filteredCats.map(c => {
                    const cId = String(c.apiId || c.id)
                    const isSelected = form.categorieIds.includes(cId)
                    return (
                      <div key={c.id} className={`mp-cat-dropdown-item ${isSelected ? 'selected' : ''}`} onClick={() => addCategory(c)}>
                        {c.nom}{c.typeLabel ? ` ${c.typeLabel}` : ''} {isSelected && <Check size={14} />}
                      </div>
                    )
                  })}
                </div>
              )}
            </div>
            <button className="mp-dish-form-icon-btn cancel" onClick={() => { setCatSearchInput(''); setCatDropdownOpen(false) }}><X size={14} /></button>
            <button className="mp-dish-form-icon-btn confirm" onClick={() => setCatDropdownOpen(false)}><Check size={14} /></button>
          </div>
          <div className="mp-tags-list" style={{ marginTop: 10 }}>
            {form.categorieIds.map(catId => {
              const cat = allCats.find(c => String(c.apiId) === String(catId) || String(c.id) === String(catId))
              const label = cat ? `${cat.nom}${cat.typeLabel ? ` ${cat.typeLabel}` : ''}` : catId
              return <span key={catId} className="mp-tag-orange">{label} <X size={12} onClick={() => removeCategory(catId)} /></span>
            })}
          </div>
        </div>
      )}

      <div className="mp-form-bottom-actions mp-dish-actions">
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={() => onSave({ ...form })} disabled={!form.nom.trim()}>
          {isEdit ? 'Modifier' : 'Créer'}
        </button>
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={() => {
          if (isEdit) { onCancel() }
        }}>
          <Trash2 size={14} /> Supprimer
        </button>
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={() => {
          const dup = { ...form, apiId: null, nom: form.nom + ' (copie)' }
          onSave(dup)
        }}>
          <Copy size={14} /> Dupliquer
        </button>
      </div>

      <div className="mp-indispo-floating">
        <label className="mp-switch">
          <input type="checkbox" checked={form.indisponible} onChange={e => setForm(f => ({ ...f, indisponible: e.target.checked, indispoType: e.target.checked ? 'nouvel_ordre' : null }))} />
          <span className="mp-switch-slider"></span>
        </label>
        <div className="mp-indispo-floating-label" onClick={() => setIndispoOpen(!indispoOpen)}>
          <span>Indisponibilité</span>
          <ChevronDown size={14} className={indispoOpen ? 'rotated' : ''} />
        </div>
        {indispoOpen && (
          <div className="mp-indispo-floating-options">
            <label className="mp-radio-label">
              <input type="radio" name="suppIndispoType" checked={form.indispoType === 'aujourdhui'} onChange={() => setForm(f => ({ ...f, indisponible: true, indispoType: 'aujourdhui' }))} />
              <span>Indisponible aujourd'hui</span>
            </label>
            <label className="mp-radio-label">
              <input type="radio" name="suppIndispoType" checked={form.indispoType === 'nouvel_ordre'} onChange={() => setForm(f => ({ ...f, indisponible: true, indispoType: 'nouvel_ordre' }))} />
              <span>Indisponible jusqu'à nouvel ordre</span>
            </label>
          </div>
        )}
      </div>
    </div>
  )
}

function GroupForm({ group, onSave, onCancel, supplements, dishes, groups }) {
  const [form, setForm] = useState({
    nom: group?.nom || '',
    description: group?.description || '',
    type: group?.type || 'multiple',
    obligatoire: group?.obligatoire ?? false,
    min: group?.min ?? 0,
    max: group?.max ?? '',
    actif: group?.actif ?? true,
    supplementIds: group?.supplementIds || [],
    platIds: group?.platIds || [],
    subGroupIds: group?.subGroupIds || [],
    apiId: group?.apiId || null,
  })

  const [suppSearch, setSuppSearch] = useState('')

  const isEdit = !!group?.apiId

  const toggleSupplement = (supp) => {
    const sid = supp.apiId || supp.id
    setForm(f => ({
      ...f,
      supplementIds: f.supplementIds.some(id => String(id) === String(sid))
        ? f.supplementIds.filter(id => String(id) !== String(sid))
        : [...f.supplementIds, sid]
    }))
  }

  const toggleDish = (dish) => {
    const did = dish.apiId || dish.id
    setForm(f => ({
      ...f,
      platIds: f.platIds.some(id => String(id) === String(did))
        ? f.platIds.filter(id => String(id) !== String(did))
        : [...f.platIds, did]
    }))
  }

  return (
    <div className="mp-form-page">
      <button className="mp-back" onClick={onCancel}>
        <ChevronLeft size={16} /> Retour
      </button>

      <h2 className="mp-form-page-title">{isEdit ? 'Modifier le groupe' : "Créer un groupe d'extras"}</h2>

      <div className="mp-form-card">
        <h3>Informations</h3>
        <div className="mp-field">
          <label className="mp-form-label">Nom du groupe *</label>
          <input type="text" className="mp-input" value={form.nom} onChange={e => setForm(f => ({ ...f, nom: e.target.value }))} placeholder="Ex: Choix de la sauce" />
        </div>
        <div className="mp-field">
          <label className="mp-form-label">Description</label>
          <textarea className="mp-textarea" value={form.description} onChange={e => setForm(f => ({ ...f, description: e.target.value }))} placeholder="Ex: Choisissez votre sauce préférée" />
        </div>
      </div>

      <div className="mp-form-card">
        <h3>Règles de sélection</h3>
        <div className="mp-field">
          <label className="mp-form-label">Type de choix</label>
          <select className="mp-select" value={form.type} onChange={e => setForm(f => ({ ...f, type: e.target.value }))}>
            <option value="multiple">Choix multiple</option>
            <option value="unique">Choix unique</option>
          </select>
        </div>
        <div className="mp-toggle-row">
          <div>
            <div className="mp-toggle-label">Obligatoire</div>
            <div className="mp-toggle-sub">Le client doit faire un choix dans ce groupe</div>
          </div>
          <label className="mp-switch">
            <input type="checkbox" checked={form.obligatoire} onChange={e => setForm(f => ({ ...f, obligatoire: e.target.checked }))} />
            <span className="mp-switch-slider"></span>
          </label>
        </div>
        <div className="mp-form-grid" style={{ marginTop: 16 }}>
          <div className="mp-field">
            <label className="mp-form-label">Nombre minimum</label>
            <input type="number" className="mp-input" min="0" value={form.min} onChange={e => setForm(f => ({ ...f, min: parseInt(e.target.value) || 0 }))} />
          </div>
          <div className="mp-field">
            <label className="mp-form-label">Nombre maximum</label>
            <input type="number" className="mp-input" min="0" value={form.max} onChange={e => setForm(f => ({ ...f, max: e.target.value ? parseInt(e.target.value) : '' }))} placeholder="Illimité" />
          </div>
        </div>
        <div className="mp-toggle-row">
          <div>
            <div className="mp-toggle-label">Groupe actif</div>
          </div>
          <label className="mp-switch">
            <input type="checkbox" checked={form.actif} onChange={e => setForm(f => ({ ...f, actif: e.target.checked }))} />
            <span className="mp-switch-slider"></span>
          </label>
        </div>
      </div>

      <div className="mp-form-card">
        <h3>Suppléments dans ce groupe</h3>
        {supplements.length === 0 ? (
          <p className="mp-form-empty-text">Aucun supplément disponible. Créez d'abord des suppléments.</p>
        ) : (
          <>
            <div className="mp-search-box" style={{ marginBottom: 12 }}>
              <Search size={16} />
              <input type="text" placeholder="Rechercher un supplément..." value={suppSearch} onChange={e => setSuppSearch(e.target.value)} />
              {suppSearch && <X size={14} className="mp-search-clear" onClick={() => setSuppSearch('')} />}
            </div>
            <div className="mp-checklist">
              {supplements.filter(supp => !suppSearch.trim() || supp.nom.toLowerCase().includes(suppSearch.toLowerCase())).map(supp => {
                const isSelected = form.supplementIds.some(id => String(id) === String(supp.apiId) || String(id) === String(supp.id))
                return (
                  <div key={supp.id} className={`mp-checklist-item ${isSelected ? 'selected' : ''}`} onClick={() => toggleSupplement(supp)}>
                    <div className={`mp-check-box ${isSelected ? 'checked' : ''}`}>
                      {isSelected && <Check size={12} color="#fff" />}
                    </div>
                    <span className="mp-checklist-name">{supp.nom}</span>
                    <span className="mp-checklist-price">{supp.prix > 0 ? `+${Number(supp.prix).toFixed(2)} €` : 'Gratuit'}</span>
                  </div>
                )
              })}
            </div>
          </>
        )}
      </div>

      <div className="mp-form-card">
        <h3>Groupes extras existants</h3>
        {(groups || []).filter(g => String(g.id) !== String(group?.id) && String(g.apiId) !== String(group?.apiId)).length === 0 ? (
          <p className="mp-form-empty-text">Aucun autre groupe disponible.</p>
        ) : (
          <div className="mp-checklist">
            {(groups || []).filter(g => String(g.id) !== String(group?.id) && String(g.apiId) !== String(group?.apiId)).map(g => {
              const gid = g.apiId || g.id
              const isSelected = form.subGroupIds.some(id => String(id) === String(gid))
              return (
                <div key={g.id} className={`mp-checklist-item ${isSelected ? 'selected' : ''}`} onClick={() => {
                  const sid = g.apiId || g.id
                  setForm(f => ({
                    ...f,
                    subGroupIds: f.subGroupIds.some(id => String(id) === String(sid))
                      ? f.subGroupIds.filter(id => String(id) !== String(sid))
                      : [...f.subGroupIds, sid]
                  }))
                }}>
                  <div className={`mp-check-box ${isSelected ? 'checked' : ''}`}>
                    {isSelected && <Check size={12} color="#fff" />}
                  </div>
                  <span className="mp-checklist-name">{g.nom}</span>
                  <span className="mp-checklist-price">{g.type === 'unique' ? 'Choix unique' : 'Choix multiple'}</span>
                </div>
              )
            })}
          </div>
        )}
      </div>

      <div className="mp-form-card">
        <h3>Plats concernés</h3>
        {dishes.length === 0 ? (
          <p className="mp-form-empty-text">Aucun plat disponible. Créez d'abord des plats.</p>
        ) : (
          <div className="mp-checklist">
            {dishes.map(dish => {
              const isSelected = form.platIds.some(id => String(id) === String(dish.apiId) || String(id) === String(dish.id))
              return (
                <div key={dish.id} className={`mp-checklist-item ${isSelected ? 'selected' : ''}`} onClick={() => toggleDish(dish)}>
                  <div className={`mp-check-box ${isSelected ? 'checked' : ''}`}>
                    {isSelected && <Check size={12} color="#fff" />}
                  </div>
                  <span className="mp-checklist-name">{dish.nom}</span>
                  <span className="mp-checklist-price">{Number(dish.prix).toFixed(2)} €</span>
                </div>
              )
            })}
          </div>
        )}
      </div>

      <div className="mp-form-bottom-actions">
        <button className="mp-btn mp-btn-cta-orange" onClick={() => onSave(form)} disabled={!form.nom.trim()}>
          <Check size={16} /> {isEdit ? 'Modifier' : 'Créer'}
        </button>
        <button className="mp-btn mp-btn-outline" onClick={onCancel}>Annuler</button>
      </div>
    </div>
  )
}

function DishExtrasPage({ dishName, dishId, suppGroups, supplements, onBack, onSave, onEditCondition, conditions: externalConditions, conditionPricesMap: externalPricesMap, onRemoveConditionComponent, onUpdateConditionPrice }) {
  const [expandedGroups, setExpandedGroups] = useState({})
  const [searchGroup, setSearchGroup] = useState('')
  const [showSearchDropdown, setShowSearchDropdown] = useState(false)
  const [showToast, setShowToast] = useState(false)
  const [contextMenu, setContextMenu] = useState(null)
  const [itemPrices, setItemPrices] = useState({})
  const [dragGroupIdx, setDragGroupIdx] = useState(null)
  const [dragItemData, setDragItemData] = useState(null)
  const [groupOrder, setGroupOrder] = useState(() => suppGroups.map(g => g.id))

  const conditions = externalConditions || []
  const conditionPricesMap = externalPricesMap || {}

  useEffect(() => {
    setGroupOrder(suppGroups.map(g => g.id))
  }, [suppGroups])

  useEffect(() => {
    const initial = {}
    supplements.forEach(s => { initial[s.id] = s.prix || 0 })
    setItemPrices(initial)
  }, [supplements])

  const toggleGroup = (gId) => setExpandedGroups(p => ({ ...p, [gId]: !p[gId] }))
  const expandAll = () => { const all = {}; suppGroups.forEach(g => { all[g.id] = true }); setExpandedGroups(all) }
  const collapseAll = () => setExpandedGroups({})
  const updatePrice = (itemId, val) => setItemPrices(p => ({ ...p, [itemId]: parseFloat(val) || 0 }))

  const handleContextMenu = (e, item) => {
    e.preventDefault()
    setContextMenu({ x: e.clientX, y: e.clientY, item })
  }

  const handleSave = () => {
    setShowToast(true)
    setTimeout(() => setShowToast(false), 3000)
    if (onSave) onSave()
  }

  const removeItemFromGroup = (suppId) => {
    setContextMenu(null)
  }

  useEffect(() => {
    const closeCtx = () => setContextMenu(null)
    window.addEventListener('click', closeCtx)
    return () => window.removeEventListener('click', closeCtx)
  }, [])

  const searchResults = searchGroup.length > 0
    ? [...suppGroups.filter(g => g.nom.toLowerCase().includes(searchGroup.toLowerCase()))]
    : []

  const getItemConditions = (suppId) => {
    const itemConditions = []
    conditions.forEach(cond => {
      const condGroup = suppGroups.find(g => g.id === cond.id) || supplements.find(s => s.id === cond.id)
      if (!condGroup) return
      const condKey = cond.id
      if (conditionPricesMap[suppId] && conditionPricesMap[suppId][condKey]) {
        const condSupps = condGroup.supplementIds
          ? supplements.filter(s => (condGroup.supplementIds || []).includes(s.id))
          : [condGroup]
        itemConditions.push({ condition: cond, condGroup, components: condSupps, prices: conditionPricesMap[suppId][condKey] })
      }
    })
    return itemConditions
  }

  return (
    <div className="mp-extras-page">
      <button className="mp-back" onClick={onBack}>
        <ChevronLeft size={16} /> {dishName} - Groupes extras & groupes suppléments
      </button>

      <div className="mp-extras-toolbar">
        <div className="mp-search-box" style={{ flex: 1, maxWidth: 400, position: 'relative' }}>
          <Search size={16} />
          <input type="text" value={searchGroup} onChange={e => { setSearchGroup(e.target.value); setShowSearchDropdown(true) }} onFocus={() => setShowSearchDropdown(true)} onBlur={() => setTimeout(() => setShowSearchDropdown(false), 200)} placeholder="Rechercher groupes extr..." />
          {showSearchDropdown && searchResults.length > 0 && (
            <div className="mp-condition-dropdown">
              {searchResults.map(item => (
                <div key={item.id} className="mp-condition-dropdown-item" onClick={() => { setSearchGroup(''); setShowSearchDropdown(false) }}>
                  <span>{item.nom}</span>
                </div>
              ))}
            </div>
          )}
        </div>
        <button className="mp-btn mp-btn-orange" style={{ borderRadius: 90 }}>Ajouter</button>
      </div>

      <div className="mp-extras-actions-row">
        <span className="mp-edit-link" onClick={expandAll}>Tout déplier</span>
        <span style={{ color: '#ccc' }}>|</span>
        <span className="mp-edit-link" onClick={collapseAll}>Tout rétrécir</span>
        <span className="mp-edit-link" style={{ marginLeft: 'auto' }} onClick={onEditCondition}>Editer une condition</span>
      </div>

      {showToast && (
        <div className="mp-toast-success" style={{ position: 'fixed', top: 24, right: 24 }}>
          <Check size={16} /> Vos modifications ont bien été enregistrées !
        </div>
      )}

      {groupOrder.map(gId => suppGroups.find(g => g.id === gId)).filter(Boolean).filter(g => !searchGroup || g.nom.toLowerCase().includes(searchGroup.toLowerCase())).map((group, idx) => {
        const isExpanded = expandedGroups[group.id] !== false
        const groupSupps = supplements.filter(s =>
          (group.supplementIds || []).some(sid => String(sid) === String(s.apiId) || String(sid) === String(s.id))
        )
        const typeLabel = group.type === 'unique' ? '(type : supplément)' : '(type : groupe extra)'

        return (
          <div key={group.id} className="mp-extras-group" draggable onDragStart={() => setDragGroupIdx(idx)} onDragOver={e => e.preventDefault()} onDrop={() => {
            if (dragGroupIdx !== null && dragGroupIdx !== idx) {
              setGroupOrder(prev => {
                const arr = [...prev]
                const [moved] = arr.splice(dragGroupIdx, 1)
                arr.splice(idx, 0, moved)
                return arr
              })
            }
            setDragGroupIdx(null)
          }}>
            <div className="mp-extras-group-header" onClick={() => toggleGroup(group.id)}>
              <label className="mp-checkbox-orange" onClick={e => e.stopPropagation()}>
                <span className="mp-checkbox-square"></span>
              </label>
              <ChevronDown size={16} className={`mp-extras-chevron ${isExpanded ? '' : 'collapsed'}`} />
              <span className="mp-extras-group-name">{group.nom}</span>
              <span className="mp-extras-group-type">{typeLabel}</span>
              <button className="mp-icon-btn danger" style={{ marginLeft: 'auto' }} onClick={e => { e.stopPropagation() }}>
                <Trash2 size={14} />
              </button>
            </div>
            {isExpanded && (
              <div className="mp-extras-group-body">
                {groupSupps.length === 0 ? (
                  <div className="mp-extras-empty">Aucun supplément dans ce groupe</div>
                ) : groupSupps.map((supp, suppIdx) => {
                  const itemConds = getItemConditions(supp.id)
                  const hasConditions = itemConds.length > 0

                  return (
                    <div key={supp.id} className={`mp-extras-item ${hasConditions ? 'mp-extras-item-conditioned' : ''}`} onContextMenu={e => handleContextMenu(e, supp)} draggable onDragStart={e => { e.stopPropagation(); setDragItemData({ groupId: group.id, idx: suppIdx }) }} onDragOver={e => { e.preventDefault(); e.stopPropagation() }} onDrop={e => { e.stopPropagation(); setDragItemData(null) }}>
                      <label className="mp-checkbox-orange" onClick={e => e.stopPropagation()}>
                        <span className="mp-checkbox-square"></span>
                      </label>
                      <GripVertical size={14} className="mp-drag active" />
                      {hasConditions && <span className="mp-item-color-dot" />}
                      <span className="mp-extras-item-name">{supp.nom}</span>

                      {hasConditions ? (
                        <div className="mp-stacked-conditions">
                          {itemConds.map(({ condition, components, prices }) => (
                            <div key={condition.id} className="mp-condition-row">
                              <span className="mp-condition-row-label">{condition.nom}</span>
                              <div className="mp-condition-prices-group">
                                {components.map(comp => {
                                  if (prices[comp.id] === undefined) return null
                                  return (
                                    <div key={comp.id} className="mp-condition-price-cell">
                                      <span className="mp-condition-price-label">× {comp.nom}</span>
                                      <div className="mp-price-badge">
                                        <span className="mp-price-badge-euro">€</span>
                                        <input type="number" step="0.01" min="0" className="mp-price-badge-input"
                                          value={prices[comp.id] ?? 0}
                                          onChange={e => onUpdateConditionPrice && onUpdateConditionPrice(supp.id, condition.id, comp.id, e.target.value)}
                                          onClick={e => e.stopPropagation()}
                                        />
                                      </div>
                                      {onRemoveConditionComponent && (
                                        <button className="mp-condition-comp-remove" onClick={e => { e.stopPropagation(); onRemoveConditionComponent(supp.id, condition.id, comp.id) }} title="Supprimer cette option">×</button>
                                      )}
                                    </div>
                                  )
                                })}
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <div className="mp-price-badge">
                          <span className="mp-price-badge-euro">€</span>
                          <input type="number" step="0.01" min="0" className="mp-price-badge-input" value={itemPrices[supp.id] ?? supp.prix} onChange={e => updatePrice(supp.id, e.target.value)} />
                        </div>
                      )}
                    </div>
                  )
                })}
              </div>
            )}
          </div>
        )
      })}

      {contextMenu && (
        <div className="mp-context-menu" style={{ top: contextMenu.y, left: contextMenu.x }} onClick={e => e.stopPropagation()}>
          <button className="mp-context-close" onClick={() => setContextMenu(null)}>
            <X size={14} />
          </button>
          <div className="mp-context-menu-item" onClick={() => { onEditCondition(); setContextMenu(null) }}>Éditer une condition</div>
          <div className="mp-context-menu-item danger" onClick={() => removeItemFromGroup(contextMenu.item.id)}>Supprimer de la liste</div>
        </div>
      )}

      <div className="mp-form-bottom-actions mp-dish-actions">
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={handleSave}>
          Enregistrer
        </button>
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={onBack}>
          <Trash2 size={14} /> Supprimer
        </button>
      </div>
    </div>
  )
}

function ConditionEditorPage({ dishName, dishId, suppGroups, supplements, onBack, onSave, existingConditions, existingPricesMap }) {
  const [searchTerm, setSearchTerm] = useState('')
  const [showDropdown, setShowDropdown] = useState(false)
  const [expandedGroups, setExpandedGroups] = useState({})
  const [toast, setToast] = useState(null)
  const [conditionDropdownOpen, setConditionDropdownOpen] = useState(false)

  const allConditionSources = [
    ...suppGroups.map(g => ({ ...g, _searchType: 'group' })),
    ...supplements.map(s => ({ ...s, _searchType: 'supplement' })),
  ]

  const initExisting = () => {
    const conds = (existingConditions || []).map(ec => {
      const found = allConditionSources.find(s => s.id === ec.id)
      return found || ec
    })
    const checked = {}
    const pm = existingPricesMap ? JSON.parse(JSON.stringify(existingPricesMap)) : {}
    Object.keys(pm).forEach(suppId => {
      if (Object.keys(pm[suppId]).length > 0) {
        checked[suppId] = {}
        Object.keys(pm[suppId]).forEach(condId => {
          checked[suppId][condId] = true
        })
      }
    })
    return { conds, checked, pm }
  }

  const existing = useRef(initExisting())
  const [selectedConditions, setSelectedConditions] = useState(existing.current.conds)
  const [checkedItems, setCheckedItems] = useState(existing.current.checked)
  const [conditionPricesMap, setConditionPricesMap] = useState(existing.current.pm)

  const searchResults = searchTerm.length > 0
    ? allConditionSources.filter(item =>
        item.nom.toLowerCase().includes(searchTerm.toLowerCase()) &&
        !selectedConditions.find(c => c.id === item.id)
      )
    : allConditionSources.filter(item => !selectedConditions.find(c => c.id === item.id))

  const addCondition = (item) => {
    if (!selectedConditions.find(c => c.id === item.id)) {
      setSelectedConditions(p => [...p, item])
    }
    setSearchTerm('')
    setShowDropdown(false)
  }

  const removeCondition = (condId) => {
    setSelectedConditions(p => p.filter(c => c.id !== condId))
    setCheckedItems(p => {
      const n = { ...p }
      Object.keys(n).forEach(suppId => {
        if (n[suppId]) {
          delete n[suppId][condId]
          if (Object.keys(n[suppId]).length === 0) delete n[suppId]
        }
      })
      return n
    })
    setConditionPricesMap(p => {
      const n = { ...p }
      Object.keys(n).forEach(suppId => {
        if (n[suppId]) {
          delete n[suppId][condId]
          if (Object.keys(n[suppId]).length === 0) delete n[suppId]
        }
      })
      return n
    })
  }

  const toggleCheck = (suppId) => {
    if (selectedConditions.length === 0) return
    setCheckedItems(p => {
      const n = { ...p }
      if (n[suppId] && Object.keys(n[suppId]).length > 0) {
        delete n[suppId]
        const pm = { ...conditionPricesMap }
        delete pm[suppId]
        setConditionPricesMap(pm)
      } else {
        n[suppId] = {}
        selectedConditions.forEach(cond => {
          n[suppId][cond.id] = true
        })
        const pm = { ...conditionPricesMap }
        if (!pm[suppId]) pm[suppId] = {}
        selectedConditions.forEach(cond => {
          if (!pm[suppId][cond.id]) {
            pm[suppId][cond.id] = {}
            const condGroup = cond._searchType === 'group' ? cond : null
            if (condGroup && condGroup.supplementIds) {
              condGroup.supplementIds.forEach(sid => {
                pm[suppId][cond.id][sid] = 0
              })
            } else {
              pm[suppId][cond.id][cond.id] = 0
            }
          }
        })
        setConditionPricesMap(pm)
      }
      return n
    })
  }

  const isItemChecked = (suppId) => {
    return checkedItems[suppId] && Object.keys(checkedItems[suppId]).length > 0
  }

  const getConditionComponents = (cond) => {
    if (cond._searchType === 'group' && cond.supplementIds) {
      return supplements.filter(s => cond.supplementIds.includes(s.id))
    }
    return [cond]
  }

  const updateCondPrice = (suppId, condId, compId, value) => {
    setConditionPricesMap(p => {
      const n = { ...p }
      if (!n[suppId]) n[suppId] = {}
      if (!n[suppId][condId]) n[suppId][condId] = {}
      n[suppId][condId][compId] = parseFloat(value) || 0
      return n
    })
  }

  const toggleExpand = (gId) => setExpandedGroups(p => ({ ...p, [gId]: !p[gId] }))

  const handleSave = () => {
    setToast('Conditions enregistrées avec succès')
    setTimeout(() => {
      setToast(null)
      onSave({
        conditions: selectedConditions,
        checkedItems,
        conditionPricesMap,
      })
    }, 1200)
  }

  const displayGroups = suppGroups

  return (
    <div className="mp-extras-page">
      <button className="mp-back" onClick={onBack}>
        <ChevronLeft size={16} /> {dishName} - Groupes extras & groupes suppléments - Ajouter Condition
      </button>

      <div className="mp-condition-search-area">
        <div className="mp-condition-pills-bar">
          <div className="mp-condition-pills-input-wrapper">
            {selectedConditions.map(cond => (
              <span key={cond.id} className="mp-condition-pill">
                {cond.nom}
                <button className="mp-condition-pill-x" onClick={() => removeCondition(cond.id)}>×</button>
              </span>
            ))}
            <input
              type="text"
              className="mp-condition-pills-input"
              value={searchTerm}
              onChange={e => { setSearchTerm(e.target.value); setShowDropdown(true) }}
              onFocus={() => setShowDropdown(true)}
              onBlur={() => setTimeout(() => setShowDropdown(false), 200)}
              placeholder={selectedConditions.length === 0 ? 'Rechercher une condition...' : ''}
            />
            <ChevronDown size={16} className="mp-condition-pills-chevron" onClick={() => setShowDropdown(!showDropdown)} />
            {showDropdown && searchResults.length > 0 && (
              <div className="mp-condition-dropdown">
                {searchResults.slice(0, 10).map(item => (
                  <div key={item.id} className="mp-condition-dropdown-item" onClick={() => addCondition(item)}>
                    <span>{item.nom}</span>
                  </div>
                ))}
              </div>
            )}
          </div>
          <button className="mp-btn mp-btn-orange" style={{ borderRadius: 90, whiteSpace: 'nowrap' }} onClick={() => { if (searchResults.length > 0) addCondition(searchResults[0]) }}>
            Ajouter condition
          </button>
        </div>

        <div className="mp-condition-selected-row">
          <div className="mp-condition-selected-dropdown" onClick={() => setConditionDropdownOpen(!conditionDropdownOpen)}>
            <span>{selectedConditions.length > 0 ? selectedConditions[selectedConditions.length - 1].nom : 'Aucune condition'}</span>
            <ChevronDown size={14} />
          </div>
          {conditionDropdownOpen && selectedConditions.length > 0 && (
            <div className="mp-condition-dropdown" style={{ position: 'absolute', top: '100%', left: 0, minWidth: 200 }}>
              {selectedConditions.map(c => (
                <div key={c.id} className="mp-condition-dropdown-item" onClick={() => setConditionDropdownOpen(false)}>
                  {c.nom}
                </div>
              ))}
            </div>
          )}
          <span className="mp-edit-link" style={{ marginLeft: 12 }}>Editer une condition</span>
        </div>
      </div>

      {displayGroups.map(group => {
        const isExpanded = expandedGroups[group.id] !== false
        const groupSupps = supplements.filter(s =>
          (group.supplementIds || []).some(sid => String(sid) === String(s.apiId) || String(sid) === String(s.id))
        )
        const typeLabel = group.type === 'unique' ? '(type : supplément)' : '(type : groupe extra)'

        return (
          <div key={group.id} className="mp-extras-group">
            <div className="mp-extras-group-header" onClick={() => toggleExpand(group.id)}>
              <label className="mp-checkbox-orange" onClick={e => {
                e.stopPropagation()
                const allChecked = groupSupps.every(s => isItemChecked(s.id))
                if (allChecked) {
                  setCheckedItems(p => {
                    const n = { ...p }
                    groupSupps.forEach(s => { delete n[s.id] })
                    return n
                  })
                  setConditionPricesMap(p => {
                    const n = { ...p }
                    groupSupps.forEach(s => { delete n[s.id] })
                    return n
                  })
                } else {
                  setCheckedItems(p => {
                    const n = { ...p }
                    groupSupps.forEach(s => {
                      if (!n[s.id] || Object.keys(n[s.id]).length === 0) {
                        n[s.id] = {}
                        selectedConditions.forEach(cond => { n[s.id][cond.id] = true })
                      }
                    })
                    return n
                  })
                  setConditionPricesMap(p => {
                    const n = { ...p }
                    groupSupps.forEach(s => {
                      if (!n[s.id]) n[s.id] = {}
                      selectedConditions.forEach(cond => {
                        if (!n[s.id][cond.id]) {
                          n[s.id][cond.id] = {}
                          const condGroup = cond._searchType === 'group' ? cond : null
                          if (condGroup && condGroup.supplementIds) {
                            condGroup.supplementIds.forEach(sid => { n[s.id][cond.id][sid] = 0 })
                          } else {
                            n[s.id][cond.id][cond.id] = 0
                          }
                        }
                      })
                    })
                    return n
                  })
                }
              }}>
                <span className={`mp-checkbox-square ${groupSupps.length > 0 && groupSupps.every(s => isItemChecked(s.id)) ? 'checked' : ''}`}>
                  {groupSupps.length > 0 && groupSupps.every(s => isItemChecked(s.id)) && <Check size={10} color="#fff" />}
                </span>
              </label>
              <ChevronDown size={16} className={`mp-extras-chevron ${isExpanded ? '' : 'collapsed'}`} />
              <span className="mp-extras-group-name">{group.nom}</span>
              <span className="mp-extras-group-type">{typeLabel}</span>
              <button className="mp-icon-btn danger" style={{ marginLeft: 'auto' }} onClick={e => { e.stopPropagation() }}>
                <Trash2 size={14} />
              </button>
            </div>
            {isExpanded && (
              <div className="mp-extras-group-body">
                {groupSupps.length === 0 ? (
                  <div className="mp-extras-empty">Aucun supplément dans ce groupe</div>
                ) : groupSupps.map(supp => {
                  const checked = isItemChecked(supp.id)
                  const itemConditions = checked ? selectedConditions : []

                  return (
                    <div key={supp.id} className={`mp-extras-item ${checked ? 'mp-extras-item-conditioned' : ''}`}>
                      <label className="mp-checkbox-orange" onClick={e => { e.stopPropagation(); toggleCheck(supp.id) }}>
                        <span className={`mp-checkbox-square ${checked ? 'checked' : ''}`}>
                          {checked && <Check size={10} color="#fff" />}
                        </span>
                      </label>
                      <GripVertical size={14} className="mp-drag" />
                      {checked && <span className="mp-item-color-dot" />}
                      <span className="mp-extras-item-name">{supp.nom}</span>

                      {checked && itemConditions.length > 0 ? (
                        <div className="mp-multi-prices-column">
                          {itemConditions.map(cond => {
                            const components = getConditionComponents(cond)
                            return (
                              <div key={cond.id} className="mp-condition-prices-group">
                                {components.map(comp => (
                                  <div key={comp.id} className="mp-condition-price-cell">
                                    <span className="mp-condition-price-label">× {comp.nom}</span>
                                    <div className="mp-price-badge">
                                      <span className="mp-price-badge-euro">€</span>
                                      <input type="number" step="0.01" min="0" className="mp-price-badge-input"
                                        value={conditionPricesMap[supp.id]?.[cond.id]?.[comp.id] ?? 0}
                                        onChange={e => updateCondPrice(supp.id, cond.id, comp.id, e.target.value)}
                                        onClick={e => e.stopPropagation()}
                                      />
                                    </div>
                                  </div>
                                ))}
                              </div>
                            )
                          })}
                        </div>
                      ) : (
                        <div className="mp-price-badge">
                          <span className="mp-price-badge-euro">€</span>
                          <input type="number" step="0.01" min="0" className="mp-price-badge-input"
                            value={supp.prix ?? 0}
                            readOnly
                          />
                        </div>
                      )}
                    </div>
                  )
                })}
              </div>
            )}
          </div>
        )
      })}

      <div className="mp-form-bottom-actions mp-dish-actions">
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={handleSave}>
          Enregistrer
        </button>
        <button className="mp-btn mp-btn-primary" style={{ borderRadius: 90, minWidth: 160, justifyContent: 'center' }} onClick={onBack}>
          <Trash2 size={14} /> Supprimer
        </button>
      </div>

      {toast && (
        <div className="mp-toast-success">
          <Check size={16} /> {toast}
        </div>
      )}
    </div>
  )
}

export default MenusPage
