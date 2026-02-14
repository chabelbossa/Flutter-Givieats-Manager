import React from 'react'
import { CalendarDays, Clock, ChefHat, CheckCircle } from 'lucide-react'
import { statusColumns } from '../data/orders'
import './BottomNav.css'

const iconMap = {
  'calendar': CalendarDays,
  'clock': Clock,
  'chef-hat': ChefHat,
  'check-circle': CheckCircle,
}

function BottomNav({ activeTab, onTabChange, counts }) {
  return (
    <nav className="bottom-nav">
      {statusColumns.map(col => {
        const Icon = iconMap[col.icon] || CalendarDays
        const isActive = activeTab === col.key
        const count = counts[col.key] || 0

        return (
          <button
            key={col.key}
            className={`bottom-nav-item ${isActive ? 'active' : ''}`}
            onClick={() => onTabChange(col.key)}
          >
            <div className="bottom-nav-icon-wrap">
              <Icon size={22} />
              {count > 0 && (
                <span className="bottom-nav-badge" style={{ background: col.color }}>
                  {count}
                </span>
              )}
            </div>
            <span className="bottom-nav-label">{col.shortLabel}</span>
            {isActive && <div className="bottom-nav-indicator" style={{ background: col.color }} />}
          </button>
        )
      })}
    </nav>
  )
}

export default BottomNav
