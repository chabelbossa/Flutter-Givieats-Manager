import React, { useState } from 'react'
import { Plus, Edit3, Trash2, X } from 'lucide-react'

function SallesOverview({ rooms, onAddRoom, onEditRoom, onDeleteRoom, onEnterRoom, onOpenColorConfig }) {
  const [confirmDelete, setConfirmDelete] = useState(null)

  return (
    <div className="fp-settings-container">
      <div className="salles-header-row">
        <div className="salles-title-row">
          <h2 className="salles-title">Plan de salle <Edit3 size={16} className="salles-title-icon" /></h2>
        </div>
        <div className="salles-actions-row">
          <button className="fp-btn-add" onClick={onOpenColorConfig}>
            Paramétrer les couleurs
          </button>
          <button className="fp-btn-add" onClick={onAddRoom}>
            <Plus size={16} />
            Ajouter une salle
          </button>
        </div>
      </div>

      <div className="settings-section">
        <div className="salles-table">
          <div className="salles-table-header">
            <span>Salle</span>
            <span>Nombre de Tables</span>
            <span>Nombre de couverts</span>
            <span>Actions</span>
          </div>
          {rooms.map(room => {
            const totalCovers = room.tables.reduce((sum, t) => sum + t.capacity, 0)
            return (
              <div className="salles-table-row" key={room.id} onClick={() => onEnterRoom(room.id)}>
                <span className="salles-room-name">
                  <span className="salles-room-dot" style={{ background: room.bgColor || '#700CBF' }} />
                  {room.name}
                </span>
                <span>{room.tables.length}</span>
                <span>{totalCovers}</span>
                <span className="st-actions" onClick={e => e.stopPropagation()}>
                  <button className="st-action-btn" onClick={() => onEditRoom(room)}>
                    <Edit3 size={14} />
                  </button>
                  <button className="st-action-btn danger" onClick={() => setConfirmDelete(room.id)}>
                    <Trash2 size={14} />
                  </button>
                </span>
              </div>
            )
          })}
          {rooms.length === 0 && (
            <div className="salles-empty">
              Aucune salle. Cliquez sur "Ajouter une salle" pour commencer.
            </div>
          )}
        </div>
      </div>

      {confirmDelete && (
        <div className="fp-popup-overlay" onClick={() => setConfirmDelete(null)}>
          <div className="fp-popup fp-popup-sm" onClick={e => e.stopPropagation()}>
            <div className="fp-popup-header">
              <h3>Supprimer la salle ?</h3>
              <button className="fp-popup-close" onClick={() => setConfirmDelete(null)}><X size={20} /></button>
            </div>
            <div className="fp-popup-body">
              <p style={{ margin: 0, color: 'var(--text-secondary)', fontSize: 14 }}>
                Toutes les tables et décorations de cette salle seront supprimées.
              </p>
            </div>
            <div className="fp-popup-footer">
              <button className="fp-btn-cancel" onClick={() => setConfirmDelete(null)}>Annuler</button>
              <button className="fp-btn-danger" onClick={() => { onDeleteRoom(confirmDelete); setConfirmDelete(null) }}>
                <Trash2 size={14} /> Supprimer
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

export default SallesOverview
