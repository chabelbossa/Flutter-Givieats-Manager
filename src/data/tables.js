export const TABLE_SHAPES = {
  circle: 'Cercle',
  square: 'Carré',
  rect: 'Rectangle',
  losange: 'Losange',
}

export const TABLE_STATES = {
  disponible: { label: 'Disponible', color: '#22C55E' },
  indisponible: { label: 'Indisponible', color: '#EF4444' },
  bloquee: { label: 'Bloquée', color: '#9E9E9E' },
}

export const PIN_STATUSES = {
  libre: { label: 'Libre', color: '#22C55E', tableState: 'disponible' },
  libre_bientot: { label: 'Libre bientôt', color: '#FF9800', tableState: 'disponible' },
  reservee: { label: 'Réservée', color: '#FF9800', tableState: 'indisponible' },
  occupee: { label: 'Occupée', color: '#EF4444', tableState: 'indisponible' },
  bloquee: { label: 'Bloquée', color: '#9E9E9E', tableState: 'bloquee' },
}

export const DECORATION_TYPES = [
  { key: 'entree', label: 'Entrée', emoji: '🚪' },
  { key: 'sortie', label: 'Sortie', emoji: '🚪' },
  { key: 'mur', label: 'Mur', emoji: '🧱' },
  { key: 'plante', label: 'Plante', emoji: '🌿' },
  { key: 'bar', label: 'Bar', emoji: '🍸' },
  { key: 'wc', label: 'WC', emoji: '🚻' },
  { key: 'cuisine', label: 'Cuisine', emoji: '🔥' },
  { key: 'fenetre', label: 'Fenêtre', emoji: '🪟' },
]

export const QR_FORMATS = [
  { key: 'pin', label: 'Pin/Chevalet', desc: '10×15 cm - Pour poser sur table' },
  { key: 'carre', label: 'Carré', desc: '12×12 cm - Sous-verre' },
  { key: 'rectangle', label: 'Rectangle', desc: '15×10 cm - Présentoir horizontal' },
  { key: 'cercle', label: 'Cercle', desc: 'Ø 12 cm - Sticker' },
]

export const QR_SIZES = ['Small', 'Medium', 'Large']

export const QR_DESIGNS = [
  { key: 'blanc', label: 'Fond Blanc', desc: 'Classique et élégant', color: '#FFFFFF' },
  { key: 'degrade', label: 'Dégradé', desc: 'Violet → Orange', color: 'linear-gradient(135deg, #700CBF, #FF9800)' },
  { key: 'orange', label: 'Orange Solid', desc: 'Énergique et chaleureux', color: '#FF9800' },
  { key: 'violet', label: 'Violet Solid', desc: 'Élégant et premium', color: '#700CBF' },
  { key: 'split', label: 'Split Diagonal', desc: 'Orange + Violet', color: 'linear-gradient(135deg, #FF9800 50%, #700CBF 50%)' },
]

export const QR_LANGUAGES = [
  { key: 'fr', label: 'Français', flag: '🇫🇷' },
  { key: 'en', label: 'English', flag: '🇬🇧' },
  { key: 'es', label: 'Español', flag: '🇪🇸' },
  { key: 'cn', label: '中文', flag: '🇨🇳' },
]

export const sampleRooms = [
  {
    id: 'room-1',
    name: 'Salle Principale',
    bgColor: '#F5E6D3',
    bgImage: null,
    tables: [
      { id: 't1', name: 'Table 1', number: 1, capacity: 2, shape: 'circle', x: 80, y: 80, tableState: 'disponible', pinStatus: 'libre', size: 60, width: 60, height: 60, rotation: 0 },
      { id: 't2', name: 'Table 2', number: 2, capacity: 4, shape: 'rect', x: 250, y: 60, tableState: 'disponible', pinStatus: 'libre', size: 80, width: 160, height: 100, rotation: 0 },
      { id: 't3', name: 'Table 3', number: 3, capacity: 6, shape: 'rect', x: 480, y: 60, tableState: 'disponible', pinStatus: 'libre', size: 80, width: 180, height: 115, rotation: 0 },
      { id: 't4', name: 'Table 4', number: 4, capacity: 4, shape: 'square', x: 80, y: 250, tableState: 'disponible', pinStatus: 'libre', size: 90, width: 90, height: 90, rotation: 0 },
      { id: 't5', name: 'Table 5', number: 5, capacity: 2, shape: 'rect', x: 250, y: 260, tableState: 'disponible', pinStatus: 'libre', size: 80, width: 120, height: 80, rotation: 0 },
      { id: 't6', name: 'Table 6', number: 6, capacity: 4, shape: 'circle', x: 440, y: 270, tableState: 'disponible', pinStatus: 'libre', size: 75, width: 75, height: 75, rotation: 0 },
      { id: 't7', name: 'Table 7', number: 7, capacity: 4, shape: 'circle', x: 600, y: 270, tableState: 'disponible', pinStatus: 'libre', size: 75, width: 75, height: 75, rotation: 0 },
      { id: 't8', name: 'Table 8', number: 8, capacity: 4, shape: 'rect', x: 600, y: 80, tableState: 'disponible', pinStatus: 'libre', size: 80, width: 150, height: 100, rotation: 0 },
    ],
    decorations: [
      { id: 'd1', type: 'entree', x: 10, y: 220, label: 'Entrée', width: 30, height: 80, color: '#8B4513', rotation: 0 },
      { id: 'd2', type: 'cuisine', x: 700, y: 400, label: 'Cuisine', width: 80, height: 50, color: '#EF4444', rotation: 0 },
      { id: 'd3', type: 'plante', x: 380, y: 200, label: 'Plante', width: 40, height: 40, color: '#22C55E', rotation: 0 },
      { id: 'd4', type: 'plante', x: 180, y: 180, label: 'Plante', width: 35, height: 35, color: '#22C55E', rotation: 0 },
      { id: 'd5', type: 'bar', x: 700, y: 200, label: 'Bar', width: 100, height: 40, color: '#6B21A8', rotation: 0 },
      { id: 'd6', type: 'fenetre', x: 0, y: 80, label: 'Fenêtre', width: 20, height: 80, color: '#93C5FD', rotation: 0 },
      { id: 'd7', type: 'fenetre', x: 0, y: 300, label: 'Fenêtre', width: 20, height: 80, color: '#93C5FD', rotation: 0 },
      { id: 'd8', type: 'mur', x: 350, y: 0, label: 'Mur', width: 5, height: 180, color: '#9CA3AF', rotation: 0 },
    ]
  },
  {
    id: 'room-2',
    name: 'Terrasse',
    bgColor: '#E8D5B7',
    bgImage: null,
    tables: [
      { id: 't9', name: 'Table 9', number: 9, capacity: 4, shape: 'square', x: 80, y: 80, tableState: 'disponible', pinStatus: 'libre', size: 85, width: 85, height: 85, rotation: 0 },
      { id: 't10', name: 'Table 10', number: 10, capacity: 2, shape: 'circle', x: 250, y: 100, tableState: 'disponible', pinStatus: 'libre', size: 60, width: 60, height: 60, rotation: 0 },
      { id: 't11', name: 'Table 11', number: 11, capacity: 4, shape: 'rect', x: 400, y: 80, tableState: 'bloquee', pinStatus: 'bloquee', size: 80, width: 150, height: 95, rotation: 0 },
      { id: 't12', name: 'Table 12', number: 12, capacity: 6, shape: 'rect', x: 120, y: 280, tableState: 'disponible', pinStatus: 'libre', size: 80, width: 180, height: 115, rotation: 0 },
      { id: 't13', name: 'Table 13', number: 13, capacity: 2, shape: 'circle', x: 450, y: 300, tableState: 'disponible', pinStatus: 'libre', size: 55, width: 55, height: 55, rotation: 0 },
    ],
    decorations: [
      { id: 'd9', type: 'plante', x: 30, y: 30, label: 'Palmier', width: 50, height: 50, color: '#22C55E', rotation: 0 },
      { id: 'd10', type: 'plante', x: 550, y: 30, label: 'Olivier', width: 45, height: 45, color: '#16A34A', rotation: 0 },
      { id: 'd11', type: 'plante', x: 550, y: 350, label: 'Plante', width: 40, height: 40, color: '#22C55E', rotation: 0 },
      { id: 'd12', type: 'sortie', x: 620, y: 200, label: 'Sortie', width: 30, height: 80, color: '#8B4513', rotation: 0 },
      { id: 'd13', type: 'wc', x: 620, y: 380, label: 'WC', width: 50, height: 40, color: '#6B7280', rotation: 0 },
      { id: 'd14', type: 'mur', x: 0, y: 0, label: 'Mur', width: 650, height: 5, color: '#A8A29E', rotation: 0 },
    ]
  },
  {
    id: 'room-3',
    name: 'Salon Privé',
    bgColor: '#E2E8F0',
    bgImage: null,
    tables: [
      { id: 't14', name: 'Table 14', number: 14, capacity: 6, shape: 'rect', x: 80, y: 80, tableState: 'disponible', pinStatus: 'libre', size: 80, width: 180, height: 115, rotation: 0 },
      { id: 't15', name: 'Table 15', number: 15, capacity: 8, shape: 'rect', x: 350, y: 60, tableState: 'disponible', pinStatus: 'libre', size: 80, width: 200, height: 130, rotation: 0 },
      { id: 't16', name: 'Table 16', number: 16, capacity: 8, shape: 'rect', x: 350, y: 250, tableState: 'disponible', pinStatus: 'libre', size: 80, width: 200, height: 130, rotation: 0 },
      { id: 't17', name: 'Table 17', number: 17, capacity: 4, shape: 'square', x: 80, y: 280, tableState: 'disponible', pinStatus: 'libre', size: 85, width: 85, height: 85, rotation: 0 },
    ],
    decorations: [
      { id: 'd15', type: 'entree', x: 10, y: 180, label: 'Entrée', width: 30, height: 70, color: '#8B4513', rotation: 0 },
      { id: 'd16', type: 'fenetre', x: 580, y: 80, label: 'Fenêtre', width: 20, height: 100, color: '#93C5FD', rotation: 0 },
      { id: 'd17', type: 'fenetre', x: 580, y: 280, label: 'Fenêtre', width: 20, height: 100, color: '#93C5FD', rotation: 0 },
      { id: 'd18', type: 'plante', x: 280, y: 200, label: 'Plante', width: 35, height: 35, color: '#22C55E', rotation: 0 },
    ]
  }
]

export const defaultTableColors = {
  disponible: '#22C55E',
  indisponible: '#EF4444',
  bloquee: '#9E9E9E',
}

export const defaultPinColors = {
  libre: '#22C55E',
  libre_bientot: '#FF9800',
  reservee: '#FF9800',
  occupee: '#EF4444',
  bloquee: '#9E9E9E',
}
