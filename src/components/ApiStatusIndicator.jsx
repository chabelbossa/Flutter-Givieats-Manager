import React, { useState } from 'react'
import { Wifi, WifiOff, RefreshCw, AlertCircle, Cloud, CloudOff } from 'lucide-react'

const STATUS_CONFIG = {
  connected: { icon: Cloud, color: '#22C55E', label: 'API connectée', bg: '#22C55E15' },
  syncing: { icon: RefreshCw, color: '#FF9800', label: 'Synchronisation...', bg: '#FF980015' },
  connecting: { icon: RefreshCw, color: '#FF9800', label: 'Connexion...', bg: '#FF980015' },
  disconnected: { icon: CloudOff, color: '#9E9E9E', label: 'Hors ligne', bg: '#9E9E9E15' },
  error: { icon: AlertCircle, color: '#EF4444', label: 'Erreur API', bg: '#EF444415' },
  auth_failed: { icon: WifiOff, color: '#EF4444', label: 'Authentification échouée', bg: '#EF444415' },
  no_credentials: { icon: CloudOff, color: '#9E9E9E', label: 'Mode démo', bg: '#9E9E9E15' },
}

export default function ApiStatusIndicator({ apiStatus, apiError, lastSync, onRefresh, isSyncing }) {
  const [expanded, setExpanded] = useState(false)

  const config = STATUS_CONFIG[apiStatus] || STATUS_CONFIG.disconnected
  const Icon = config.icon
  const isSpinning = apiStatus === 'syncing' || apiStatus === 'connecting'

  const formatTime = (date) => {
    if (!date) return '--'
    const d = new Date(date)
    return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}:${String(d.getSeconds()).padStart(2, '0')}`
  }

  return (
    <div style={{ position: 'relative' }}>
      <button
        onClick={() => setExpanded(!expanded)}
        style={{
          display: 'flex',
          alignItems: 'center',
          gap: 6,
          padding: '4px 10px',
          borderRadius: 20,
          border: `1px solid ${config.color}30`,
          background: config.bg,
          cursor: 'pointer',
          fontSize: 11,
          color: config.color,
          fontWeight: 500,
          transition: 'all 0.2s',
        }}
        title={config.label}
      >
        <Icon
          size={14}
          style={isSpinning ? { animation: 'spin 1s linear infinite' } : {}}
        />
        <span style={{ maxWidth: 120, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
          {config.label}
        </span>
      </button>

      {expanded && (
        <div style={{
          position: 'absolute',
          top: '100%',
          right: 0,
          marginTop: 6,
          background: 'white',
          borderRadius: 12,
          boxShadow: '0 8px 32px rgba(0,0,0,0.15)',
          border: '1px solid #E5E7EB',
          padding: 16,
          minWidth: 240,
          zIndex: 1000,
        }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 12 }}>
            <Icon size={18} color={config.color} />
            <span style={{ fontWeight: 600, fontSize: 14, color: '#1F2937' }}>{config.label}</span>
          </div>

          {apiError && (
            <div style={{
              padding: '8px 12px',
              borderRadius: 8,
              background: '#FEF2F2',
              color: '#DC2626',
              fontSize: 12,
              marginBottom: 10,
            }}>
              {apiError}
            </div>
          )}

          <div style={{ fontSize: 12, color: '#6B7280', marginBottom: 4 }}>
            Dernière synchro: {formatTime(lastSync)}
          </div>

          <div style={{ fontSize: 12, color: '#6B7280', marginBottom: 12 }}>
            Restaurant: Uchiwa's club (ID: 1)
          </div>

          {onRefresh && (
            <button
              onClick={() => { onRefresh(); setExpanded(false) }}
              disabled={isSyncing}
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: 6,
                padding: '6px 14px',
                borderRadius: 8,
                border: '1px solid #E5E7EB',
                background: '#F9FAFB',
                cursor: isSyncing ? 'not-allowed' : 'pointer',
                fontSize: 12,
                color: '#374151',
                width: '100%',
                justifyContent: 'center',
                fontWeight: 500,
                opacity: isSyncing ? 0.6 : 1,
              }}
            >
              <RefreshCw size={14} style={isSyncing ? { animation: 'spin 1s linear infinite' } : {}} />
              {isSyncing ? 'Synchronisation...' : 'Rafraîchir'}
            </button>
          )}
        </div>
      )}
    </div>
  )
}
