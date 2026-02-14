import '../models/order.dart';
import '../models/user.dart';
import '../models/restaurant.dart';
import '../models/personnel.dart';

class DemoDataSource {
  static const String restaurantId = '9999';
  static const String restaurantName = 'La Belle Époque';

  static User get demoUser => User(
    id: '100',
    prenom: 'Marie',
    nom: 'Dupont',
    email: 'demo@labelle-epoque.fr',
    telephone: '01 42 33 44 55',
    role: 'ROLE_DIRECTEUR',
    isActive: true,
  );

  static const String _unsplashBase = 'https://images.unsplash.com/photo-';

  static Restaurant get demoRestaurant => Restaurant(
    id: restaurantId,
    nom: restaurantName,
    adresse: '24 Rue du Faubourg Saint-Honoré',
    ville: 'Paris',
    codePostal: '75008',
    telephone: '01 42 33 44 55',
    telephoneReservation: '01 42 33 44 56',
    email: 'contact@labelle-epoque.fr',
    siret: '123 456 789 00012',
    description: 'Restaurant gastronomique au cœur de Paris, La Belle Époque propose une cuisine française moderne et raffinée mettant en valeur les produits de saison.',
    precisions: 'Terrasse chauffée en hiver. Accessible PMR. Parking à proximité.',
    histoire: 'Fondé en 2018 par le Chef Antoine Moreau, La Belle Époque revisite les classiques de la gastronomie française dans un cadre élégant et chaleureux.',
    photoUrl: '${_unsplashBase}1517248135467-4c7edcad34c4?w=800&h=400&fit=crop',
    logoUrl: '${_unsplashBase}1555396273-367ea4eb4db5?w=200&h=200&fit=crop',
    photosPlats: [
      '${_unsplashBase}1544025162-d76694265947?w=400&h=400&fit=crop',
      '${_unsplashBase}1565299624946-b28f40a0ae38?w=400&h=400&fit=crop',
      '${_unsplashBase}1482049016688-2d3e1b311543?w=400&h=400&fit=crop',
      '${_unsplashBase}1504674900247-0877df9cc836?w=400&h=400&fit=crop',
    ],
    photos: [
      '${_unsplashBase}1552566626-52f8b828add9?w=400&h=400&fit=crop',
      '${_unsplashBase}1414235077428-338989a2e8c0?w=400&h=400&fit=crop',
      '${_unsplashBase}1559329007-40e41e0a4519?w=400&h=400&fit=crop',
      '${_unsplashBase}1537047902294-62a40c20a6ae?w=400&h=400&fit=crop',
      '${_unsplashBase}1466978913421-dad2ebd01d17?w=400&h=400&fit=crop',
      '${_unsplashBase}1560053608-13721e0d69da?w=400&h=400&fit=crop',
    ],
    typeCuisine: 'Française contemporaine',
    tags: ['Gastronomique', 'Terrasse', 'Groupe', 'Végétarien'],
    detailsRestaurant: ['Toilettes', 'Terrasse chauffée', 'Accessible PMR'],
    livraisonActive: true,
    aEmporterActive: true,
    surPlaceActive: true,
    modeCommande: ['Livraison', 'À emporter', 'Réservation'],
    cartesAcceptees: ['Visa', 'Mastercard', 'Amex', 'Apple Pay', 'Swile', 'Edenred'],
    horaires: {
      'lundi': {'ouverture': '11:30', 'fermeture': '14:30', 'ouverture2': '18:30', 'fermeture2': '22:30'},
      'mardi': {'ouverture': '11:30', 'fermeture': '14:30', 'ouverture2': '18:30', 'fermeture2': '22:30'},
      'mercredi': {'ouverture': '11:30', 'fermeture': '14:30', 'ouverture2': '18:30', 'fermeture2': '22:30'},
      'jeudi': {'ouverture': '11:30', 'fermeture': '14:30', 'ouverture2': '18:30', 'fermeture2': '22:30'},
      'vendredi': {'ouverture': '11:30', 'fermeture': '14:30', 'ouverture2': '18:30', 'fermeture2': '23:00'},
      'samedi': {'ouverture': '12:00', 'fermeture': '15:00', 'ouverture2': '19:00', 'fermeture2': '23:00'},
      'dimanche': null,
    },
  );

  static Map<String, dynamic> get restaurantDetailsJson => {
    'id': restaurantId,
    '@id': '/api/details-restaurants/$restaurantId',
    'nomRestaurant': restaurantName,
    'adressePostale': '24 Rue du Faubourg Saint-Honoré',
    'ville': 'Paris',
    'codePostal': '75008',
    'pays': 'France',
    'numeroTelephoneRestaurant': '01 42 33 44 55',
    'numeroTelephoneReservation': '01 42 33 44 56',
    'emailRestaurant': 'contact@labelle-epoque.fr',
    'numeroSiret': '123 456 789 00012',
    'description': demoRestaurant.description,
    'precisionsAjouter': demoRestaurant.precisions,
    'histoireRestaurant': demoRestaurant.histoire,
    'typeCuisine': 'Française contemporaine',
    'contentUrlLogoRestaurant': demoRestaurant.logoUrl,
    'contentUrlPhotoRestaurant': demoRestaurant.photoUrl,
    'contentUrlPhotoPlatBanniere1': demoRestaurant.photosPlats.isNotEmpty ? demoRestaurant.photosPlats[0] : null,
    'contentUrlPhotoPlatBanniere2': demoRestaurant.photosPlats.length > 1 ? demoRestaurant.photosPlats[1] : null,
    'contentUrlPhotoPlatBanniere3': demoRestaurant.photosPlats.length > 2 ? demoRestaurant.photosPlats[2] : null,
    'contentUrlPhotoPlatBanniere4': demoRestaurant.photosPlats.length > 3 ? demoRestaurant.photosPlats[3] : null,
    'photos': demoRestaurant.photos,
    'detailsRestaurant': demoRestaurant.detailsRestaurant,
    'modeCommandeProposee': ['Livraison', 'À emporter', 'Réservation'],
    'carteRestaurantAccepter': ['Visa', 'Mastercard', 'Amex', 'Apple Pay', 'Swile', 'Edenred'],
    'horaires': demoRestaurant.horaires,
    'tags': [
      {'@id': '/api/tags/1', 'id': '1', 'nom': 'Gastronomique'},
      {'@id': '/api/tags/2', 'id': '2', 'nom': 'Terrasse'},
      {'@id': '/api/tags/3', 'id': '3', 'nom': 'Groupe'},
      {'@id': '/api/tags/4', 'id': '4', 'nom': 'Végétarien'},
    ],
    'type': {'@id': '/api/type-restaurants/1', 'id': '1', 'nom': 'Française contemporaine'},
  };

  static Map<String, dynamic> get establishmentSettings => {
    'id': restaurantId,
    'nomRestaurant': restaurantName,
    'adressePostale': '24 Rue du Faubourg Saint-Honoré',
    'ville': 'Paris',
    'codePostal': '75008',
    'pays': 'France',
    'description': demoRestaurant.description,
    'precisionsAjouter': demoRestaurant.precisions,
    'histoireRestaurant': demoRestaurant.histoire,
    'typeCuisine': 'Française contemporaine',
  };

  static Map<String, dynamic> get timetableSettings => {
    'horaires': demoRestaurant.horaires,
    'joursOuverture': ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi'],
  };

  static Map<String, dynamic> get orderSettingsData => {
    'reservationEnabled': true,
    'emporterEnabled': true,
    'livraisonEnabled': true,
    'delaiPreparation': 25,
    'fraisLivraison': 3.50,
    'rayonLivraison': 5,
    'montantMinimumLivraison': 15.0,
    'montantMinimumEmporter': 10.0,
    'acceptationAutomatique': false,
  };

  static Map<String, dynamic> get informationsSettings => {
    'description': demoRestaurant.description,
    'precisionsAjouter': demoRestaurant.precisions,
    'histoireRestaurant': demoRestaurant.histoire,
  };

  static Map<String, dynamic> get teamSettings => {
    'personnels': _personnelListJson,
  };

  static Map<String, dynamic> get feedbackSettings => {
    'commentaires': _commentairesJson,
    'stats': commentairesStats,
    'totalPending': 3,
  };

  static Map<String, dynamic> get paymentSettings => {
    'stripeAccountId': 'acct_demo_1234',
    'stripeConnected': true,
    'iban': 'FR76 •••• •••• •••• •••• •••• •42',
    'bic': 'BNPAFRPP',
    'titulaire': 'La Belle Époque SAS',
    'sepaActive': true,
  };

  static Map<String, dynamic> get invoiceSettings => {
    'abonnementActif': true,
    'typeAbonnement': 'annuel',
    'dateDebut': DateTime.now().subtract(const Duration(days: 90)).toIso8601String(),
    'dateRenouvellement': DateTime.now().add(const Duration(days: 275)).toIso8601String(),
    'prixMensuel': 49.0,
    'prixAnnuel': 468.0,
    'avecTablette': false,
    'prixTablette': 299.0,
    'commissionLivraison': 1.2,
    'commissionEmporter': 0.8,
    'commissionSurPlace': 0.5,
  };

  static Map<String, dynamic> get fidelitySettings => {
    'actif': true,
    'pointsParEuro': 10,
    'seuilRecompense': 100,
    'reductionRecompense': 5.0,
    'typeRecompense': 'pourcentage',
  };

  static Map<String, dynamic> get commentairesStats => {
    'moyenne': 4.3,
    'total': 147,
    'distribution': {'5': 72, '4': 41, '3': 20, '2': 9, '1': 5},
    'pending': 3,
  };

  static List<Map<String, dynamic>> get restaurantTypes => [
    {'@id': '/api/type-restaurants/1', 'id': '1', 'libelle': 'Française contemporaine', 'tags': [
      {'@id': '/api/tags/1', 'id': '1', 'titre': 'Gastronomique'},
      {'@id': '/api/tags/2', 'id': '2', 'titre': 'Terrasse'},
      {'@id': '/api/tags/3', 'id': '3', 'titre': 'Groupe'},
    ]},
    {'@id': '/api/type-restaurants/2', 'id': '2', 'libelle': 'Italienne', 'tags': [
      {'@id': '/api/tags/5', 'id': '5', 'titre': 'Pizza'},
      {'@id': '/api/tags/6', 'id': '6', 'titre': 'Pâtes'},
    ]},
    {'@id': '/api/type-restaurants/3', 'id': '3', 'libelle': 'Japonaise', 'tags': [
      {'@id': '/api/tags/7', 'id': '7', 'titre': 'Sushi'},
      {'@id': '/api/tags/8', 'id': '8', 'titre': 'Ramen'},
    ]},
    {'@id': '/api/type-restaurants/4', 'id': '4', 'libelle': 'Végétarienne', 'tags': [
      {'@id': '/api/tags/4', 'id': '4', 'titre': 'Végétarien'},
      {'@id': '/api/tags/9', 'id': '9', 'titre': 'Vegan'},
    ]},
  ];

  static final List<Map<String, dynamic>> _personnelListJson = [
    {'id': '1', 'prenom': 'Antoine', 'nom': 'Moreau', 'role': 'directeur', 'email': 'antoine@labelle-epoque.fr', 'telephone': '06 12 34 56 78', 'isActive': true},
    {'id': '2', 'prenom': 'Sophie', 'nom': 'Martin', 'role': 'manager', 'email': 'sophie@labelle-epoque.fr', 'telephone': '06 23 45 67 89', 'isActive': true},
    {'id': '3', 'prenom': 'Lucas', 'nom': 'Bernard', 'role': 'cuisinier', 'email': 'lucas@labelle-epoque.fr', 'telephone': '06 34 56 78 90', 'isActive': true},
    {'id': '4', 'prenom': 'Emma', 'nom': 'Petit', 'role': 'serveur', 'email': 'emma@labelle-epoque.fr', 'telephone': '06 45 67 89 01', 'isActive': true},
    {'id': '5', 'prenom': 'Thomas', 'nom': 'Robert', 'role': 'cuisinier', 'email': 'thomas@labelle-epoque.fr', 'telephone': '06 56 78 90 12', 'isActive': true},
    {'id': '6', 'prenom': 'Julie', 'nom': 'Leroy', 'role': 'serveur', 'email': 'julie@labelle-epoque.fr', 'telephone': '06 67 89 01 23', 'isActive': false},
  ];

  static List<Personnel> get personnelList => _personnelListJson.map((e) => Personnel.fromJson(e)).toList();

  static final List<Map<String, dynamic>> _commentairesJson = [
    {'id': '1', 'auteur': 'Jean-Pierre L.', 'note': 5, 'commentaire': 'Excellent repas, le filet de bœuf était parfaitement cuit. Service impeccable !', 'date': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(), 'reponse': 'Merci beaucoup Jean-Pierre ! Nous sommes ravis que vous ayez apprécié.', 'type': 'livraison'},
    {'id': '2', 'auteur': 'Isabelle M.', 'note': 4, 'commentaire': 'Très bonne cuisine, terrasse agréable. Juste un peu d\'attente pour le dessert.', 'date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(), 'reponse': null, 'type': 'reservation'},
    {'id': '3', 'auteur': 'François D.', 'note': 5, 'commentaire': 'Le menu dégustation est une merveille. Chaque plat est un voyage gustatif.', 'date': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(), 'reponse': null, 'type': 'reservation'},
    {'id': '4', 'auteur': 'Claire B.', 'note': 3, 'commentaire': 'Bonne cuisine mais le rapport qualité-prix pourrait être meilleur.', 'date': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(), 'reponse': 'Merci Claire pour votre retour. Nous prenons note de vos remarques.', 'type': 'emporter'},
    {'id': '5', 'auteur': 'Marc T.', 'note': 5, 'commentaire': 'La livraison était rapide et les plats encore chauds. Bravo !', 'date': DateTime.now().subtract(const Duration(days: 7)).toIso8601String(), 'reponse': null, 'type': 'livraison'},
    {'id': '6', 'auteur': 'Nathalie S.', 'note': 4, 'commentaire': 'Commande à emporter parfaite. Le tartare de saumon est incroyable.', 'date': DateTime.now().subtract(const Duration(days: 8)).toIso8601String(), 'reponse': 'Merci Nathalie ! Le tartare est notre spécialité.', 'type': 'emporter'},
  ];

  static List<Map<String, dynamic>> get commentaires => _commentairesJson;

  // --- DASHBOARD STATS ---
  static Map<String, dynamic> get dashboardStats => {
    'chiffreAffaires': 12847.50,
    'chiffreAffairesEvolution': 8.3,
    'nombreCommandes': 186,
    'nombreCommandesEvolution': 12.1,
    'panierMoyen': 69.07,
    'panierMoyenEvolution': -2.4,
    'nombreClients': 142,
    'nombreClientsEvolution': 15.6,
    'noteMoyenne': 4.7,
    'commandesParType': {
      'livraison': 72,
      'emporter': 54,
      'reservation': 60,
    },
    'commandesParJour': [
      {'jour': 'Lun', 'total': 24},
      {'jour': 'Mar', 'total': 28},
      {'jour': 'Mer', 'total': 22},
      {'jour': 'Jeu', 'total': 30},
      {'jour': 'Ven', 'total': 35},
      {'jour': 'Sam', 'total': 32},
      {'jour': 'Dim', 'total': 15},
    ],
    'platsPopulaires': [
      {'nom': 'Filet de Bœuf Rossini', 'quantite': 45, 'ca': 1575.0},
      {'nom': 'Tartare de Saumon', 'quantite': 38, 'ca': 836.0},
      {'nom': 'Risotto aux Cèpes', 'quantite': 32, 'ca': 736.0},
      {'nom': 'Tarte Tatin', 'quantite': 28, 'ca': 364.0},
      {'nom': 'Soupe à l\'Oignon', 'quantite': 25, 'ca': 275.0},
    ],
    'revenus': [
      {'mois': 'Sep', 'total': 9800.0},
      {'mois': 'Oct', 'total': 11200.0},
      {'mois': 'Nov', 'total': 10500.0},
      {'mois': 'Dec', 'total': 13400.0},
      {'mois': 'Jan', 'total': 11800.0},
      {'mois': 'Fév', 'total': 12847.0},
    ],
  };

  static Map<String, dynamic> get randomFeedback => {
    'auteur': 'Jean-Pierre L.',
    'note': 5,
    'commentaire': 'Excellent repas, le filet de bœuf était parfaitement cuit. Service impeccable !',
    'date': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
  };

  static Map<String, dynamic> get randomComment => {
    'auteur': 'François D.',
    'note': 5,
    'commentaire': 'Le menu dégustation est une merveille.',
    'date': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
  };

  // --- MENUS ---
  static List<Map<String, dynamic>> get menuRestaurantsJson => [
    {
      'id': '1', '@id': '/api/menus/1',
      'nom': 'Menu du Midi', 'description': 'Notre sélection du midi, entrée + plat ou plat + dessert', 'actif': true, 'type': 'midi',
    },
    {
      'id': '2', '@id': '/api/menus/2',
      'nom': 'Carte du Soir', 'description': 'L\'intégralité de notre carte pour le service du soir', 'actif': true, 'type': 'soir',
    },
    {
      'id': '3', '@id': '/api/menus/3',
      'nom': 'Menu Dégustation', 'description': '5 plats signature du Chef Antoine', 'actif': true, 'type': 'degustation',
    },
  ];

  static List<Map<String, dynamic>> get menuCategoriesJson => [
    {'id': '10', '@id': '/api/categories/10', 'nom': 'Entrées', 'description': 'Nos entrées fraîches', 'actif': true, 'ordre': 1},
    {'id': '11', '@id': '/api/categories/11', 'nom': 'Plats', 'description': 'Nos plats principaux', 'actif': true, 'ordre': 2},
    {'id': '12', '@id': '/api/categories/12', 'nom': 'Desserts', 'description': 'Nos desserts maison', 'actif': true, 'ordre': 3},
    {'id': '13', '@id': '/api/categories/13', 'nom': 'Boissons', 'description': 'Eaux, jus, sodas', 'actif': true, 'ordre': 4},
    {'id': '14', '@id': '/api/categories/14', 'nom': 'Vins', 'description': 'Notre carte des vins', 'actif': true, 'ordre': 5},
  ];

  static List<Map<String, dynamic>> get menuItemsJson => [
    {'id': '101', 'nom': 'Soupe à l\'Oignon Gratinée', 'description': 'Soupe à l\'oignon traditionnelle, croutons et gruyère gratiné', 'prix': 11.0, 'actif': true, 'categorieId': '10', 'type': 'entree', 'allergenes': ['gluten', 'lait'], 'diet': []},
    {'id': '102', 'nom': 'Tartare de Saumon', 'description': 'Saumon frais Label Rouge, avocat, agrumes et aneth', 'prix': 22.0, 'actif': true, 'categorieId': '10', 'type': 'entree', 'allergenes': ['poisson'], 'diet': ['sans-gluten']},
    {'id': '103', 'nom': 'Foie Gras Maison', 'description': 'Foie gras de canard mi-cuit, chutney de figues et brioche toastée', 'prix': 24.0, 'actif': true, 'categorieId': '10', 'type': 'entree', 'allergenes': ['gluten'], 'diet': []},
    {'id': '104', 'nom': 'Salade César', 'description': 'Romaine, poulet grillé, parmesan, croûtons et sauce César maison', 'prix': 16.0, 'actif': true, 'categorieId': '10', 'type': 'entree', 'allergenes': ['gluten', 'lait', 'oeufs'], 'diet': []},

    {'id': '201', 'nom': 'Filet de Bœuf Rossini', 'description': 'Filet de bœuf Angus, escalope de foie gras poêlé, sauce aux truffes', 'prix': 35.0, 'actif': true, 'categorieId': '11', 'type': 'plat', 'allergenes': [], 'diet': ['sans-gluten']},
    {'id': '202', 'nom': 'Risotto aux Cèpes', 'description': 'Risotto crémeux aux cèpes frais, copeaux de parmesan et huile de truffe', 'prix': 23.0, 'actif': true, 'categorieId': '11', 'type': 'plat', 'allergenes': ['lait'], 'diet': ['végétarien']},
    {'id': '203', 'nom': 'Filet de Bar Rôti', 'description': 'Bar de ligne rôti, risotto de petit épeautre, jus de coquillages', 'prix': 28.0, 'actif': true, 'categorieId': '11', 'type': 'plat', 'allergenes': ['poisson', 'gluten'], 'diet': []},
    {'id': '204', 'nom': 'Magret de Canard', 'description': 'Magret de canard laqué au miel, gratin dauphinois et légumes de saison', 'prix': 26.0, 'actif': true, 'categorieId': '11', 'type': 'plat', 'allergenes': ['lait'], 'diet': ['sans-gluten']},
    {'id': '205', 'nom': 'Burger Gourmet', 'description': 'Pain brioché, steak Black Angus 180g, cheddar affiné, bacon fumé, frites maison', 'prix': 19.0, 'actif': true, 'categorieId': '11', 'type': 'plat', 'allergenes': ['gluten', 'lait', 'oeufs'], 'diet': []},

    {'id': '301', 'nom': 'Tarte Tatin', 'description': 'Tarte Tatin aux pommes caramélisées, crème fraîche d\'Isigny', 'prix': 13.0, 'actif': true, 'categorieId': '12', 'type': 'dessert', 'allergenes': ['gluten', 'lait', 'oeufs'], 'diet': []},
    {'id': '302', 'nom': 'Crème Brûlée à la Vanille', 'description': 'Crème brûlée à la vanille de Madagascar', 'prix': 11.0, 'actif': true, 'categorieId': '12', 'type': 'dessert', 'allergenes': ['lait', 'oeufs'], 'diet': ['sans-gluten']},
    {'id': '303', 'nom': 'Fondant au Chocolat', 'description': 'Fondant au chocolat noir 70%, cœur coulant, glace vanille', 'prix': 14.0, 'actif': true, 'categorieId': '12', 'type': 'dessert', 'allergenes': ['gluten', 'lait', 'oeufs'], 'diet': []},
    {'id': '304', 'nom': 'Assiette de Fromages', 'description': 'Sélection de 5 fromages affinés, confiture et noix', 'prix': 15.0, 'actif': true, 'categorieId': '12', 'type': 'dessert', 'allergenes': ['lait', 'fruits à coques'], 'diet': ['sans-gluten']},

    {'id': '401', 'nom': 'Eau Minérale', 'description': 'Evian 75cl', 'prix': 5.0, 'actif': true, 'categorieId': '13', 'type': 'boisson', 'allergenes': [], 'diet': []},
    {'id': '402', 'nom': 'Jus de Fruits Pressé', 'description': 'Orange, pomme ou pamplemousse', 'prix': 6.0, 'actif': true, 'categorieId': '13', 'type': 'boisson', 'allergenes': [], 'diet': ['vegan']},
    {'id': '403', 'nom': 'Café Gourmand', 'description': 'Expresso, mini fondant, crème brûlée, macaron', 'prix': 9.0, 'actif': true, 'categorieId': '13', 'type': 'boisson', 'allergenes': ['gluten', 'lait', 'oeufs'], 'diet': []},
  ];

  static List<Map<String, dynamic>> get menuElementsJson => menuItemsJson;

  // --- ORDERS ---
  static List<Order> get demoOrders {
    final now = DateTime.now();
    return [
      Order(
        id: 'D001', numeroCommande: 'GE-LIV-2026-0147',
        client: 'Pierre Durand', telephone: '06 78 90 12 34',
        date: now.subtract(const Duration(minutes: 5)), dateSaisie: now.subtract(const Duration(minutes: 5)),
        prix: 68.0, type: 'livraison', etat: 'Nouvelle commande',
        etatFacture: 'Payée',
        repas: [
          OrderItem(nom: 'Filet de Bœuf Rossini', prix: 35.0, quantite: 1, infos: 'Filet de bœuf Angus, escalope de foie gras poêlé, sauce aux truffes', toppings: [OrderItemTopping(nom: 'Sauce béarnaise', prix: 2.5)]),
          OrderItem(nom: 'Tartare de Saumon', prix: 22.0, quantite: 1, infos: 'Saumon frais Label Rouge, avocat, agrumes et aneth'),
          OrderItem(nom: 'Crème Brûlée à la Vanille', prix: 11.0, quantite: 1, infos: 'Vanille de Madagascar'),
        ],
        commentaire: 'Sans oignon svp. Interphone 4B.',
        source: 'app',
      ),
      Order(
        id: 'D002', numeroCommande: 'GE-LIV-2026-0146',
        client: 'Camille Roux', telephone: '06 11 22 33 44',
        date: now.subtract(const Duration(minutes: 18)), dateSaisie: now.subtract(const Duration(minutes: 18)),
        prix: 42.0, type: 'livraison', etat: 'En attente de préparation',
        etatFacture: 'Payée',
        repas: [
          OrderItem(nom: 'Burger Gourmet', prix: 19.0, quantite: 2, infos: 'Pain brioché, steak Black Angus 180g, cheddar affiné, bacon fumé, frites maison', toppings: [OrderItemTopping(nom: 'Supplément bacon', prix: 2.0), OrderItemTopping(nom: 'Cheddar double', prix: 1.5)]),
          OrderItem(nom: 'Fondant au Chocolat', prix: 14.0, quantite: 1, infos: 'Chocolat noir 70%, cœur coulant', toppings: [OrderItemTopping(nom: 'Supplément glace vanille', prix: 3.0)]),
        ],
        source: 'web',
      ),
      Order(
        id: 'D003', numeroCommande: 'GE-LIV-2026-0145',
        client: 'Julien Mercier', telephone: '06 55 66 77 88',
        date: now.subtract(const Duration(minutes: 35)), dateSaisie: now.subtract(const Duration(minutes: 35)),
        prix: 57.0, type: 'livraison', etat: 'En cuisine',
        etatFacture: 'Payée',
        serviceStatus: 'en_preparation',
        repas: [
          OrderItem(nom: 'Foie Gras Maison', prix: 24.0, quantite: 1, infos: 'Foie gras de canard mi-cuit, chutney de figues et brioche toastée'),
          OrderItem(nom: 'Magret de Canard', prix: 26.0, quantite: 1, infos: 'Magret laqué au miel, gratin dauphinois et légumes de saison', toppings: [OrderItemTopping(nom: 'Purée maison', prix: 4.0), OrderItemTopping(nom: 'Sauce au poivre', prix: 2.0)]),
          OrderItem(nom: 'Eau Minérale', prix: 5.0, quantite: 1, infos: 'Evian 75cl'),
        ],
        prepTime: 25,
        source: 'app',
      ),
      Order(
        id: 'D004', numeroCommande: 'GE-LIV-2026-0144',
        client: 'Amélie Faure', telephone: '06 99 88 77 66',
        date: now.subtract(const Duration(hours: 1)), dateSaisie: now.subtract(const Duration(hours: 1)),
        prix: 93.0, type: 'livraison', etat: 'En cours de service',
        etatFacture: 'Payée',
        serviceStatus: 'prete', deliveryStatus: 'en_attente_livreur',
        repas: [
          OrderItem(nom: 'Salade César', prix: 16.0, quantite: 2, infos: 'Romaine, poulet grillé, parmesan, croûtons et sauce César maison'),
          OrderItem(nom: 'Filet de Bar Rôti', prix: 28.0, quantite: 1, infos: 'Bar de ligne rôti, risotto de petit épeautre, jus de coquillages', toppings: [OrderItemTopping(nom: 'Risotto crémeux', prix: 5.0)]),
          OrderItem(nom: 'Risotto aux Cèpes', prix: 23.0, quantite: 1, infos: 'Risotto crémeux aux cèpes frais, copeaux de parmesan et huile de truffe'),
          OrderItem(nom: 'Tarte Tatin', prix: 13.0, quantite: 1, infos: 'Pommes caramélisées, crème fraîche d\'Isigny'),
        ],
        source: 'app',
      ),
      Order(
        id: 'D005', numeroCommande: 'GE-LIV-2026-0143',
        client: 'Nicolas Blanc', telephone: '06 12 34 56 99',
        date: now.subtract(const Duration(hours: 2)), dateSaisie: now.subtract(const Duration(hours: 2)),
        prix: 48.0, type: 'livraison', etat: 'Traité',
        etatFacture: 'Payée',
        etatReel: 'Livré',
        livreur: {'nom': 'Karim B.', 'telephone': '06 00 11 22 33'},
        trackingMapLink: 'https://stuart.com/tracking/demo',
        deliveryProviderName: 'Stuart',
        repas: [
          OrderItem(nom: 'Soupe à l\'Oignon Gratinée', prix: 11.0, quantite: 1, infos: 'Soupe à l\'oignon traditionnelle, croutons et gruyère gratiné'),
          OrderItem(nom: 'Burger Gourmet', prix: 19.0, quantite: 1, infos: 'Pain brioché, steak Black Angus, cheddar affiné', toppings: [OrderItemTopping(nom: 'Frites maison', prix: 4.0)]),
          OrderItem(nom: 'Fondant au Chocolat', prix: 14.0, quantite: 1, infos: 'Chocolat noir 70%, cœur coulant, glace vanille'),
        ],
        source: 'web',
      ),
      Order(
        id: 'D006', numeroCommande: 'GE-LIV-2026-0142',
        client: 'Marie Lefèvre', telephone: '06 44 33 22 11',
        date: now.subtract(const Duration(hours: 3)), dateSaisie: now.subtract(const Duration(hours: 3)),
        prix: 35.0, type: 'livraison', etat: 'Traité',
        etatFacture: 'Annulée',
        etatReel: 'Annulée par le client',
        repas: [
          OrderItem(nom: 'Tartare de Saumon', prix: 22.0, quantite: 1, infos: 'Saumon frais Label Rouge, avocat, agrumes'),
          OrderItem(nom: 'Tarte Tatin', prix: 13.0, quantite: 1, infos: 'Pommes caramélisées, crème fraîche'),
        ],
        source: 'app',
      ),

      Order(
        id: 'D010', numeroCommande: 'GE-EMP-2026-0089',
        client: 'Sophie Laurent', telephone: '06 33 44 55 66',
        date: now.subtract(const Duration(minutes: 3)), dateSaisie: now.subtract(const Duration(minutes: 3)),
        prix: 38.0, type: 'à emporter', etat: 'Nouvelle commande',
        etatFacture: 'Payée',
        repas: [
          OrderItem(nom: 'Tartare de Saumon', prix: 22.0, quantite: 1, infos: 'Saumon frais Label Rouge, avocat, sésame, agrumes'),
          OrderItem(nom: 'Salade César', prix: 16.0, quantite: 1, infos: 'Romaine, poulet grillé, parmesan, croûtons', toppings: [OrderItemTopping(nom: 'Supplément poulet', prix: 3.5)]),
        ],
        avecCouverts: true,
        source: 'app',
      ),
      Order(
        id: 'D011', numeroCommande: 'GE-EMP-2026-0088',
        client: 'Paul Girard', telephone: '06 77 88 99 00',
        date: now.subtract(const Duration(minutes: 25)), dateSaisie: now.subtract(const Duration(minutes: 25)),
        prix: 32.0, type: 'à emporter', etat: 'En cuisine',
        etatFacture: 'Payée',
        serviceStatus: 'en_preparation',
        repas: [
          OrderItem(nom: 'Burger Gourmet', prix: 19.0, quantite: 1, infos: 'Pain brioché, steak Black Angus, cheddar affiné, frites maison'),
          OrderItem(nom: 'Crème Brûlée à la Vanille', prix: 11.0, quantite: 1, infos: 'Vanille de Madagascar, caramélisée minute'),
        ],
        avecCouverts: false, prepTime: 15,
        source: 'web',
      ),
      Order(
        id: 'D012', numeroCommande: 'GE-EMP-2026-0087',
        client: 'Laura Morel', telephone: '06 22 33 44 55',
        date: now.subtract(const Duration(minutes: 45)), dateSaisie: now.subtract(const Duration(minutes: 45)),
        prix: 58.0, type: 'à emporter', etat: 'En cours de service',
        etatFacture: 'Payée',
        serviceStatus: 'prete',
        repas: [
          OrderItem(nom: 'Filet de Bœuf Rossini', prix: 35.0, quantite: 1, infos: 'Filet de bœuf Angus, foie gras poêlé, sauce truffes', toppings: [OrderItemTopping(nom: 'Purée truffée', prix: 6.0)]),
          OrderItem(nom: 'Risotto aux Cèpes', prix: 23.0, quantite: 1, infos: 'Cèpes frais, parmesan 24 mois, huile de truffe'),
        ],
        source: 'app',
      ),

      Order(
        id: 'D020', numeroCommande: 'GE-RES-2026-0065',
        client: 'Famille Bonnet', telephone: '06 44 55 66 77',
        date: now, dateSaisie: now.subtract(const Duration(days: 1)),
        dateService: now.add(const Duration(hours: 1)),
        reservationPour: now.add(const Duration(hours: 1)),
        prix: 0.0, type: 'réservation', etat: 'Nouvelle commande',
        etatFacture: 'En attente du choix des plats',
        empreinteCB: 5.0,
        nombrePersonnes: 4, tableNumber: '7',
        commentaire: 'Anniversaire - prévoir un gâteau',
        repas: [],
        source: 'app',
      ),
      Order(
        id: 'D021', numeroCommande: 'GE-RES-2026-0064',
        client: 'M. et Mme Leclerc', telephone: '06 88 99 00 11',
        date: now, dateSaisie: now.subtract(const Duration(days: 2)),
        dateService: now.subtract(const Duration(minutes: 25)),
        reservationPour: now.subtract(const Duration(minutes: 25)),
        prix: 78.0, type: 'réservation', etat: 'En cours de service',
        etatFacture: 'Payée',
        serviceStatus: 'service_demarre',
        serviceStartedAt: now.subtract(const Duration(minutes: 25)).millisecondsSinceEpoch,
        serviceDurationMin: 45,
        empreinteCB: 5.0,
        nombrePersonnes: 2, tableNumber: '3',
        terrasse: true,
        repas: [
          OrderItem(nom: 'Foie Gras Maison', prix: 24.0, quantite: 1, infos: 'Foie gras de canard mi-cuit, chutney de figues et brioche'),
          OrderItem(nom: 'Filet de Bar Rôti', prix: 28.0, quantite: 1, infos: 'Bar de ligne rôti, jus de coquillages', toppings: [OrderItemTopping(nom: 'Légumes grillés', prix: 4.0)]),
          OrderItem(nom: 'Crème Brûlée à la Vanille', prix: 11.0, quantite: 2, infos: 'Vanille de Madagascar'),
        ],
        source: 'web',
      ),
      Order(
        id: 'D024', numeroCommande: 'GE-RES-2026-0061',
        client: 'Ahmed Benali', telephone: '06 77 66 55 44',
        date: now, dateSaisie: now.subtract(const Duration(hours: 2)),
        dateService: now.subtract(const Duration(minutes: 15)),
        reservationPour: now.subtract(const Duration(minutes: 15)),
        prix: 95.0, type: 'réservation', etat: 'En cours de service',
        etatFacture: 'Payée',
        serviceStatus: 'service_demarre',
        serviceStartedAt: now.subtract(const Duration(minutes: 15)).millisecondsSinceEpoch,
        serviceDurationMin: 60,
        empreinteCB: 5.0,
        nombrePersonnes: 3, tableNumber: '9',
        repas: [
          OrderItem(nom: 'Tartare de Saumon', prix: 22.0, quantite: 1, infos: 'Saumon frais Label Rouge, avocat, agrumes et aneth'),
          OrderItem(nom: 'Magret de Canard', prix: 26.0, quantite: 2, infos: 'Magret laqué au miel, gratin dauphinois et légumes de saison', toppings: [OrderItemTopping(nom: 'Sauce au poivre', prix: 2.0)]),
          OrderItem(nom: 'Fondant au Chocolat', prix: 14.0, quantite: 1, infos: 'Chocolat noir 70%, cœur coulant, glace vanille'),
        ],
        source: 'app',
      ),
      Order(
        id: 'D022', numeroCommande: 'GE-RES-2026-0063',
        client: 'Groupe Entreprise Axia', telephone: '01 23 45 67 89',
        date: now, dateSaisie: now.subtract(const Duration(days: 3)),
        dateService: now.subtract(const Duration(minutes: 30)),
        reservationPour: now.subtract(const Duration(minutes: 30)),
        prix: 280.0, type: 'réservation', etat: 'En cours de service',
        etatFacture: 'Payée',
        serviceStatus: 'service_demarre',
        serviceStartedAt: now.subtract(const Duration(minutes: 30)).millisecondsSinceEpoch,
        serviceDurationMin: 90,
        empreinteCB: 5.0,
        nombrePersonnes: 8, tableNumber: '12',
        commandeGroupee: true, groupId: 'GRP001', groupRole: 'hote',
        repas: [
          OrderItem(nom: 'Menu Dégustation 5 services', prix: 35.0, quantite: 8, infos: 'Amuse-bouche, Entrée du Chef, Poisson, Viande, Dessert signature'),
        ],
        source: 'app',
      ),
      Order(
        id: 'D023', numeroCommande: 'GE-RES-2026-0062',
        client: 'Charlotte Dupuis', telephone: '06 11 00 99 88',
        date: now.subtract(const Duration(days: 1)),
        dateSaisie: now.subtract(const Duration(days: 3)),
        dateService: now.subtract(const Duration(days: 1)),
        reservationPour: now.subtract(const Duration(days: 1)),
        prix: 125.0, type: 'réservation', etat: 'Traité',
        etatFacture: 'Payée',
        etatReel: 'Servi au restaurant',
        empreinteCB: 5.0,
        nombrePersonnes: 3, tableNumber: '5',
        repas: [
          OrderItem(nom: 'Foie Gras Maison', prix: 24.0, quantite: 2, infos: 'Foie gras mi-cuit, chutney de figues, pain toasté'),
          OrderItem(nom: 'Filet de Bœuf Rossini', prix: 35.0, quantite: 1, infos: 'Filet Angus, foie gras poêlé, sauce truffes', toppings: [OrderItemTopping(nom: 'Sauce périgueux', prix: 3.0), OrderItemTopping(nom: 'Gratin dauphinois', prix: 4.5)]),
          OrderItem(nom: 'Magret de Canard', prix: 26.0, quantite: 1, infos: 'Magret laqué au miel, légumes de saison', toppings: [OrderItemTopping(nom: 'Sauce au miel', prix: 2.0)]),
          OrderItem(nom: 'Fondant au Chocolat', prix: 14.0, quantite: 2, infos: 'Chocolat noir 70%, cœur coulant, glace vanille'),
        ],
        source: 'app',
      ),
    ];
  }

  static List<Map<String, dynamic>> get ordersJson =>
      demoOrders.map((o) => _orderToJson(o)).toList();

  static Map<String, dynamic> _orderToJson(Order o) => {
    'id': o.id,
    '@id': '/api/commandes-clients/${o.id}',
    'numeroCommande': o.numeroCommande,
    'client': {'nom': o.client, 'telephone': o.telephone},
    'nomClient': o.client,
    'telephoneClient': o.telephone,
    'date': o.date.toIso8601String(),
    'dateSaisie': (o.dateSaisie ?? o.date).toIso8601String(),
    'dateService': o.dateService?.toIso8601String(),
    'reservationPour': o.reservationPour?.toIso8601String(),
    'prix': o.prix,
    'montantTotal': o.prix,
    'type': o.type,
    'etat': o.etat,
    'etatReel': o.etatReel,
    'etatFacture': o.etatFacture,
    'empreinteCB': o.empreinteCB,
    'serviceStatus': o.serviceStatus,
    'deliveryStatus': o.deliveryStatus,
    'repas': o.repas.map((r) => r.toJson()).toList(),
    'nombrePersonnes': o.nombrePersonnes,
    'tableNumber': o.tableNumber,
    'commentaire': o.commentaire,
    'commandeGroupee': o.commandeGroupee,
    'groupId': o.groupId,
    'groupRole': o.groupRole,
    'terrasse': o.terrasse,
    'avecCouverts': o.avecCouverts,
    'livreur': o.livreur,
    'trackingMapLink': o.trackingMapLink,
    'source': o.source,
    'prepTime': o.prepTime,
  };

  // --- PROMOTIONS ---
  static List<Map<String, dynamic>> get promotionsJson {
    final now = DateTime.now();
    final promo1Start = now.subtract(const Duration(days: 15)).toIso8601String();
    final promo1End = now.add(const Duration(days: 75)).toIso8601String();
    final promo2Start = now.subtract(const Duration(days: 5)).toIso8601String();
    final promo2End = now.add(const Duration(days: 85)).toIso8601String();
    final promo3Start = now.subtract(const Duration(days: 60)).toIso8601String();
    final promo3End = now.subtract(const Duration(days: 1)).toIso8601String();
    return [
      {
        'id': '1', '@id': '/api/promotions/1', 'apiId': '1',
        'nom': 'Happy Hour -20%',
        'description': 'Réduction de 20% sur toutes les commandes entre 15h et 18h. Valable en livraison et à emporter.',
        'type': 'pourcentage', 'reductionType': 'pourcentage', 'value': 20, 'reduction': 20.0, 'valeur': 20.0,
        'actif': true, 'active': true,
        'dateDebut': promo1Start, 'dateFin': promo1End,
        'startDate': promo1Start, 'endDate': promo1End,
        'couleur': 'orange', 'color': 'orange',
        'categories': [], 'cibleAudience': 'tous',
        'modesCommande': ['livraison', 'emporter'],
        'orderModes': ['livraison', 'emporter'],
        'dateActivation': promo1Start,
      },
      {
        'id': '2', '@id': '/api/promotions/2', 'apiId': '2',
        'nom': 'Dessert Offert',
        'description': 'Un dessert offert pour toute commande supérieure à 50€. Réservé aux nouveaux clients en réservation de table.',
        'type': 'gratuit', 'reductionType': 'gratuit', 'value': 0, 'reduction': 0.0, 'valeur': 0.0,
        'actif': true, 'active': true,
        'dateDebut': promo2Start, 'dateFin': promo2End,
        'startDate': promo2Start, 'endDate': promo2End,
        'couleur': 'green', 'color': 'green',
        'categories': [], 'cibleAudience': 'nouveaux',
        'modesCommande': ['reservation'],
        'orderModes': ['reservation'],
        'dateActivation': promo2Start,
      },
      {
        'id': '3', '@id': '/api/promotions/3', 'apiId': '3',
        'nom': 'Réduction 5€',
        'description': '5€ de réduction sur la première commande en livraison. Offre expirée, réservée aux nouveaux clients.',
        'type': 'montant', 'reductionType': 'montant', 'value': 5, 'reduction': 5.0, 'valeur': 5.0,
        'actif': false, 'active': false,
        'dateDebut': promo3Start, 'dateFin': promo3End,
        'startDate': promo3Start, 'endDate': promo3End,
        'couleur': 'purple', 'color': 'purple',
        'categories': [], 'cibleAudience': 'nouveaux',
        'modesCommande': ['livraison'],
        'orderModes': ['livraison'],
        'dateActivation': promo3Start,
      },
    ];
  }

  // --- FLOOR PLAN ---
  static List<Map<String, dynamic>> get sallesJson {
    return [
      {
        'id': '1', '@id': '/api/salles/1',
        'nom': 'Salle Principale', 'capacite': 40, 'actif': true,
        'couleurFond': 0xFFF5E6D3,
        'tables': [
          {'id': '1', 'numero': '1', 'places': 4, 'forme': 'circle', 'x': 100, 'y': 100, 'taille': 80},
          {'id': '2', 'numero': '2', 'places': 2, 'forme': 'circle', 'x': 250, 'y': 100, 'taille': 70},
          {'id': '3', 'numero': '3', 'places': 6, 'forme': 'rect', 'x': 400, 'y': 100, 'taille': 80, 'largeur': 150, 'hauteur': 90},
          {'id': '4', 'numero': '4', 'places': 4, 'forme': 'circle', 'x': 100, 'y': 260, 'taille': 80},
          {'id': '5', 'numero': '5', 'places': 8, 'forme': 'rect', 'x': 280, 'y': 260, 'taille': 80, 'largeur': 180, 'hauteur': 100},
          {'id': '6', 'numero': '6', 'places': 2, 'forme': 'circle', 'x': 520, 'y': 260, 'taille': 70},
          {'id': '7', 'numero': '7', 'places': 4, 'forme': 'circle', 'x': 180, 'y': 420, 'taille': 80},
          {'id': '8', 'numero': '8', 'places': 4, 'forme': 'circle', 'x': 380, 'y': 420, 'taille': 80},
        ],
      },
      {
        'id': '2', '@id': '/api/salles/2',
        'nom': 'Terrasse', 'capacite': 24, 'actif': true,
        'couleurFond': 0xFFE8F5E9,
        'tables': [
          {'id': '9', 'numero': '9', 'places': 4, 'forme': 'circle', 'x': 120, 'y': 120, 'taille': 80},
          {'id': '10', 'numero': '10', 'places': 4, 'forme': 'circle', 'x': 300, 'y': 120, 'taille': 80},
          {'id': '11', 'numero': '11', 'places': 6, 'forme': 'rect', 'x': 180, 'y': 280, 'taille': 80, 'largeur': 160, 'hauteur': 90},
          {'id': '12', 'numero': '12', 'places': 10, 'forme': 'rect', 'x': 400, 'y': 270, 'taille': 80, 'largeur': 180, 'hauteur': 100},
        ],
      },
    ];
  }

  // --- FAQ ---
  static List<Map<String, dynamic>> get faqJson => [
    {'id': '1', 'question': 'Comment modifier mes horaires d\'ouverture ?', 'reponse': 'Rendez-vous dans Paramètres > Horaires pour modifier vos créneaux d\'ouverture.', 'categorie': 'general'},
    {'id': '2', 'question': 'Comment ajouter un plat à ma carte ?', 'reponse': 'Dans la section Menu, cliquez sur "Ajouter un élément" puis remplissez les informations du plat.', 'categorie': 'menu'},
    {'id': '3', 'question': 'Comment gérer les commandes en livraison ?', 'reponse': 'Les commandes en livraison apparaissent dans l\'onglet Livraison. Acceptez-les et suivez leur progression.', 'categorie': 'commandes'},
    {'id': '4', 'question': 'Comment mettre en pause les commandes ?', 'reponse': 'Utilisez le bouton pause flottant sur la droite de l\'écran pour suspendre temporairement la réception de commandes.', 'categorie': 'commandes'},
    {'id': '5', 'question': 'Comment configurer ma zone de livraison ?', 'reponse': 'Dans Paramètres > Commandes, vous pouvez définir le rayon de livraison et les frais associés.', 'categorie': 'livraison'},
  ];

  // --- CLIENTS ---
  static List<Map<String, dynamic>> get clientsJson => [
    {'id': '1', 'nom': 'Pierre Durand', 'email': 'pierre.durand@email.fr', 'telephone': '06 78 90 12 34', 'nombreCommandes': 12, 'totalDepense': 540.0, 'dernièreCommande': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String()},
    {'id': '2', 'nom': 'Camille Roux', 'email': 'camille.roux@email.fr', 'telephone': '06 11 22 33 44', 'nombreCommandes': 8, 'totalDepense': 320.0, 'dernièreCommande': DateTime.now().subtract(const Duration(minutes: 18)).toIso8601String()},
    {'id': '3', 'nom': 'Famille Bonnet', 'email': 'bonnet.famille@email.fr', 'telephone': '06 44 55 66 77', 'nombreCommandes': 5, 'totalDepense': 475.0, 'dernièreCommande': DateTime.now().subtract(const Duration(days: 7)).toIso8601String()},
    {'id': '4', 'nom': 'Sophie Laurent', 'email': 'sophie.l@email.fr', 'telephone': '06 33 44 55 66', 'nombreCommandes': 15, 'totalDepense': 680.0, 'dernièreCommande': DateTime.now().subtract(const Duration(minutes: 3)).toIso8601String()},
    {'id': '5', 'nom': 'Nicolas Blanc', 'email': 'n.blanc@email.fr', 'telephone': '06 12 34 56 99', 'nombreCommandes': 3, 'totalDepense': 144.0, 'dernièreCommande': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String()},
  ];

  // --- AIDE ALIMENTAIRE / DONATIONS ---
  static List<Map<String, dynamic>> get menusSolidairesJson => [
    {
      'id': 'ms1', '@id': '/api/menus-solidaire-restaurant/ms1',
      'nom': 'Menu Solidaire du Midi',
      'prixOriginal': 23.0, 'prixSolidaire': 5.0,
      'quantite': 10, 'statut': 'En ligne',
      'regimesAlimentaires': ['vegetarien', 'sans_gluten'],
    },
    {
      'id': 'ms2', '@id': '/api/menus-solidaire-restaurant/ms2',
      'nom': 'Plat du Jour Solidaire',
      'prixOriginal': 16.0, 'prixSolidaire': 3.0,
      'quantite': 15, 'statut': 'En ligne',
      'regimesAlimentaires': ['halal'],
    },
    {
      'id': 'ms3', '@id': '/api/menus-solidaire-restaurant/ms3',
      'nom': 'Repas Complet Solidaire',
      'prixOriginal': 35.0, 'prixSolidaire': 8.0,
      'quantite': 5, 'statut': 'Hors ligne',
      'regimesAlimentaires': [],
    },
  ];

  static List<Map<String, dynamic>> get paniersSolidairesJson => [
    {
      'id': 'pi1', '@id': '/api/paniers-invendus/pi1',
      'nom': 'Panier Anti-Gaspi du Soir',
      'prix': 6.50, 'quantite': 8, 'statut': 'En ligne',
      'description': 'Assortiment de plats du jour restants, entrée + plat + dessert',
      'heureDebutRetrait': '21:00', 'heureFinRetrait': '22:00',
      'regimesAlimentaires': ['vegetarien'],
    },
    {
      'id': 'pi2', '@id': '/api/paniers-invendus/pi2',
      'nom': 'Panier Pâtisseries',
      'prix': 4.00, 'quantite': 5, 'statut': 'En ligne',
      'description': 'Viennoiseries et desserts du jour à prix réduit',
      'heureDebutRetrait': '17:00', 'heureFinRetrait': '18:30',
      'regimesAlimentaires': [],
    },
    {
      'id': 'pi3', '@id': '/api/paniers-invendus/pi3',
      'nom': 'Panier Fruits & Légumes',
      'prix': 3.50, 'quantite': 0, 'statut': 'Expiré',
      'description': 'Fruits et légumes frais en surplus de la semaine',
      'heureDebutRetrait': '14:00', 'heureFinRetrait': '16:00',
      'regimesAlimentaires': ['vegan', 'sans_gluten'],
    },
  ];

  static List<Map<String, dynamic>> get donsJson => [
    {'id': 'd1', 'prenomClient': 'Pierre D.', 'montant': 5.0, 'commandeRef': 'GE-LIV-2026-0147', 'date': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String()},
    {'id': 'd2', 'prenomClient': 'Camille R.', 'montant': 3.0, 'commandeRef': 'GE-LIV-2026-0146', 'date': DateTime.now().subtract(const Duration(hours: 5)).toIso8601String()},
    {'id': 'd3', 'prenomClient': 'Sophie L.', 'montant': 10.0, 'commandeRef': 'GE-EMP-2026-0089', 'date': DateTime.now().subtract(const Duration(days: 1)).toIso8601String()},
    {'id': 'd4', 'prenomClient': 'Nicolas B.', 'montant': 2.0, 'commandeRef': 'GE-LIV-2026-0143', 'date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String()},
    {'id': 'd5', 'prenomClient': 'Famille Bonnet', 'montant': 8.0, 'commandeRef': 'GE-RES-2026-0065', 'date': DateTime.now().subtract(const Duration(days: 3)).toIso8601String()},
  ];

  static Map<String, dynamic> get impactSocialJson => {
    'beneficiaires': 87,
    'totalBeneficiaires': 87,
    'paniersDistribues': 234,
    'totalPaniers': 234,
    'commandesActives': 12,
    'enCours': 12,
    'montantCagnotte': 1456.50,
    'cagnotte': 1456.50,
    'totalDons': 1456.50,
    'repasOfferts': 42,
    'associationsAidees': 3,
    'platsSuspendus': 18,
    'commandesSolidaires': 56,
    'restaurantsPartenaires': 12,
  };

  static List<Map<String, dynamic>> get cagnotteRestaurantsJson => [
    {
      'id': 'cag1', '@id': '/api/cagnotte-restaurants/cag1',
      'restaurant': '/api/details-restaurants/$restaurantId',
      'montant': 1456.50, 'total': 1456.50, 'solde': 1456.50,
      'nom': restaurantName,
    },
  ];

  static Map<String, dynamic> get cagnotteDetailJson => {
    'id': 'cag1',
    'montant': 1456.50,
    'beneficiaires': 87,
    'repasDistribues': 234,
    'repasEnCours': 12,
  };

  static List<Map<String, dynamic>> get associationPartenairesJson => [
    {'id': 'a1', 'nom': 'Les Restos du Cœur', 'description': 'Distribution de repas gratuits aux personnes en difficulté. Partenaire depuis 2023.', 'logo': '', 'siteWeb': 'https://www.restosducoeur.org', 'type': 'alimentaire'},
    {'id': 'a2', 'nom': 'Secours Populaire', 'description': 'Aide alimentaire et accompagnement social pour les familles précaires.', 'logo': '', 'siteWeb': 'https://www.secourspopulaire.fr', 'type': 'alimentaire'},
    {'id': 'a3', 'nom': 'Action contre la Faim', 'description': 'Lutte contre la faim et la malnutrition, partenaire solidaire local.', 'logo': '', 'siteWeb': 'https://www.actioncontrelafaim.org', 'type': 'humanitaire'},
  ];

  static List<Map<String, dynamic>> get associationTakeEatsJson => [
    {'id': 'ate1', 'nom': 'TakeEat Paris 8ème', 'description': 'Redistribution locale de repas invendus dans le 8ème arrondissement.'},
    {'id': 'ate2', 'nom': 'TakeEat Solidaire IDF', 'description': 'Réseau solidaire Île-de-France, collecte et redistribution quotidienne.'},
  ];

  static List<Map<String, dynamic>> get infosChiffresClesJson => [
    {'chiffre': '1 456 €', 'description': 'Cagnotte solidaire totale collectée'},
    {'chiffre': '234', 'description': 'Paniers distribués depuis le lancement'},
    {'chiffre': '87', 'description': 'Bénéficiaires aidés ce trimestre'},
    {'chiffre': '3', 'description': 'Associations partenaires actives'},
  ];

  static List<Map<String, dynamic>> get infosStatsJson => [
    {'valeur': '42', 'label': 'Repas offerts ce mois'},
    {'valeur': '3', 'label': 'Associations aidées'},
    {'valeur': '87', 'label': 'Bénéficiaires aidés'},
  ];

  // --- SUPPORT TICKETS ---
  static List<Map<String, dynamic>> get supportTicketsJson => [
    {'id': '1', 'objet': 'Problème imprimante', 'categorie': 'technique', 'statut': 'en_cours', 'date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(), 'message': 'L\'imprimante ticket ne fonctionne plus depuis ce matin.'},
  ];
}
