// ─── User ───────────────────────────────────────────────────────────────────
class UserModel {
  final String id;
  String name;
  String email;
  String phone;
  String quartier;
  String? avatarPath;
  int points;
  int signalements;
  int messages;
  int evenements;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.quartier,
    this.avatarPath,
    this.points = 0,
    this.signalements = 0,
    this.messages = 0,
    this.evenements = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'email': email, 'phone': phone,
    'quartier': quartier, 'avatarPath': avatarPath,
    'points': points, 'signalements': signalements,
    'messages': messages, 'evenements': evenements,
    'createdAt': createdAt.toIso8601String(),
  };

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
    id: m['id'], name: m['name'], email: m['email'],
    phone: m['phone'], quartier: m['quartier'],
    avatarPath: m['avatarPath'], points: m['points'] ?? 0,
    signalements: m['signalements'] ?? 0, messages: m['messages'] ?? 0,
    evenements: m['evenements'] ?? 0,
    createdAt: DateTime.parse(m['createdAt']),
  );
}

// ─── Signalement ─────────────────────────────────────────────────────────────
enum SignalStatus { enAttente, enCours, resolu }
enum SignalType { voirie, eclairage, proprete, securite, autre }

class Signalement {
  final String id;
  final String userId;
  final String userName;
  final String title;
  final String description;
  final SignalType type;
  SignalStatus status;
  final String? imagePath;
  final String zone;
  int confirmations;
  final DateTime createdAt;

  Signalement({
    required this.id, required this.userId, required this.userName,
    required this.title, required this.description, required this.type,
    this.status = SignalStatus.enAttente, this.imagePath,
    required this.zone, this.confirmations = 0, required this.createdAt,
  });

  String get typeLabel {
    switch (type) {
      case SignalType.voirie: return 'Voirie';
      case SignalType.eclairage: return 'Éclairage';
      case SignalType.proprete: return 'Propreté';
      case SignalType.securite: return 'Sécurité';
      case SignalType.autre: return 'Autre';
    }
  }

  String get statusLabel {
    switch (status) {
      case SignalStatus.enAttente: return 'En attente';
      case SignalStatus.enCours: return 'En cours';
      case SignalStatus.resolu: return 'Résolu';
    }
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'userId': userId, 'userName': userName,
    'title': title, 'description': description,
    'type': type.index, 'status': status.index,
    'imagePath': imagePath, 'zone': zone,
    'confirmations': confirmations,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Signalement.fromMap(Map<String, dynamic> m) => Signalement(
    id: m['id'], userId: m['userId'], userName: m['userName'],
    title: m['title'], description: m['description'],
    type: SignalType.values[m['type']],
    status: SignalStatus.values[m['status']],
    imagePath: m['imagePath'], zone: m['zone'],
    confirmations: m['confirmations'] ?? 0,
    createdAt: DateTime.parse(m['createdAt']),
  );
}

// ─── Alert / Annonce ─────────────────────────────────────────────────────────
enum AlertType { urgent, info, eco, evenement }

class Alerte {
  final String id;
  final String title;
  final String description;
  final AlertType type;
  final String zone;
  final DateTime createdAt;
  final DateTime? expiresAt;
  bool isRead;

  Alerte({
    required this.id, required this.title, required this.description,
    required this.type, required this.zone, required this.createdAt,
    this.expiresAt, this.isRead = false,
  });

  String get typeLabel {
    switch (type) {
      case AlertType.urgent: return 'Urgent';
      case AlertType.info: return 'Info';
      case AlertType.eco: return 'Éco';
      case AlertType.evenement: return 'Événement';
    }
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'title': title, 'description': description,
    'type': type.index, 'zone': zone,
    'createdAt': createdAt.toIso8601String(),
    'expiresAt': expiresAt?.toIso8601String(),
    'isRead': isRead ? 1 : 0,
  };

  factory Alerte.fromMap(Map<String, dynamic> m) => Alerte(
    id: m['id'], title: m['title'], description: m['description'],
    type: AlertType.values[m['type']], zone: m['zone'],
    createdAt: DateTime.parse(m['createdAt']),
    expiresAt: m['expiresAt'] != null ? DateTime.parse(m['expiresAt']) : null,
    isRead: m['isRead'] == 1,
  );
}

// ─── Commerce ────────────────────────────────────────────────────────────────
enum CommerceCategorie { alimentation, sante, restaurant, service, autre }

class Commerce {
  final String id;
  final String name;
  final String description;
  final CommerceCategorie categorie;
  final String adresse;
  final String phone;
  final String horaires;
  double rating;
  int nbAvis;
  final double distanceM;
  bool isFavorite;

  Commerce({
    required this.id, required this.name, required this.description,
    required this.categorie, required this.adresse, required this.phone,
    required this.horaires, this.rating = 0, this.nbAvis = 0,
    required this.distanceM, this.isFavorite = false,
  });

  String get categorieLabel {
    switch (categorie) {
      case CommerceCategorie.alimentation: return 'Alimentation';
      case CommerceCategorie.sante: return 'Santé';
      case CommerceCategorie.restaurant: return 'Restaurant';
      case CommerceCategorie.service: return 'Service';
      case CommerceCategorie.autre: return 'Autre';
    }
  }

  String get categorieEmoji {
    switch (categorie) {
      case CommerceCategorie.alimentation: return '🛒';
      case CommerceCategorie.sante: return '💊';
      case CommerceCategorie.restaurant: return '🍽️';
      case CommerceCategorie.service: return '🔧';
      case CommerceCategorie.autre: return '🏪';
    }
  }
}

// ─── Événement ───────────────────────────────────────────────────────────────
enum EvenementCategorie { sport, culture, eco, reunion, marche, autre }

class Evenement {
  final String id;
  final String title;
  final String description;
  final EvenementCategorie categorie;
  final DateTime dateDebut;
  final DateTime? dateFin;
  final String lieu;
  final String organisateur;
  int participants;
  bool isInscrit;

  Evenement({
    required this.id, required this.title, required this.description,
    required this.categorie, required this.dateDebut, this.dateFin,
    required this.lieu, required this.organisateur,
    this.participants = 0, this.isInscrit = false,
  });

  String get categorieEmoji {
    switch (categorie) {
      case EvenementCategorie.sport: return '⚽';
      case EvenementCategorie.culture: return '🎭';
      case EvenementCategorie.eco: return '♻️';
      case EvenementCategorie.reunion: return '🤝';
      case EvenementCategorie.marche: return '🛍️';
      case EvenementCategorie.autre: return '📌';
    }
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'title': title, 'description': description,
    'categorie': categorie.index,
    'dateDebut': dateDebut.toIso8601String(),
    'dateFin': dateFin?.toIso8601String(),
    'lieu': lieu, 'organisateur': organisateur,
    'participants': participants, 'isInscrit': isInscrit ? 1 : 0,
  };

  factory Evenement.fromMap(Map<String, dynamic> m) => Evenement(
    id: m['id'], title: m['title'], description: m['description'],
    categorie: EvenementCategorie.values[m['categorie']],
    dateDebut: DateTime.parse(m['dateDebut']),
    dateFin: m['dateFin'] != null ? DateTime.parse(m['dateFin']) : null,
    lieu: m['lieu'], organisateur: m['organisateur'],
    participants: m['participants'] ?? 0, isInscrit: m['isInscrit'] == 1,
  );
}

// ─── Message Forum ───────────────────────────────────────────────────────────
class ForumPost {
  final String id;
  final String userId;
  final String userName;
  final String title;
  final String content;
  final String categorie;
  int likes;
  final List<ForumReply> replies;
  final DateTime createdAt;
  bool isLiked;

  ForumPost({
    required this.id, required this.userId, required this.userName,
    required this.title, required this.content, required this.categorie,
    this.likes = 0, List<ForumReply>? replies, required this.createdAt,
    this.isLiked = false,
  }) : replies = replies ?? [];
}

class ForumReply {
  final String id;
  final String userId;
  final String userName;
  final String content;
  final DateTime createdAt;

  ForumReply({
    required this.id, required this.userId, required this.userName,
    required this.content, required this.createdAt,
  });
}

// ─── Message Chat ─────────────────────────────────────────────────────────────
class ChatMessage {
  final String id;
  final String userId;
  final String userName;
  final String content;
  final DateTime createdAt;
  final bool isMe;

  ChatMessage({
    required this.id, required this.userId, required this.userName,
    required this.content, required this.createdAt, required this.isMe,
  });
}

// ─── Notification ────────────────────────────────────────────────────────────
enum NotifType { alerte, signalement, forum, evenement, eco }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotifType type;
  bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id, required this.title, required this.body,
    required this.type, this.isRead = false, required this.createdAt,
  });

  String get emoji {
    switch (type) {
      case NotifType.alerte: return '🚨';
      case NotifType.signalement: return '✅';
      case NotifType.forum: return '💬';
      case NotifType.evenement: return '📅';
      case NotifType.eco: return '🌿';
    }
  }
}
