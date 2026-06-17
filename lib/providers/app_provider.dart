import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../data/sample_data.dart';

const _uuid = Uuid();

class AppProvider extends ChangeNotifier {
  // ── Auth ──────────────────────────────────────────────────────────────────
  bool _isLoggedIn = false;
  bool _hasOnboarded = false;
  UserModel? _currentUser;

  bool get isLoggedIn => _isLoggedIn;
  bool get hasOnboarded => _hasOnboarded;
  UserModel? get currentUser => _currentUser;

  // ── Settings ──────────────────────────────────────────────────────────────
  bool _isDarkMode = false;
  bool _notifAlertes = true;
  bool _notifForum = true;
  bool _notifEvenements = true;
  bool _notifEco = true;
  String _selectedQuartier = 'Cocody-Riviera';

  bool get isDarkMode => _isDarkMode;
  bool get notifAlertes => _notifAlertes;
  bool get notifForum => _notifForum;
  bool get notifEvenements => _notifEvenements;
  bool get notifEco => _notifEco;
  String get selectedQuartier => _selectedQuartier;

  // ── Data ──────────────────────────────────────────────────────────────────
  List<Alerte> _alertes = [];
  List<Signalement> _signalements = [];
  List<Commerce> _commerces = [];
  List<Evenement> _evenements = [];
  List<ForumPost> _forumPosts = [];
  List<ChatMessage> _chatMessages = [];
  List<AppNotification> _notifications = [];

  List<Alerte> get alertes => _alertes;
  List<Alerte> get unreadAlertes => _alertes.where((a) => !a.isRead).toList();
  List<Signalement> get signalements => _signalements;
  List<Commerce> get commerces => _commerces;
  List<Evenement> get evenements => _evenements;
  List<ForumPost> get forumPosts => _forumPosts;
  List<ChatMessage> get chatMessages => _chatMessages;
  List<AppNotification> get notifications => _notifications;
  int get unreadNotifCount => _notifications.where((n) => !n.isRead).length;

  AppProvider() {
    _loadPrefs();
    _loadData();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _hasOnboarded = prefs.getBool('hasOnboarded') ?? false;
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    _notifAlertes = prefs.getBool('notifAlertes') ?? true;
    _notifForum = prefs.getBool('notifForum') ?? true;
    _notifEvenements = prefs.getBool('notifEvenements') ?? true;
    _notifEco = prefs.getBool('notifEco') ?? true;
    _selectedQuartier = prefs.getString('quartier') ?? 'Cocody-Riviera';

    if (_isLoggedIn) {
      _currentUser = UserModel(
        id: 'me',
        name: prefs.getString('userName') ?? 'Riverain',
        email: prefs.getString('userEmail') ?? '',
        phone: prefs.getString('userPhone') ?? '',
        quartier: _selectedQuartier,
        points: prefs.getInt('userPoints') ?? 0,
        signalements: prefs.getInt('userSignalements') ?? 0,
        messages: prefs.getInt('userMessages') ?? 0,
        evenements: prefs.getInt('userEvenements') ?? 0,
        createdAt: DateTime.now(),
      );
    }
    notifyListeners();
  }

  void _loadData() {
    _alertes = List.from(sampleAlertes);
    _signalements = List.from(sampleSignalements);
    _commerces = List.from(sampleCommerces);
    _evenements = List.from(sampleEvenements);
    _forumPosts = List.from(sampleForumPosts);
    _chatMessages = List.from(sampleChatMessages);
    _notifications = List.from(sampleNotifications);
    notifyListeners();
  }

  // ── Auth methods ──────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (email.isNotEmpty && password.length >= 6) {
      final prefs = await SharedPreferences.getInstance();
      _currentUser = UserModel(
        id: 'me', name: email.split('@').first,
        email: email, phone: '', quartier: _selectedQuartier,
        points: 124, signalements: 12, messages: 34, evenements: 7,
        createdAt: DateTime.now(),
      );
      _isLoggedIn = true;
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userName', _currentUser!.name);
      await prefs.setString('userEmail', email);
      await prefs.setInt('userPoints', 124);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String name, String email, String phone, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (name.isNotEmpty && email.isNotEmpty && password.length >= 6) {
      final prefs = await SharedPreferences.getInstance();
      _currentUser = UserModel(
        id: 'me', name: name, email: email, phone: phone,
        quartier: _selectedQuartier, points: 0, createdAt: DateTime.now(),
      );
      _isLoggedIn = true;
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userName', name);
      await prefs.setString('userEmail', email);
      await prefs.setString('userPhone', phone);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    _isLoggedIn = false;
    _currentUser = null;
    notifyListeners();
  }

  Future<void> completeOnboarding(String quartier) async {
    final prefs = await SharedPreferences.getInstance();
    _hasOnboarded = true;
    _selectedQuartier = quartier;
    await prefs.setBool('hasOnboarded', true);
    await prefs.setString('quartier', quartier);
    notifyListeners();
  }

  // ── Settings methods ──────────────────────────────────────────────────────
  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _isDarkMode);
    notifyListeners();
  }

  Future<void> setNotif(String key, bool val) async {
    final prefs = await SharedPreferences.getInstance();
    switch (key) {
      case 'alertes': _notifAlertes = val; break;
      case 'forum': _notifForum = val; break;
      case 'evenements': _notifEvenements = val; break;
      case 'eco': _notifEco = val; break;
    }
    await prefs.setBool('notif${key[0].toUpperCase()}${key.substring(1)}', val);
    notifyListeners();
  }

  Future<void> updateProfile(String name, String phone) async {
    if (_currentUser == null) return;
    _currentUser!.name = name;
    _currentUser!.phone = phone;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    await prefs.setString('userPhone', phone);
    notifyListeners();
  }

  // ── Signalement methods ───────────────────────────────────────────────────
  void addSignalement(Signalement s) {
    _signalements.insert(0, s);
    _currentUser?.signalements += 1;
    _addPoints(5);
    _addNotification('Signalement envoyé', 'Votre signalement a bien été transmis.', NotifType.signalement);
    notifyListeners();
  }

  void confirmerSignalement(String id) {
    final idx = _signalements.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _signalements[idx].confirmations++;
      notifyListeners();
    }
  }

  // ── Alertes methods ───────────────────────────────────────────────────────
  void markAlerteRead(String id) {
    final idx = _alertes.indexWhere((a) => a.id == id);
    if (idx != -1) { _alertes[idx].isRead = true; notifyListeners(); }
  }

  void markAllAlertesRead() {
    for (var a in _alertes) { a.isRead = true; }
    notifyListeners();
  }

  // ── Commerce methods ──────────────────────────────────────────────────────
  void toggleFavoriteCommerce(String id) {
    final idx = _commerces.indexWhere((c) => c.id == id);
    if (idx != -1) {
      _commerces[idx].isFavorite = !_commerces[idx].isFavorite;
      notifyListeners();
    }
  }

  List<Commerce> getCommercesByCategorie(CommerceCategorie? cat) =>
      cat == null ? _commerces : _commerces.where((c) => c.categorie == cat).toList();

  // ── Événement methods ─────────────────────────────────────────────────────
  void toggleInscription(String id) {
    final idx = _evenements.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final e = _evenements[idx];
      e.isInscrit = !e.isInscrit;
      e.isInscrit ? e.participants++ : e.participants--;
      if (e.isInscrit) {
        _currentUser?.evenements += 1;
        _addPoints(10);
      }
      notifyListeners();
    }
  }

  void addEvenement(Evenement ev) {
    _evenements.insert(0, ev);
    _addPoints(20);
    notifyListeners();
  }

  // ── Forum methods ─────────────────────────────────────────────────────────
  void addForumPost(ForumPost post) {
    _forumPosts.insert(0, post);
    _currentUser?.messages += 1;
    _addPoints(5);
    notifyListeners();
  }

  void addReply(String postId, ForumReply reply) {
    final idx = _forumPosts.indexWhere((p) => p.id == postId);
    if (idx != -1) {
      _forumPosts[idx].replies.add(reply);
      _currentUser?.messages += 1;
      _addPoints(2);
      notifyListeners();
    }
  }

  void toggleLike(String postId) {
    final idx = _forumPosts.indexWhere((p) => p.id == postId);
    if (idx != -1) {
      final post = _forumPosts[idx];
      post.isLiked = !post.isLiked;
      post.isLiked ? post.likes++ : post.likes--;
      notifyListeners();
    }
  }

  List<ForumPost> getPostsByCategorie(String cat) =>
      cat == 'Tous' ? _forumPosts : _forumPosts.where((p) => p.categorie == cat).toList();

  // ── Chat methods ──────────────────────────────────────────────────────────
  void sendChatMessage(String content) {
    if (content.trim().isEmpty) return;
    _chatMessages.add(ChatMessage(
      id: _uuid.v4(), userId: 'me',
      userName: _currentUser?.name ?? 'Vous',
      content: content.trim(),
      createdAt: DateTime.now(), isMe: true,
    ));
    _currentUser?.messages += 1;
    notifyListeners();
  }

  // ── Notification methods ──────────────────────────────────────────────────
  void markNotifRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) { _notifications[idx].isRead = true; notifyListeners(); }
  }

  void markAllNotifsRead() {
    for (var n in _notifications) { n.isRead = true; }
    notifyListeners();
  }

  void _addNotification(String title, String body, NotifType type) {
    _notifications.insert(0, AppNotification(
      id: _uuid.v4(), title: title, body: body,
      type: type, createdAt: DateTime.now(),
    ));
    notifyListeners();
  }

  // ── Points / Gamification ─────────────────────────────────────────────────
  void _addPoints(int pts) {
    _currentUser?.points += pts;
    SharedPreferences.getInstance().then((p) =>
      p.setInt('userPoints', _currentUser?.points ?? 0));
  }

  String get userLevel {
    final pts = _currentUser?.points ?? 0;
    if (pts < 50) return 'Nouveau';
    if (pts < 150) return 'Actif';
    if (pts < 300) return 'Engagé';
    if (pts < 500) return 'Expert';
    return 'Ambassadeur';
  }

  List<String> get userBadges {
    final badges = <String>[];
    final u = _currentUser;
    if (u == null) return badges;
    if (u.points >= 10) badges.add('⭐ Premiers pas');
    if (u.signalements >= 1) badges.add('🔍 Observateur');
    if (u.signalements >= 5) badges.add('🚨 Sentinelle');
    if (u.evenements >= 1) badges.add('📅 Participant');
    if (u.evenements >= 3) badges.add('🤝 Engagé');
    if (u.messages >= 5) badges.add('💬 Communicant');
    if (u.points >= 100) badges.add('🏆 Riverain actif');
    return badges;
  }

  // ── Éco score ─────────────────────────────────────────────────────────────
  int get ecoScore => 78;
  double get triProgress => 0.72;
  double get plastiqueProgress => 0.55;
  double get collecteProgress => 0.88;
}
