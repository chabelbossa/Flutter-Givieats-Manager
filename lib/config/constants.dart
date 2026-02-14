class ApiConstants {
  static const String baseUrl = 'https://demo.admin.giveats.fr/api';
  static const String mercureUrl = 'https://demo.admin.giveats.fr/.well-known/mercure';

  static const String loginEndpoint = '/auth';
  static const String tokenRefreshEndpoint = '/token/refresh';
  static const String registerEndpoint = '/register';
  static const String registerWithOtpEndpoint = '/register-with-otp';
  static const String verifyOtpEndpoint = '/verify-otp';
  static const String resendOtpEndpoint = '/resend-otp';
  static const String forgotPasswordEndpoint = '/forgot-password/';
  static const String resetPasswordEndpoint = '/reset-password/api';
  static const String meEndpoint = '/me';
  static const String demoRequestEndpoint = '/demande-demo-giveats/new';

  static const String listingRestaurants = '/listing-restaurants';
  static String restaurantDetails(String id) => '/details-restaurants/$id';
  static const String restaurantNew = '/restaurant/new';
  static const String restaurantOnboarding = '/restaurant/onboarding';

  static String restaurantEstablishment(String id) => '/menu-restaurant-establishment/$id';
  static String restaurantTimetable(String id) => '/menu-restaurant-timetable/$id';
  static String restaurantOrders(String id) => '/menu-restaurant-orders/$id';
  static String restaurantInformations(String id) => '/menu-restaurant-informations/$id';
  static String restaurantTeam(String id) => '/menu-restaurant-team/$id';
  static String restaurantFeedback(String id) => '/menu-restaurant-feedback/$id';
  static String restaurantPayment(String id) => '/menu-restaurant-payment/$id';
  static String restaurantInvoice(String id) => '/menu-restaurant-invoice/$id';
  static String restaurantSepaMandate(String id) => '/details-restaurants/$id/sepa-mandate';
  static String restaurantSepaCreate(String id) => '/details-restaurants/$id/sepa-mandate/create';
  static String restaurantFidelityProgram(String id) => '/menu-restaurant-fidelity-program/$id';
  static String restaurantFidelityToggle(String id) => '/menu-restaurant-fidelity-program/$id/toogle';

  static String dashboardStats(String restaurantId) => '/dashboard/$restaurantId/stats';

  static String restaurantCommandes(String restaurantId) => '/details-restaurants/$restaurantId/commandes';
  static String restaurantCommandeDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/commandes-clients/$id';
  static String commandesRecues(String restaurantId) => '/restaurants/$restaurantId/commandes-recues';
  static const String commandeStatus = '/commande-status';
  static const String commandeNew = '/commandes-clients/new';
  static String commandeDetail(String id) => '/commandes-clients/$id';
  static String commandeAccepter(String id) => '/restaurants/commandes/$id/accepter';
  static String commandeRefuser(String id) => '/restaurants/commandes/$id/refuser';
  static String commandeDemarrerPreparation(String id) => '/restaurants/commandes/$id/demarrer-preparation';
  static String commandeMarquerPrete(String id) => '/restaurants/commandes/$id/marquer-prete';
  static String commandeDemarrerLivraison(String id) => '/restaurants/commandes/$id/demarrer-livraison';
  static String commandeMarquerLivree(String id) => '/restaurants/commandes/$id/marquer-livree';
  static String commandeMarquerConsommee(String id) => '/restaurants/commandes/$id/marquer-consommee';
  static String commandeStartService(String id) => '/commandes-clients/$id/start-service';
  static String commandeEndOrExtendService(String id) => '/commandes-clients/$id/end-or-extend-service';
  static String commandePreparer(String id) => '/commandes-clients/$id/preparer';
  static String commandeUpdatePatch(String id) => '/commandes-clients/$id/update-patch';
  static String commandeAnnuler(String id) => '/clients/commandes/$id/annuler';

  static const String commandeGroupeeNew = '/commandes-groupees/new';
  static String commandeGroupeePaiement(String id) => '/commandes-groupees/$id/passer-au-paiement';
  static String commandeGroupeeRepondre(String id) => '/commandes-groupees/$id/repondre-invitation';

  static String restaurantMenus(String restaurantId) => '/details-restaurants/$restaurantId/menus-restaurant';
  static String restaurantMenuDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/menus-restaurant/$id';
  static String restaurantMenuElements(String restaurantId) => '/details-restaurants/$restaurantId/menus-restaurant-element';
  static String restaurantMenuElementDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/menus-restaurant-element/$id';
  static String restaurantCategories(String restaurantId) => '/details-restaurants/$restaurantId/categories-menus-restaurant';
  static String restaurantCategoryDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/categories-menus-restaurant/$id';
  static const String menuNew = '/menus-restaurant/new';
  static String menuUpdatePatch(String id) => '/menus-restaurant/$id/update-patch';
  static String menuUpdatePut(String id) => '/menus-restaurant/$id/update-put';
  static String menuDelete(String id) => '/menus-restaurant/$id/delete';
  static String menuSetOnOrOff(String id) => '/menu-restaurant/$id/setOnOrOff';
  static const String menuElementNew = '/menus-restaurant-element/new';
  static String menuElementUpdatePatch(String id) => '/menus-restaurant-element/$id/update-patch';
  static String menuElementUpdateFiles(String id) => '/menus-restaurant-element/$id/update-files';
  static String menuElementSetOnOrOff(String id) => '/menu-restaurant-element/$id/setOnOrOff';
  static String menuElementExtras(String platId) => '/menus-restaurant-element/$platId/extras';
  static const String categoryNew = '/categories-menus-restaurant/new';
  static String categoryUpdatePatch(String id) => '/categories-menus-restaurant/$id/update-patch';
  static String categoryUpdatePut(String id) => '/categories-menus-restaurant/$id/update-put';
  static String categoryDelete(String id) => '/categories-menus-restaurant/$id/delete';

  static String restaurantExtras(String restaurantId) => '/details-restaurants/$restaurantId/extras-supplement';
  static String restaurantExtraDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/extras-supplement/$id';
  static String restaurantGroupeExtras(String restaurantId) => '/details-restaurants/$restaurantId/groupe-extra-supplement';
  static String restaurantGroupeExtraDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/groupe-extra-supplement/$id';
  static const String extraNew = '/extras-supplement/new';
  static String extraUpdatePatch(String id) => '/extras-supplement/$id/update-patch';
  static String extraUpdateFiles(String id) => '/extras-supplement/$id/update-files';
  static String extraDelete(String id) => '/extras-supplement/$id/delete';
  static String extraSetOnOrOff(String id) => '/extras-supplement/$id/setOnOrOff';
  static const String groupeExtraNew = '/groupe-extra-supplement/new';
  static String groupeExtraUpdatePatch(String id) => '/groupe-extra-supplement/$id/update-patch';
  static String groupeExtraDelete(String id) => '/groupe-extra-supplement/$id/delete';

  static String restaurantSalles(String restaurantId) => '/details-restaurants/$restaurantId/salles';
  static String restaurantSalleDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/salles/$id';
  static const String salleNew = '/salles-restaurant/new';
  static String salleUpdatePatch(String id) => '/salles-restaurant/$id/update-patch';
  static String salleUpdateFile(String id) => '/salles-restaurant/$id/update-file';
  static String salleDelete(String id) => '/salles-restaurant/$id/delete';
  static String salleDecorations(String salleId) => '/salles-restaurants/$salleId/decorations';
  static String salleTables(String salleId) => '/salles-restaurants/$salleId/tables';
  static String salleTableDetail(String salleId, String id) => '/salles-restaurants/$salleId/tables/$id';

  static String restaurantChartePlanTables(String restaurantId) => '/details-restaurants/$restaurantId/charte-plan-tables';
  static const String chartePlanTableNew = '/charte-graphique-plan-table/new';
  static String chartePlanTableUpdate(String id) => '/charte-graphique-plan-table/$id/update';
  static const String tableNew = '/tables-restaurant/new';
  static String tableUpdate(String id) => '/tables-restaurant/$id/update';
  static String tableDelete(String id) => '/tables-restaurant/$id/delete';
  static const String configTableNew = '/config-tables-restaurant/new';
  static String configTableUpdate(String id) => '/config-tables-restaurant/$id/update';
  static const String decorationNew = '/decoration-salles-restaurant/new';
  static String decorationUpdate(String id) => '/decoration-salles-restaurant/$id/update';
  static String decorationDelete(String id) => '/decoration-salles-restaurant/$id/delete';

  static String restaurantPersonnels(String restaurantId) => '/details-restaurants/$restaurantId/personnels';
  static String restaurantPersonnelsOnline(String restaurantId) => '/details-restaurants/$restaurantId/personnels-online';
  static String restaurantPersonnelDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/personnels/$id';
  static String restaurantRoles(String restaurantId) => '/details-restaurants/$restaurantId/roles';
  static String restaurantRoleDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/roles/$id';
  static const String personnelNew = '/personnel-restaurant/new';
  static String personnelUpdate(String id) => '/personnel-restaurant/$id/update';
  static String personnelUpdatePhoto(String id) => '/personnel-restaurant/$id/update-file';
  static String personnelDelete(String id) => '/personnel-restaurant/$id/delete';
  static String personnelPublish(String id) => '/personnel-restaurant/$id/publish';
  static const String roleNew = '/roles/new';
  static String roleUpdate(String id) => '/roles/$id/update';

  static String restaurantClients(String restaurantId) => '/details-restaurants/$restaurantId/clients';
  static String restaurantClientDetail(String restaurantId, String clientId) => '/details-restaurants/$restaurantId/clients/$clientId';
  static String restaurantClientCommandes(String restaurantId, String clientId) => '/details-restaurants/$restaurantId/clients/$clientId/commandes';
  static String restaurantClientNotes(String restaurantId, String clientId) => '/details-restaurants/$restaurantId/clients/$clientId/notes';
  static String restaurantClientsExport(String restaurantId) => '/details-restaurants/$restaurantId/clients/export';

  static String restaurantPromotions(String restaurantId) => '/details-restaurants/$restaurantId/offre-promotionnelle-restaurant';
  static String restaurantPromotionDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/offre-promotionnelle-restaurant/$id';
  static const String promotionNew = '/offre-promotionnelle-restaurant/new';
  static String promotionUpdatePatch(String id) => '/offre-promotionnelle-restaurant/$id/update-patch';
  static String promotionDelete(String id) => '/offre-promotionnelle-restaurant/$id/delete';
  static String promotionSetOnOrOff(String id) => '/offre-promotionnelle-restaurant/$id/setOnOrOff';

  static String restaurantDons(String restaurantId) => '/details-restaurants/$restaurantId/dons';
  static String restaurantCommentaires(String restaurantId) => '/details-restaurants/$restaurantId/commentaires';
  static String restaurantCommentairesStats(String restaurantId) => '/details-restaurants/$restaurantId/commentaires-stats';
  static String restaurantCommentaireDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/commentaires/$id';

  static String restaurantTags(String restaurantId) => '/details-restaurants/$restaurantId/tags';
  static String restaurantQuestions(String restaurantId) => '/details-restaurants/$restaurantId/questions';

  static const String reservationNew = '/reservations-clients/creer-sans-plats';
  static const String reservationAvecPlats = '/reservations-avec-plats/creer';
  static const String reservationPresentielle = '/reservations-presentielles/creer';
  static String reservationAjouterPlats(String id) => '/reservations-clients/$id/ajouter-plats';
  static String reservationDupliquer(String id, String commandeId) => '/reservations-clients/$id/dupliquer-commande/$commandeId';

  static String restaurantMenusSolidaires(String restaurantId) => '/details-restaurants/$restaurantId/menus-solidaire-restaurant';
  static String restaurantMenuSolidaireDetail(String restaurantId, String id) => '/details-restaurants/$restaurantId/menus-solidaire-restaurant/$id';
  static String restaurantPaniersSolidaires(String restaurantId) => '/details-restaurants/$restaurantId/paniers-solidaires';
  static String restaurantPaniersInvendus(String restaurantId, String id) => '/details-restaurants/$restaurantId/paniers-invendus/$id';
  static const String menuSolidaireNew = '/menus-solidaire-restaurant/new';
  static const String paniersInvendusNew = '/paniers-invendus/new';
  static String paniersInvendusUpdatePatch(String id) => '/paniers-invendus/$id/update-patch';
  static String paniersInvendusUpdateFiles(String id) => '/paniers-invendus/$id/update-files';
  static String paniersInvendusDelete(String id) => '/paniers-invendus/$id/delete';
  static String paniersInvendusSetOnOrOff(String id) => '/paniers-invendus/$id/setOnOrOff';

  static const String faqRestaurants = '/faq-restaurants';
  static const String faqRestaurantsNew = '/faq-restaurants/new';
  static String faqRestaurantDetail(String id) => '/faq-restaurants/$id';
  static const String faqClients = '/faq-clients';

  static const String associationPartenaires = '/association-partenaires';
  static String associationPartenaireDetail(String id) => '/association-partenaires/$id';
  static const String associationTakeEats = '/association-take_eats';
  static String associationTakeEatDetail(String id) => '/association-take_eats/$id';
  static const String cagnotteRestaurants = '/cagnotte-restaurants';
  static String cagnotteRestaurantDetail(String id) => '/cagnotte-restaurants/$id';
  static const String infosChiffresCles = '/infos-chiffres-cles';
  static const String infosStats = '/infos-stats';
  static const String impactSocial = '/impact-social';

  static const String allergenes = '/allergeme-plats';
  static const String typePlats = '/type-plats';
  static const String typeRestaurants = '/type-restaurants';
  static const String typeSalles = '/type-salles';
  static const String pays = '/pays';
  static const String feedbacksRandomDaily = '/feedbacks/random-daily';
  static const String commentairesRandomDaily = '/commentaires/random-daily';

  static String qrCodeGenerer = '/qrcodes/generer';
  static String qrCodeScan = '/qrcodes/scan';
  static const String livraisonCommandes = '/livraison-commandes';
  static const String livraisonCommandeNew = '/livraison-commandes';
  static String livraisonCommandeDetail(String id) => '/livraison-commandes/$id';
  static const String prestatairesLivraison = '/prestataire%20livraison%20commandes';
  static const String fraisLivraisons = '/frais-livraisons';

  static const String supportTicketNew = '/demande-support/new';
  static String supportTickets(String restaurantId) => '/details-restaurants/$restaurantId/demande-supports';
  static String supportTicketDetail(String id) => '/demande-supports/$id';

  static String tableDisponibiliteDate(String restaurantId) => '/restaurants/$restaurantId/table-disponibilite-date';
  static String tableDisponibiliteConvives(String restaurantId) => '/restaurants/$restaurantId/table-disponibilite-convives';

  static String userDetails(String id) => '/details-utilisateurs/$id';
  static String userUpdate(String id) => '/users/$id';

  static const Duration tokenRefreshThreshold = Duration(minutes: 5);
  static const Duration apiTimeout = Duration(seconds: 15);
  static const Duration sseReconnectDelay = Duration(seconds: 3);
}

class StorageKeys {
  static const String authToken = 'giveats_auth';
  static const String refreshToken = 'giveats_refresh_token';
  static const String onboarded = 'giveats_onboarded';
  static const String userId = 'giveats_user_id';
  static const String restaurantId = 'giveats_restaurant_id';
  static const String locale = 'giveats_locale';
}

class OrderTypes {
  static const String livraison = 'livraison';
  static const String aEmporter = 'a_emporter';
  static const String reservation = 'reservation';
  static const String surPlace = 'sur_place';
}

class LegalEndpoints {
  static const String cgv = '/pages-legales/cgv';
  static const String mentionsLegales = '/pages-legales/mentions-legales';
  static const String politiqueConfidentialite = '/pages-legales/politique-confidentialite';
}

class OrderStatuses {
  static const String aVenir = 'a_venir';
  static const String aTraiterMaintenant = 'a_traiter_maintenant';
  static const String enCoursDeService = 'en_cours_de_service';
  static const String livrees = 'livrees';
}

class ServiceStatuses {
  static const String enCuisine = 'en_cuisine';
  static const String enPreparation = 'en_preparation';
  static const String attenteLivreur = 'attente_livreur';
  static const String pretARecuperer = 'pret_a_recuperer';
  static const String enLivraison = 'en_livraison';
  static const String serviceDemarre = 'service_demarre';
  static const String cloture = 'cloture';
}
