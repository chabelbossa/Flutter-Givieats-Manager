import React, { useState, useEffect } from 'react'
import { LayoutGrid, Settings } from 'lucide-react'
import { TABLE_STATES, PIN_STATUSES, defaultTableColors, defaultPinColors } from '../data/tables'
import SallesOverview from './floorplan/SallesOverview'
import RoomForm from './floorplan/RoomForm'
import RoomEditor from './floorplan/RoomEditor'
import ColorConfigPopup from './floorplan/ColorConfigPopup'
import FloorPlanViewer from './floorplan/FloorPlanViewer'
import './FloorPlanPage.css'

function FloorPlanPage({
  rooms,
  onRoomsChange,
  mode = 'settings',
  assignMode = false,
  assignOrder = null,
  onTableAction,
  onBackFromAssign,
  tableColors: externalTableColors,
  pinColors: externalPinColors,
  orders = [],
  onNavigateToReservations,
  planDateFilter,
  planTimeFilter,
  onPlanDateChange,
  onPlanTimeChange,
  onOpenOrderModal,
}) {
  const [activeView, setActiveView] = useState(mode === 'operational' ? 'operational' : 'settings')
  const [settingsView, setSettingsView] = useState('salles')

  useEffect(() => {
    if (mode === 'operational') setActiveView('operational')
  }, [mode])
  const [editingRoom, setEditingRoom] = useState(null)
  const [showRoomForm, setShowRoomForm] = useState(false)
  const [showColorConfig, setShowColorConfig] = useState(false)
  const [activeRoomId, setActiveRoomId] = useState(null)
  const [tableColors, setTableColors] = useState(externalTableColors || { ...defaultTableColors })
  const [pinColors, setPinColors] = useState(externalPinColors || { ...defaultPinColors })

  const activeRoom = rooms.find(r => r.id === activeRoomId)

  const handleAddRoom = (roomData) => {
    const existing = rooms.find(r => r.id === roomData.id)
    if (existing) {
      onRoomsChange(rooms.map(r => r.id === roomData.id ? { ...r, name: roomData.name, bgColor: roomData.bgColor, bgImage: roomData.bgImage } : r))
    } else {
      onRoomsChange([...rooms, roomData])
    }
  }

  const handleDeleteRoom = (roomId) => {
    onRoomsChange(rooms.filter(r => r.id !== roomId))
  }

  const handleEnterRoom = (roomId) => {
    setActiveRoomId(roomId)
    setSettingsView('room-editor')
  }

  const handleUpdateRoom = (updatedRoom) => {
    onRoomsChange(rooms.map(r => r.id === updatedRoom.id ? updatedRoom : r))
  }

  const handleNavigateRoom = (roomId) => {
    setActiveRoomId(roomId)
  }

  const handleSaveColors = (tColors, pColors) => {
    setTableColors(tColors)
    setPinColors(pColors)
  }

  if (assignMode) {
    return (
      <div className="floorplan-page">
        <FloorPlanViewer
          rooms={rooms}
          tableColors={tableColors}
          pinColors={pinColors}
          assignMode={true}
          assignOrder={assignOrder}
          onTableAction={onTableAction}
          onBack={onBackFromAssign}
          orders={orders}
          onOpenOrderModal={onOpenOrderModal}
        />
      </div>
    )
  }

  return (
    <div className="floorplan-page">
      <div className="fp-header">
        <div className="fp-tabs">
          <button
            className={`fp-tab ${activeView === 'operational' ? 'active' : ''}`}
            onClick={() => { setActiveView('operational') }}
          >
            <LayoutGrid size={16} />
            <span>Plan de Tables</span>
          </button>
          <button
            className={`fp-tab ${activeView === 'settings' ? 'active' : ''}`}
            onClick={() => { setActiveView('settings'); setSettingsView('salles'); setActiveRoomId(null) }}
          >
            <Settings size={16} />
            <span>Settings du Plan de Tables</span>
          </button>
        </div>
      </div>

      {activeView === 'operational' && (
        <FloorPlanViewer
          rooms={rooms}
          tableColors={tableColors}
          pinColors={pinColors}
          assignMode={false}
          onTableAction={onTableAction}
          orders={orders}
          onNavigateToReservations={onNavigateToReservations}
          planDateFilter={planDateFilter}
          planTimeFilter={planTimeFilter}
          onPlanDateChange={onPlanDateChange}
          onPlanTimeChange={onPlanTimeChange}
          onOpenOrderModal={onOpenOrderModal}
        />
      )}

      {activeView === 'settings' && settingsView === 'salles' && (
        <SallesOverview
          rooms={rooms}
          onAddRoom={() => { setEditingRoom(null); setShowRoomForm(true) }}
          onEditRoom={(room) => { setEditingRoom(room); setShowRoomForm(true) }}
          onDeleteRoom={handleDeleteRoom}
          onEnterRoom={handleEnterRoom}
          onOpenColorConfig={() => setShowColorConfig(true)}
        />
      )}

      {activeView === 'settings' && settingsView === 'room-editor' && activeRoom && (
        <RoomEditor
          room={activeRoom}
          rooms={rooms}
          onBack={() => { setSettingsView('salles'); setActiveRoomId(null) }}
          onUpdateRoom={handleUpdateRoom}
          onNavigateRoom={handleNavigateRoom}
          tableColors={tableColors}
          pinColors={pinColors}
        />
      )}

      {showRoomForm && (
        <RoomForm
          room={editingRoom}
          onClose={() => { setShowRoomForm(false); setEditingRoom(null) }}
          onSave={handleAddRoom}
        />
      )}

      {showColorConfig && (
        <ColorConfigPopup
          tableColors={tableColors}
          pinColors={pinColors}
          onSave={handleSaveColors}
          onClose={() => setShowColorConfig(false)}
        />
      )}
    </div>
  )
}

export default FloorPlanPage
