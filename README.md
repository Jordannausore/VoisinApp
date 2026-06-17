# 🏘️ VoisinApp — Application de quartier connecté

Projet Flutter/Dart — Licence 1 IT — 4 membres — 2 semaines

---

## 📁 Structure du projet

```
lib/
├── main.dart                     ← Point d'entrée
├── theme/
│   └── app_theme.dart            ← Thème global (couleurs, boutons, inputs)
├── models/
│   └── models.dart               ← Tous les modèles de données
├── data/
│   └── sample_data.dart          ← Données de démonstration
├── providers/
│   └── app_provider.dart         ← État global de l'app (Provider)
├── widgets/
│   └── shared_widgets.dart       ← Composants réutilisables
└── screens/
    ├── auth_screens.dart          ← Splash, Onboarding, Login, Register
    ├── home_screen.dart           ← Navigation principale (bottom nav)
    ├── dashboard_screen.dart      ← Accueil / Dashboard
    ├── signal_screen.dart         ← Signalements (liste + formulaire)
    ├── forum_screen.dart          ← Forum + Chat quartier
    └── other_screens.dart         ← Commerces, Agenda, Éco, Notifs, Profil, Paramètres
```

---

## 📱 Les 11 pages fonctionnelles

| # | Page | Fonctionnalités |
|---|------|----------------|
| 1 | **Splash Screen** | Animation démarrage, redirection auto |
| 2 | **Onboarding** | 4 slides, sélection du quartier |
| 3 | **Connexion** | Formulaire email/password, validation |
| 4 | **Inscription** | Nom, email, téléphone, password |
| 5 | **Accueil / Dashboard** | Alertes, stats, événements, accès rapide |
| 6 | **Signalements** | Liste filtrée + formulaire photo + confirmation |
| 7 | **Forum + Chat** | Posts par catégorie, likes, réponses, chat live |
| 8 | **Commerces** | Liste filtrée, favoris, détail avec appel |
| 9 | **Agenda** | Calendrier interactif, inscription événements |
| 10 | **Écologie** | Score, graphiques, barres de progression |
| 11 | **Profil** | Badges, stats, favoris, déconnexion |
| + | **Paramètres** | Profil, dark mode, notifications |
| + | **Notifications** | Centre de notifs avec badge |

---

## ⚙️ Installation

### 1. Prérequis
- Flutter SDK ≥ 3.0.0
- Android Studio / VS Code
- Un émulateur Android ou appareil physique

### 2. Installer les dépendances
```bash
flutter pub get
```

### 3. Lancer l'app
```bash
flutter run
```

### 4. Générer l'APK
```bash
flutter build apk --release
```
L'APK se trouve dans : `build/app/outputs/flutter-apk/app-release.apk`

---

## 📦 Dépendances utilisées

| Package | Usage |
|---------|-------|
| `provider` | Gestion d'état global |
| `sqflite` | Base de données locale SQLite |
| `shared_preferences` | Persistance paramètres utilisateur |
| `image_picker` | Photo pour les signalements |
| `google_fonts` | Typographie Poppins |
| `table_calendar` | Calendrier interactif |
| `fl_chart` | Graphiques éco |
| `intl` | Formatage dates |
| `uuid` | Génération d'IDs uniques |
| `path_provider` | Accès aux dossiers système |

---

## 👥 Répartition équipe recommandée

| Membre | Responsabilité |
|--------|---------------|
| **Membre 1** | Splash, Onboarding, Connexion, Inscription |
| **Membre 2** | Dashboard, Alertes, Notifications |
| **Membre 3** | Signalements, Forum, Chat |
| **Membre 4** | Commerces, Agenda, Écologie, Profil |

---

## 🔧 Améliorations possibles (bonus)

- [ ] Firebase Auth (vraie authentification)
- [ ] Firestore (base de données cloud)
- [ ] Google Maps (carte des commerces)
- [ ] Push Notifications (Firebase Messaging)
- [ ] Upload d'images (Firebase Storage)
- [ ] Mode hors-ligne complet (SQLite)

---

## 🎨 Charte graphique

- **Couleur principale** : `#1D9E75` (vert)
- **Couleur secondaire** : `#F9A825` (or)
- **Couleur accent** : `#E64A19` (terre cuite)
- **Police** : Poppins (Google Fonts)

---

*Projet réalisé dans le cadre du cours de développement mobile — L1 IT*
