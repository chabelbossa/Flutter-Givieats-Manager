import React from 'react'
import { CalendarDays, Clock, ChefHat, CheckCircle } from 'lucide-react'
import { statusColumns } from '../data/orders'
import './StatusTabs.css'

const iconMap = {
  'calendar': CalendarDays,
  'clock': Clock,
  'chef-hat': ChefHat,
  'check-circle': CheckCircle,
}

function StatusTabs({ activeTab, onTabChange, counts }) {
  return (
    <div className="status-tabs-row">
      {statusColumns.map(col => {
        const Icon = iconMap[col.icon] || CalendarDays
        const isActive = activeTab === col.key
        const count = counts[col.key] || 0

        return (
          <button
            key={col.key}
            className={`status-tab ${isActive ? 'active' : ''}`}
            onClick={() => onTabChange(col.key)}
          >
            <div className="status-tab-indicator" style={{ background: col.color }} />
            <Icon size={18} className="status-tab-icon" />
            <span className="status-tab-label">{col.label}</span>
            {count > 0 && (
              <span className="status-tab-badge" style={{ background: col.color }}>
                {count}
              </span>
            )}
          </button>
        )
      })}
    </div>
  )
}

export default StatusTabs
