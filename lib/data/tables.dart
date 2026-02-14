
const Map<String, String> tableShapes = {
  'circle': 'Cercle',
  'square': 'Carré',
  'rect': 'Rectangle',
  'losange': 'Losange',
};

const Map<String, Map<String, dynamic>> tableStates = {
  'disponible': {'label': 'Disponible', 'color': 0xFF22C55E},
  'indisponible': {'label': 'Indisponible', 'color': 0xFFEF4444},
  'bloquee': {'label': 'Bloquée', 'color': 0xFF9E9E9E},
};

const Map<String, Map<String, dynamic>> pinStatuses = {
  'libre': {'label': 'Libre', 'color': 0xFF22C55E, 'tableState': 'disponible'},
  'libre_bientot': {'label': 'Libre bientôt', 'color': 0xFFFF9800, 'tableState': 'disponible'},
  'reservee': {'label': 'Réservée', 'color': 0xFFFF9800, 'tableState': 'indisponible'},
  'occupee': {'label': 'Occupée', 'color': 0xFFEF4444, 'tableState': 'indisponible'},
  'bloquee': {'label': 'Bloquée', 'color': 0xFF9E9E9E, 'tableState': 'bloquee'},
};

const List<Map<String, String>> decorationTypes = [
  {'key': 'entree', 'label': 'Entrée', 'emoji': '🚪'},
  {'key': 'sortie', 'label': 'Sortie', 'emoji': '🚪'},
  {'key': 'mur', 'label': 'Mur', 'emoji': '🧱'},
  {'key': 'plante', 'label': 'Plante', 'emoji': '🌿'},
  {'key': 'bar', 'label': 'Bar', 'emoji': '🍸'},
  {'key': 'wc', 'label': 'WC', 'emoji': '🚻'},
  {'key': 'cuisine', 'label': 'Cuisine', 'emoji': '🔥'},
  {'key': 'fenetre', 'label': 'Fenêtre', 'emoji': '🪟'},
];

const List<Map<String, String>> qrFormats = [
  {'key': 'pin', 'label': 'Pin/Chevalet', 'desc': '10×15 cm - Pour poser sur table'},
  {'key': 'carre', 'label': 'Carré', 'desc': '12×12 cm - Sous-verre'},
  {'key': 'rectangle', 'label': 'Rectangle', 'desc': '15×10 cm - Présentoir horizontal'},
  {'key': 'cercle', 'label': 'Cercle', 'desc': 'Ø 12 cm - Sticker'},
];

const List<String> qrSizes = ['Small', 'Medium', 'Large'];

const List<Map<String, String>> qrDesigns = [
  {'key': 'blanc', 'label': 'Fond Blanc', 'desc': 'Classique et élégant', 'color': '#FFFFFF'},
  {'key': 'degrade', 'label': 'Dégradé', 'desc': 'Violet → Orange', 'color': 'gradient'},
  {'key': 'orange', 'label': 'Orange Solid', 'desc': 'Énergique et chaleureux', 'color': '#FF9800'},
  {'key': 'violet', 'label': 'Violet Solid', 'desc': 'Élégant et premium', 'color': '#700CBF'},
  {'key': 'split', 'label': 'Split Diagonal', 'desc': 'Orange + Violet', 'color': 'split'},
];

const List<Map<String, String>> qrLanguages = [
  {'key': 'fr', 'label': 'Français', 'flag': '🇫🇷'},
  {'key': 'en', 'label': 'English', 'flag': '🇬🇧'},
  {'key': 'es', 'label': 'Español', 'flag': '🇪🇸'},
  {'key': 'cn', 'label': '中文', 'flag': '🇨🇳'},
];

const Map<String, int> defaultTableColors = {
  'disponible': 0xFF22C55E,
  'indisponible': 0xFFEF4444,
  'bloquee': 0xFF9E9E9E,
};

const Map<String, int> defaultPinColors = {
  'libre': 0xFF22C55E,
  'libre_bientot': 0xFFFF9800,
  'reservee': 0xFFFF9800,
  'occupee': 0xFFEF4444,
  'bloquee': 0xFF9E9E9E,
};

class FloorTable {
  final String id;
  final String name;
  final int number;
  final int capacity;
  final String shape;
  double x;
  double y;
  String tableState;
  String pinStatus;
  final double size;
  double width;
  double height;
  double rotation;
  String? assignedClient;
  String? assignedOrderId;
  String? assignedRole;
  int? convives;
  bool? groupOrders;
  DateTime? serviceStartedAt;
  int? serviceDurationMin;
  int? serviceExtraMin;
  bool pmr;
  Map<String, dynamic>? manualReservation;
  Map<String, dynamic>? blockInfo;
  String? nextClient;
  String? nextReservationTime;
  String? nextOrderId;

  FloorTable({
    required this.id,
    required this.name,
    required this.number,
    required this.capacity,
    required this.shape,
    required this.x,
    required this.y,
    this.tableState = 'disponible',
    this.pinStatus = 'libre',
    this.size = 80,
    double? width,
    double? height,
    this.rotation = 0,
    this.assignedClient,
    this.assignedOrderId,
    this.assignedRole,
    this.convives,
    this.groupOrders,
    this.serviceStartedAt,
    this.serviceDurationMin,
    this.serviceExtraMin,
    this.pmr = false,
    this.manualReservation,
    this.blockInfo,
    this.nextClient,
    this.nextReservationTime,
    this.nextOrderId,
  })  : width = width ?? size,
        height = height ?? size;

  FloorTable copyWith({
    String? id,
    String? name,
    int? number,
    int? capacity,
    String? shape,
    double? x,
    double? y,
    String? tableState,
    String? pinStatus,
    double? size,
    double? width,
    double? height,
    double? rotation,
    String? assignedClient,
    String? assignedOrderId,
    String? assignedRole,
    int? convives,
    bool? groupOrders,
    DateTime? serviceStartedAt,
    int? serviceDurationMin,
    int? serviceExtraMin,
    bool? pmr,
    Map<String, dynamic>? manualReservation,
    Map<String, dynamic>? blockInfo,
    String? nextClient,
    String? nextReservationTime,
    String? nextOrderId,
    bool clearAssignment = false,
    bool clearManualReservation = false,
    bool clearBlockInfo = false,
    bool clearService = false,
    bool clearNextReservation = false,
  }) {
    return FloorTable(
      id: id ?? this.id,
      name: name ?? this.name,
      number: number ?? this.number,
      capacity: capacity ?? this.capacity,
      shape: shape ?? this.shape,
      x: x ?? this.x,
      y: y ?? this.y,
      tableState: tableState ?? this.tableState,
      pinStatus: pinStatus ?? this.pinStatus,
      size: size ?? this.size,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      assignedClient: clearAssignment ? null : (assignedClient ?? this.assignedClient),
      assignedOrderId: clearAssignment ? null : (assignedOrderId ?? this.assignedOrderId),
      assignedRole: clearAssignment ? null : (assignedRole ?? this.assignedRole),
      convives: clearAssignment ? null : (convives ?? this.convives),
      groupOrders: clearAssignment ? null : (groupOrders ?? this.groupOrders),
      serviceStartedAt: clearService ? null : (serviceStartedAt ?? this.serviceStartedAt),
      serviceDurationMin: clearService ? null : (serviceDurationMin ?? this.serviceDurationMin),
      serviceExtraMin: clearService ? null : (serviceExtraMin ?? this.serviceExtraMin),
      pmr: pmr ?? this.pmr,
      manualReservation: clearManualReservation ? null : (manualReservation ?? this.manualReservation),
      blockInfo: clearBlockInfo ? null : (blockInfo ?? this.blockInfo),
      nextClient: clearNextReservation ? null : (nextClient ?? this.nextClient),
      nextReservationTime: clearNextReservation ? null : (nextReservationTime ?? this.nextReservationTime),
      nextOrderId: clearNextReservation ? null : (nextOrderId ?? this.nextOrderId),
    );
  }
}

class FloorDecoration {
  final String id;
  final String type;
  double x;
  double y;
  final String label;
  double width;
  double height;
  final int color;
  double rotation;

  FloorDecoration({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.label,
    this.width = 40,
    this.height = 40,
    this.color = 0xFF8B4513,
    this.rotation = 0,
  });
}

class FloorRoom {
  final String id;
  String name;
  int bgColor;
  String? bgImage;
  List<FloorTable> tables;
  List<FloorDecoration> decorations;

  FloorRoom({
    required this.id,
    required this.name,
    this.bgColor = 0xFFF5E6D3,
    this.bgImage,
    List<FloorTable>? tables,
    List<FloorDecoration>? decorations,
  })  : tables = tables ?? [],
        decorations = decorations ?? [];
}

