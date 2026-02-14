import React from 'react'
import { CalendarDays, Clock, ChefHat, CheckCircle } from 'lucide-react'
import './MobileHeader.css'

const iconMap = {
  'calendar': CalendarDays,
  'clock': Clock,
  'chef-hat': ChefHat,
  'check-circle': CheckCircle,
}

function MobileHeader({ activeColumn, count, totalOrders }) {
  const Icon = iconMap[activeColumn?.icon] || CalendarDays

  return (
    <header className="mobile-header">
      <div className="mobile-header-top">
        <div className="mobile-header-title-row">
          <div className="mobile-header-dot" style={{ background: activeColumn?.color }} />
          <h1 className="mobile-header-title">{activeColumn?.label}</h1>
          <span className="mobile-header-count" style={{ background: activeColumn?.color + '20', color: activeColumn?.color }}>
            {count}
          </span>
        </div>
        <div className="mobile-header-stats">
          <span className="mobile-stat">{totalOrders} commandes au total</span>
        </div>
      </div>
    </header>
  )
}

export default MobileHeader
