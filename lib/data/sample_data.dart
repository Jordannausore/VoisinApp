import '../models/models.dart';

final List<String> quartiers = [
  'Cocody-Riviera', 'Marcory', 'Yopougon Centre',
  'Plateau', 'Adjamé', 'Treichville', 'Koumassi',
  'Abobo', 'Bingerville', 'Anyama',
];

final List<Alerte> sampleAlertes = [
  Alerte(id: 'a1', title: 'Coupure d\'eau demain', description: 'Zone C de 06h à 14h — faites vos réserves d\'eau.', type: AlertType.urgent, zone: 'Zone C', createdAt: DateTime.now().subtract(const Duration(minutes: 30))),
  Alerte(id: 'a2', title: 'Réunion riverains vendredi', description: 'Salle communautaire à 18h. Ordre du jour : sécurité et voirie.', type: AlertType.info, zone: 'Tout le quartier', createdAt: DateTime.now().subtract(const Duration(hours: 3))),
  Alerte(id: 'a3', title: 'Collecte déchets samedi', description: 'Sortez vos poubelles avant 8h. Zones A, B et C concernées.', type: AlertType.eco, zone: 'Zones A, B, C', createdAt: DateTime.now().subtract(const Duration(hours: 5))),
  Alerte(id: 'a4', title: 'Tournoi de foot dimanche', description: 'Terrain Riviera 3, 15h. Inscription auprès du chef de quartier.', type: AlertType.evenement, zone: 'Riviera 3', createdAt: DateTime.now().subtract(const Duration(days: 1))),
  Alerte(id: 'a5', title: 'Panne électrique résolue', description: 'L\'alimentation en courant est rétablie dans la Zone A.', type: AlertType.info, zone: 'Zone A', createdAt: DateTime.now().subtract(const Duration(days: 1)), isRead: true),
];

final List<Signalement> sampleSignalements = [
  Signalement(id: 's1', userId: 'u1', userName: 'Kouassi A.', title: 'Nid-de-poule rue 12', description: 'Grand trou dangereux devant la boulangerie, risque pour les motos.', type: SignalType.voirie, status: SignalStatus.enAttente, zone: 'Zone B', confirmations: 5, createdAt: DateTime.now().subtract(const Duration(hours: 2))),
  Signalement(id: 's2', userId: 'u2', userName: 'Ama K.', title: 'Lampadaire éteint', description: 'Le lampadaire au carrefour principal est éteint depuis 3 jours.', type: SignalType.eclairage, status: SignalStatus.enCours, zone: 'Zone A', confirmations: 3, createdAt: DateTime.now().subtract(const Duration(days: 1))),
  Signalement(id: 's3', userId: 'u3', userName: 'Drissa T.', title: 'Dépôt sauvage', description: 'Des ordures ont été déposées derrière l\'école.', type: SignalType.proprete, status: SignalStatus.resolu, zone: 'Zone C', confirmations: 8, createdAt: DateTime.now().subtract(const Duration(days: 3))),
  Signalement(id: 's4', userId: 'u1', userName: 'Kouassi A.', title: 'Robinet cassé fontaine', description: 'La fontaine publique perd de l\'eau en permanence.', type: SignalType.voirie, status: SignalStatus.enAttente, zone: 'Zone A', confirmations: 2, createdAt: DateTime.now().subtract(const Duration(hours: 5))),
];

final List<Commerce> sampleCommerces = [
  Commerce(id: 'c1', name: 'Épicerie Adjoua', description: 'Produits frais, conserves, boissons.', categorie: CommerceCategorie.alimentation, adresse: 'Rue 12, Zone B', phone: '+225 07 11 22 33', horaires: 'Lun–Sam 07h–21h', rating: 4.2, nbAvis: 24, distanceM: 120),
  Commerce(id: 'c2', name: 'Pharmacie du Centre', description: 'Médicaments, parapharmacie, conseils santé.', categorie: CommerceCategorie.sante, adresse: 'Avenue principale', phone: '+225 07 44 55 66', horaires: 'Lun–Sam 08h–20h / Dim 09h–13h', rating: 4.8, nbAvis: 51, distanceM: 250),
  Commerce(id: 'c3', name: 'Maquis Chez Bah', description: 'Cuisine ivoirienne, attiéké, alloco, grillades.', categorie: CommerceCategorie.restaurant, rating: 4.3, nbAvis: 38, distanceM: 400, adresse: 'Zone A, face à l\'église', phone: '+225 05 77 88 99', horaires: 'Tous les jours 11h–23h'),
  Commerce(id: 'c4', name: 'Salon Beauté Grâce', description: 'Coiffure, manucure, tresses africaines.', categorie: CommerceCategorie.service, rating: 4.0, nbAvis: 17, distanceM: 180, adresse: 'Rue 8, Zone C', phone: '+225 07 33 44 55', horaires: 'Mar–Sam 09h–19h'),
  Commerce(id: 'c5', name: 'Boulangerie Soleil', description: 'Pain frais, pâtisseries, sandwichs.', categorie: CommerceCategorie.alimentation, rating: 4.5, nbAvis: 42, distanceM: 90, adresse: 'Carrefour central', phone: '+225 05 22 33 44', horaires: 'Tous les jours 06h–20h'),
  Commerce(id: 'c6', name: 'Clinique Sainte Marie', description: 'Consultations générales, pédiatrie, maternité.', categorie: CommerceCategorie.sante, rating: 4.6, nbAvis: 63, distanceM: 600, adresse: 'Boulevard principal', phone: '+225 27 11 22 33', horaires: 'Lun–Ven 08h–17h'),
];

final List<Evenement> sampleEvenements = [
  Evenement(id: 'e1', title: 'Nettoyage collectif', description: 'Grand nettoyage du parc central et des rues principales. Matériel fourni.', categorie: EvenementCategorie.eco, dateDebut: DateTime.now().add(const Duration(days: 2, hours: 8)), lieu: 'Parc central', organisateur: 'Association Voisins Verts', participants: 12),
  Evenement(id: 'e2', title: 'Réunion riverains', description: 'Discussion sur la sécurité, les travaux et les projets de quartier.', categorie: EvenementCategorie.reunion, dateDebut: DateTime.now().add(const Duration(days: 4, hours: 18)), lieu: 'Salle communautaire', organisateur: 'Chef de quartier', participants: 34),
  Evenement(id: 'e3', title: 'Tournoi de football', description: 'Tournoi inter-quartiers. 8 équipes participantes. Prix à gagner !', categorie: EvenementCategorie.sport, dateDebut: DateTime.now().add(const Duration(days: 5, hours: 15)), lieu: 'Terrain Riviera 3', organisateur: 'Club Sportif Riviera', participants: 87),
  Evenement(id: 'e4', title: 'Marché bio local', description: 'Producteurs locaux : légumes, fruits, épices, artisanat.', categorie: EvenementCategorie.marche, dateDebut: DateTime.now().add(const Duration(days: 5, hours: 7)), dateFin: DateTime.now().add(const Duration(days: 5, hours: 13)), lieu: 'Place principale', organisateur: 'Coopérative Agricole', participants: 25),
  Evenement(id: 'e5', title: 'Plantation d\'arbres', description: 'Rejoignez-nous pour planter 50 arbres dans le quartier.', categorie: EvenementCategorie.eco, dateDebut: DateTime.now().add(const Duration(days: 7, hours: 9)), lieu: 'Parc central', organisateur: 'Association Voisins Verts', participants: 18),
];

final List<ForumPost> sampleForumPosts = [
  ForumPost(id: 'f1', userId: 'u2', userName: 'Kofi A.', title: 'Quelqu\'un vend un vélo ?', content: 'Bonjour voisins, je recherche un vélo d\'occasion pour mon fils. Budget 15 000 FCFA. Merci !', categorie: 'Entraide', likes: 3, createdAt: DateTime.now().subtract(const Duration(hours: 2)), replies: [
    ForumReply(id: 'r1', userId: 'u4', userName: 'Sali B.', content: 'J\'ai un vélo à vendre, contactez moi au 07 xx xx xx', createdAt: DateTime.now().subtract(const Duration(hours: 1))),
    ForumReply(id: 'r2', userId: 'u5', userName: 'Mawa D.', content: 'Regardez aussi à la ferraille au marché Adjamé !', createdAt: DateTime.now().subtract(const Duration(minutes: 30))),
  ]),
  ForumPost(id: 'f2', userId: 'u3', userName: 'Marie B.', title: 'Bon électricien à recommander ?', content: 'Cherche un électricien sérieux pour refaire l\'installation de ma maison. Des recommandations ?', categorie: 'Services', likes: 7, createdAt: DateTime.now().subtract(const Duration(hours: 8)), replies: [
    ForumReply(id: 'r3', userId: 'u6', userName: 'Amara K.', content: 'Monsieur Coulibaly, il est très sérieux. Je vous donne son numéro en MP.', createdAt: DateTime.now().subtract(const Duration(hours: 6))),
  ]),
  ForumPost(id: 'f3', userId: 'u7', userName: 'Drissa T.', title: 'Bruit nocturne — que faire ?', content: 'Mes voisins font du bruit tous les soirs après 23h. Quelle est la procédure pour signaler ?', categorie: 'Général', likes: 12, createdAt: DateTime.now().subtract(const Duration(days: 1)), replies: []),
  ForumPost(id: 'f4', userId: 'u8', userName: 'Fatou N.', title: 'Cours de cuisine africaine', content: 'Je propose des cours de cuisine chaque samedi matin. Attiéké, placali, kedjenou... Intéressés ?', categorie: 'Culture', likes: 15, createdAt: DateTime.now().subtract(const Duration(days: 2)), replies: []),
];

final List<ChatMessage> sampleChatMessages = [
  ChatMessage(id: 'm1', userId: 'chef', userName: 'Chef de quartier', content: 'Bonjour à tous ! La réunion est confirmée vendredi soir à 18h.', createdAt: DateTime.now().subtract(const Duration(hours: 3)), isMe: false),
  ChatMessage(id: 'm2', userId: 'u2', userName: 'Ama K.', content: 'Merci pour l\'info ! Je serai là 👍', createdAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)), isMe: false),
  ChatMessage(id: 'm3', userId: 'me', userName: 'Vous', content: 'Bonne initiative ! Quel est l\'ordre du jour ?', createdAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 30)), isMe: true),
  ChatMessage(id: 'm4', userId: 'chef', userName: 'Chef de quartier', content: 'Sécurité, voirie et le projet de jardin communautaire.', createdAt: DateTime.now().subtract(const Duration(hours: 2)), isMe: false),
  ChatMessage(id: 'm5', userId: 'u3', userName: 'Kofi A.', content: 'Quelqu\'un peut apporter des chaises supplémentaires ?', createdAt: DateTime.now().subtract(const Duration(hours: 1)), isMe: false),
];

final List<AppNotification> sampleNotifications = [
  AppNotification(id: 'n1', title: 'Coupure d\'eau demain', body: 'Zone C de 06h à 14h — faites vos réserves d\'eau', type: NotifType.alerte, createdAt: DateTime.now().subtract(const Duration(minutes: 30))),
  AppNotification(id: 'n2', title: 'Signalement résolu !', body: 'Nid-de-poule rue 12 — pris en charge par la mairie', type: NotifType.signalement, createdAt: DateTime.now().subtract(const Duration(hours: 2))),
  AppNotification(id: 'n3', title: 'Nouvelle réponse', body: 'Kofi A. a répondu à votre post dans le Forum', type: NotifType.forum, createdAt: DateTime.now().subtract(const Duration(hours: 3))),
  AppNotification(id: 'n4', title: 'Événement demain', body: 'Nettoyage collectif — Parc central à 08h00', type: NotifType.evenement, isRead: true, createdAt: DateTime.now().subtract(const Duration(days: 1))),
  AppNotification(id: 'n5', title: 'Collecte déchets samedi', body: 'Inscrivez-vous avant vendredi midi', type: NotifType.eco, isRead: true, createdAt: DateTime.now().subtract(const Duration(days: 1))),
];
