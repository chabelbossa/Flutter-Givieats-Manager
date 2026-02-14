import React, { useState, useEffect, useRef } from 'react'
import { X, Download, QrCode } from 'lucide-react'
import QRCode from 'qrcode'
import { QR_FORMATS, QR_SIZES, QR_DESIGNS, QR_LANGUAGES } from '../../data/tables'

function QRCodeGenerator({ table, onClose }) {
  const [format, setFormat] = useState('carre')
  const [size, setSize] = useState('Medium')
  const [design, setDesign] = useState('degrade')
  const [language, setLanguage] = useState('fr')
  const [qrDataUrl, setQrDataUrl] = useState('')
  const canvasRef = useRef(null)

  const messages = {
    fr: { hey: 'Hey, Table', scan: 'Scanne &\nCommande', items: ['Menu en direct', 'Commande rapide', 'Paiement sécurisé'], cta: 'Offrez un panier repas à un démunis !' },
    en: { hey: 'Hey, Table', scan: 'Scan &\nOrder', items: ['Live menu', 'Quick order', 'Secure payment'], cta: 'Offer a meal basket to someone in need!' },
    es: { hey: 'Hey, Mesa', scan: 'Escanea y\nPide', items: ['Menú en vivo', 'Pedido rápido', 'Pago seguro'], cta: 'Ofrece una cesta de comida a alguien necesitado!' },
    cn: { hey: '嗨, 桌子', scan: '扫描 &\n点餐', items: ['实时菜单', '快速点餐', '安全支付'], cta: '为有需要的人提供一份餐食!' },
  }

  useEffect(() => {
    const url = `https://giveats.com/table/${table.number}`
    QRCode.toDataURL(url, {
      width: 200,
      margin: 2,
      color: { dark: '#000000', light: '#FFFFFF' }
    }).then(setQrDataUrl).catch(() => {})
  }, [table.number])

  const getDesignStyle = () => {
    const d = QR_DESIGNS.find(x => x.key === design)
    if (!d) return { background: '#FFFFFF' }
    if (d.color.startsWith('linear')) return { background: d.color }
    return { background: d.color }
  }

  const isLight = design === 'blanc'
  const textColor = isLight ? '#1a1a1a' : '#FFFFFF'

  const msg = messages[language]

  const sizeMap = { Small: 0.7, Medium: 1, Large: 1.3 }
  const scale = sizeMap[size]

  const handleDownloadPNG = () => {
    const el = document.getElementById('qr-preview-card')
    if (!el) return
    import('html-to-image').then(mod => {
      mod.toPng(el, { pixelRatio: 3 }).then(dataUrl => {
        const link = document.createElement('a')
        link.download = `QR-Table-${table.number}.png`
        link.href = dataUrl
        link.click()
      })
    }).catch(() => {
      const link = document.createElement('a')
      link.download = `QR-Table-${table.number}.png`
      link.href = qrDataUrl
      link.click()
    })
  }

  const handleDownloadSVG = () => {
    const url = `https://giveats.com/table/${table.number}`
    QRCode.toString(url, { type: 'svg', width: 200, margin: 2 }).then(svg => {
      const blob = new Blob([svg], { type: 'image/svg+xml' })
      const link = document.createElement('a')
      link.download = `QR-Table-${table.number}.svg`
      link.href = URL.createObjectURL(blob)
      link.click()
    })
  }

  const formatIcons = {
    pin: '📌',
    carre: '⬜',
    rectangle: '▬',
    cercle: '⭕',
  }

  return (
    <div className="fp-popup-overlay" onClick={onClose}>
      <div className="fp-popup qr-popup" onClick={e => e.stopPropagation()}>
        <div className="fp-popup-header">
          <div>
            <h3 style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <QrCode size={20} /> QR Code - {table.name}
            </h3>
            <p style={{ margin: '2px 0 0', fontSize: 12, color: 'var(--text-muted)' }}>
              Générez un QR code <strong>ultra-convertissant</strong> pour votre établissement.
            </p>
          </div>
          <button className="fp-popup-close" onClick={onClose}><X size={20} /></button>
        </div>
        <div className="qr-content">
          <div className="qr-options">
            <div className="qr-section">
              <h4 className="qr-section-title">Format du support</h4>
              <div className="qr-format-grid">
                {QR_FORMATS.map(f => (
                  <button
                    key={f.key}
                    className={`qr-format-btn ${format === f.key ? 'active' : ''}`}
                    onClick={() => setFormat(f.key)}
                  >
                    <span className="qr-format-icon">{formatIcons[f.key]}</span>
                    <div>
                      <strong>{f.label}</strong>
                      <span className="qr-format-desc">{f.desc}</span>
                    </div>
                    {format === f.key && <span className="qr-format-check">&#10003;</span>}
                  </button>
                ))}
              </div>
            </div>

            <div className="qr-section">
              <h4 className="qr-section-title">Taille d'impression</h4>
              <div className="qr-size-row">
                {QR_SIZES.map(s => (
                  <button
                    key={s}
                    className={`qr-size-btn ${size === s ? 'active' : ''}`}
                    onClick={() => setSize(s)}
                  >
                    {s}
                  </button>
                ))}
              </div>
            </div>

            <div className="qr-section">
              <h4 className="qr-section-title">Variante de design</h4>
              <div className="qr-design-grid">
                {QR_DESIGNS.map(d => (
                  <button
                    key={d.key}
                    className={`qr-design-btn ${design === d.key ? 'active' : ''}`}
                    onClick={() => setDesign(d.key)}
                  >
                    <div className="qr-design-preview" style={{
                      background: d.color,
                      border: d.key === 'blanc' ? '1px solid var(--border)' : 'none'
                    }} />
                    <div>
                      <strong>{d.label}</strong>
                      <span className="qr-design-desc">{d.desc}</span>
                    </div>
                  </button>
                ))}
              </div>
            </div>

            <div className="qr-section">
              <h4 className="qr-section-title">Langue du message</h4>
              <div className="qr-lang-row">
                {QR_LANGUAGES.map(l => (
                  <button
                    key={l.key}
                    className={`qr-lang-btn ${language === l.key ? 'active' : ''}`}
                    onClick={() => setLanguage(l.key)}
                  >
                    <span className="qr-lang-flag">{l.flag}</span>
                    <span>{l.label}</span>
                  </button>
                ))}
              </div>
            </div>

            <div className="qr-section">
              <div className="qr-info-row">
                <QrCode size={16} />
                <strong>Infos table</strong>
              </div>
              <div className="qr-info-details">
                <span>Table: <strong>{table.name}</strong></span>
                <span>Places: <strong>{table.capacity} couverts</strong></span>
              </div>
            </div>

            <div className="qr-section qr-download-section">
              <h4 className="qr-section-title">Téléchargement</h4>
              <button className="qr-download-btn png" onClick={handleDownloadPNG}>
                <Download size={16} /> PNG HD
              </button>
              <button className="qr-download-btn svg" onClick={handleDownloadSVG}>
                <Download size={16} /> SVG Vectoriel
              </button>
            </div>
          </div>

          <div className="qr-preview-side">
            <div className="qr-preview-label">Aperçu du design <span className="qr-realtime">TEMPS RÉEL</span></div>
            <div
              id="qr-preview-card"
              className={`qr-card qr-format-${format}`}
              style={{
                ...getDesignStyle(),
                transform: `scale(${scale})`,
                transformOrigin: 'top center',
              }}
            >
              <div className="qr-card-content" style={{ color: textColor }}>
                <h3 className="qr-card-title">{msg.hey} {table.name} !</h3>
                <p className="qr-card-subtitle" style={{ whiteSpace: 'pre-line' }}>{msg.scan}</p>
                <div className="qr-card-items">
                  {msg.items.map((item, i) => (
                    <span key={i} style={{ color: textColor }}>&#10003; {item}</span>
                  ))}
                </div>
                {qrDataUrl && (
                  <img src={qrDataUrl} alt="QR" className="qr-card-qr" />
                )}
                <div className="qr-card-cta" style={{
                  background: isLight ? '#FFF3E0' : 'rgba(255,255,255,0.15)',
                  color: isLight ? '#FF9800' : textColor,
                }}>
                  {msg.cta}
                </div>
                <div className="qr-card-brand">
                  <span className="qr-brand-logo">giveats</span>
                </div>
              </div>
            </div>

            <div className="qr-stats-row">
              <div className="qr-stat"><span className="qr-stat-num" style={{ color: '#22C55E' }}>+47%</span><span>SCANS</span></div>
              <div className="qr-stat"><span className="qr-stat-num" style={{ color: '#FF9800' }}>+63%</span><span>VENTES</span></div>
              <div className="qr-stat"><span className="qr-stat-num" style={{ color: '#700CBF' }}>+89%</span><span>FIDÉLITÉ</span></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default QRCodeGenerator
