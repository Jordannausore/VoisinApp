import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../models/models.dart';
import 'alertes_screen.dart';
import 'commerces_screen.dart';
import 'agenda_screen.dart';
import 'notifs_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final user = p.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppTheme.primary,
            actions: [
              Stack(alignment: Alignment.topRight, children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotifsScreen())),
                ),
                if (p.unreadNotifCount > 0)
                  Positioned(top: 8, right: 8,
                    child: Container(width: 16, height: 16,
                      decoration: const BoxDecoration(color: AppTheme.danger, shape: BoxShape.circle),
                      child: Center(child: Text('${p.unreadNotifCount}',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))))),
              ]),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppTheme.primary,
                child: SafeArea(child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Bonjour, ${user?.name ?? 'Riverain'} 👋',
                          style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
                        Text(p.selectedQuartier,
                          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        Text('Abidjan · ${p.unreadAlertes.length} nouvelles alertes',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
                      ])),
                      CircleAvatar(radius: 24, backgroundColor: Colors.white24,
                        child: const Text('👤', style: TextStyle(fontSize: 22))),
                    ]),
                    const SizedBox(height: 12),
                    Wrap(spacing: 6, children: [
                      _chip('247 voisins'),
                      _chip('${p.signalements.length} signalements'),
                      _chip('${p.evenements.length} événements'),
                    ]),
                  ]),
                )),
              ),
            ),
          ),

          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              // Stats rapides
              Row(children: [
                Expanded(child: StatCard(emoji: '🚨', label: 'Alertes', value: '${p.unreadAlertes.length}', color: AppTheme.danger)),
                const SizedBox(width: 10),
                Expanded(child: StatCard(emoji: '🛒', label: 'Commerces', value: '${p.commerces.length}', color: AppTheme.info)),
                const SizedBox(width: 10),
                Expanded(child: StatCard(emoji: '📅', label: 'Événements', value: '${p.evenements.length}', color: AppTheme.secondary)),
              ]),

              // Alertes récentes
              SectionHeader(
                title: 'Alertes récentes',
                actionLabel: 'Voir tout',
                onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertesScreen())),
              ),
              ...p.alertes.take(3).map((a) => AlerteCard(
                alerte: a,
                onTap: () { p.markAlerteRead(a.id); Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertesScreen())); },
              )),

              // Accès rapide
              SectionHeader(title: 'Accès rapide'),
              Row(children: [
                _QuickBtn(emoji: '🛒', label: 'Commerces',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CommercesScreen()))),
                const SizedBox(width: 10),
                _QuickBtn(emoji: '📅', label: 'Agenda',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgendaScreen()))),
                const SizedBox(width: 10),
                _QuickBtn(emoji: '🔔', label: 'Alertes',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertesScreen()))),
              ]),

              // Événements à venir
              SectionHeader(
                title: 'Événements à venir',
                actionLabel: 'Voir tout',
                onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgendaScreen())),
              ),
              ...p.evenements.take(2).map((e) => _EvenementCard(ev: e, onTap: () {
                p.toggleInscription(e.id);
              })),

              const SizedBox(height: 20),
            ]),
          )),
        ],
      ),
    );
  }

  Widget _chip(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.white)),
  );
}

class _QuickBtn extends StatelessWidget {
  final String emoji, label;
  final VoidCallback onTap;
  const _QuickBtn({required this.emoji, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border.withOpacity(0.5)),
          ),
          child: Column(children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 4),
            Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}

class _EvenementCard extends StatelessWidget {
  final dynamic ev;
  final VoidCallback onTap;
  const _EvenementCard({required this.ev, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(width: 48, height: 48,
            decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text(ev.categorieEmoji, style: const TextStyle(fontSize: 22)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ev.title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            Text('${ev.lieu} · ${ev.participants} participants',
              style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
          ])),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: ev.isInscrit ? Colors.grey : AppTheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: Size.zero,
              textStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            child: Text(ev.isInscrit ? 'Inscrit ✓' : 'S\'inscrire'),
          ),
        ]),
      ),
    );
  }
}
