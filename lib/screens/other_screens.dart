import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:uuid/uuid.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../models/models.dart';
import 'auth_screens.dart';
import 'notifs_screen.dart';

const _uuid = Uuid();

// ════════════════════════════════════════════════════════════════════════════
// COMMERCES SCREEN
// ════════════════════════════════════════════════════════════════════════════
class CommercesScreen extends StatefulWidget {
  const CommercesScreen({super.key});
  @override
  State<CommercesScreen> createState() => _CommercesScreenState();
}

class _CommercesScreenState extends State<CommercesScreen> {
  CommerceCategorie? _cat;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    var list = p.getCommercesByCategorie(_cat)
        .where((c) => c.name.toLowerCase().contains(_search.toLowerCase()) ||
            c.description.toLowerCase().contains(_search.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: const Text('Commerces locaux')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Rechercher un commerce...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(children: [
            _catChip(null, 'Tous'),
            ...CommerceCategorie.values.map((c) {
              final labels = {
                CommerceCategorie.alimentation: 'Alimentation',
                CommerceCategorie.sante: 'Santé',
                CommerceCategorie.restaurant: 'Restaurant',
                CommerceCategorie.service: 'Services',
                CommerceCategorie.autre: 'Autre',
              };
              return _catChip(c, labels[c]!);
            }),
          ]),
        ),
        Expanded(
          child: list.isEmpty
              ? const EmptyState(emoji: '🛒', title: 'Aucun commerce', subtitle: 'Essayez une autre catégorie.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _CommerceCard(c: list[i]),
                ),
        ),
      ]),
    );
  }

  Widget _catChip(CommerceCategorie? cat, String label) {
    final sel = _cat == cat;
    return GestureDetector(
      onTap: () => setState(() => _cat = cat),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: sel ? AppTheme.primary : AppTheme.border),
        ),
        child: Text(label, style: GoogleFonts.poppins(
          fontSize: 13, fontWeight: FontWeight.w500,
          color: sel ? Colors.white : AppTheme.textMuted)),
      ),
    );
  }
}

class _CommerceCard extends StatelessWidget {
  final Commerce c;
  const _CommerceCard({required this.c});

  @override
  Widget build(BuildContext context) {
    final p = context.read<AppProvider>();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetail(context),
        child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
          Container(width: 54, height: 54,
            decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
            child: Center(child: Text(c.categorieEmoji, style: const TextStyle(fontSize: 26)))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
            Text(c.categorieLabel, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.primary)),
            const SizedBox(height: 4),
            StarsWidget(rating: c.rating, count: c.nbAvis),
            Text('${c.distanceM.toInt()} m · ${c.horaires}',
              style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
          ])),
          IconButton(
            icon: Icon(c.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: c.isFavorite ? Colors.red : AppTheme.textMuted),
            onPressed: () => p.toggleFavoriteCommerce(c.id),
          ),
        ])),
      ),
    );
  }

  void _showDetail(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(c.categorieEmoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.name, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
              Text(c.categorieLabel, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.primary)),
            ])),
          ]),
          const SizedBox(height: 12),
          Text(c.description, style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textMuted)),
          const Divider(height: 24),
          _row(Icons.location_on_outlined, c.adresse),
          _row(Icons.phone_outlined, c.phone),
          _row(Icons.access_time, c.horaires),
          _row(Icons.straighten, '${c.distanceM.toInt()} m'),
          const SizedBox(height: 16),
          StarsWidget(rating: c.rating, count: c.nbAvis),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.phone),
              label: const Text('Appeler'),
            )),
        ]),
      ),
    );
  }

  Widget _row(IconData icon, String val) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Icon(icon, size: 18, color: AppTheme.textMuted),
      const SizedBox(width: 10),
      Expanded(child: Text(val, style: GoogleFonts.poppins(fontSize: 13))),
    ]),
  );
}

// ════════════════════════════════════════════════════════════════════════════
// AGENDA SCREEN
// ════════════════════════════════════════════════════════════════════════════
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});
  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  DateTime _selected = DateTime.now();
  DateTime _focused = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final dayEvents = p.evenements.where((e) =>
      isSameDay(e.dateDebut, _selected)).toList();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: const Text('Agenda du quartier')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEvent(context),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Ajouter', style: GoogleFonts.poppins(color: Colors.white)),
      ),
      body: Column(children: [
        Card(margin: const EdgeInsets.all(12),
          child: TableCalendar(
            firstDay: DateTime.now().subtract(const Duration(days: 30)),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: _focused,
            selectedDayPredicate: (d) => isSameDay(d, _selected),
            onDaySelected: (sel, foc) => setState(() { _selected = sel; _focused = foc; }),
            eventLoader: (day) => p.evenements.where((e) => isSameDay(e.dateDebut, day)).toList(),
            calendarStyle: CalendarStyle(
              selectedDecoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.4), shape: BoxShape.circle),
              markerDecoration: const BoxDecoration(color: AppTheme.secondary, shape: BoxShape.circle),
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: false, titleCentered: true,
              titleTextStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          )),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Align(alignment: Alignment.centerLeft,
            child: Text(dayEvents.isEmpty ? 'Aucun événement ce jour' : '${dayEvents.length} événement(s)',
              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.textMuted))),
        ),
        Expanded(child: dayEvents.isEmpty
            ? const EmptyState(emoji: '📅', title: 'Rien ce jour', subtitle: 'Proposez un événement !')
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                itemCount: dayEvents.length,
                itemBuilder: (_, i) => _EventCard(ev: dayEvents[i]),
              )),
      ]),
    );
  }

  void _showAddEvent(BuildContext ctx) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final lieuCtrl = TextEditingController();
    EvenementCategorie cat = EvenementCategorie.autre;
    showModalBottomSheet(
      context: ctx, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(sheetCtx).viewInsets.bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Proposer un événement', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            StatefulBuilder(builder: (_, setSt) => DropdownButtonFormField<EvenementCategorie>(
              value: cat,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              items: EvenementCategorie.values.map((c) {
                final labels = {EvenementCategorie.sport:'Sport',EvenementCategorie.culture:'Culture',EvenementCategorie.eco:'Écologie',EvenementCategorie.reunion:'Réunion',EvenementCategorie.marche:'Marché',EvenementCategorie.autre:'Autre'};
                return DropdownMenuItem(value: c, child: Text(labels[c]!));
              }).toList(),
              onChanged: (v) => setSt(() => cat = v!),
            )),
            const SizedBox(height: 12),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Titre de l\'événement')),
            const SizedBox(height: 12),
            TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 12),
            TextField(controller: lieuCtrl, decoration: const InputDecoration(labelText: 'Lieu', prefixIcon: Icon(Icons.location_on_outlined))),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.isNotEmpty) {
                  final p = ctx.read<AppProvider>();
                  p.addEvenement(Evenement(
                    id: _uuid.v4(), title: titleCtrl.text.trim(),
                    description: descCtrl.text.trim(), categorie: cat,
                    dateDebut: _selected.add(const Duration(hours: 10)),
                    lieu: lieuCtrl.text.trim(), organisateur: p.currentUser?.name ?? 'Vous',
                  ));
                  Navigator.pop(sheetCtx);
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: const Text('Événement ajouté ! +20 pts'), backgroundColor: AppTheme.primary));
                }
              },
              child: const Text('Publier l\'événement'),
            )),
          ]),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final Evenement ev;
  const _EventCard({required this.ev});

  @override
  Widget build(BuildContext context) {
    final p = context.read<AppProvider>();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(ev.categorieEmoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ev.title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
            Text('${ev.lieu} · ${ev.participants} participants',
              style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
          ])),
          ElevatedButton(
            onPressed: () => p.toggleInscription(ev.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: ev.isInscrit ? Colors.grey.shade400 : AppTheme.primary,
              minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              textStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            child: Text(ev.isInscrit ? 'Inscrit ✓' : 'S\'inscrire'),
          ),
        ]),
        const SizedBox(height: 8),
        Text(ev.description, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted), maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 8),
        Row(children: [
          Icon(Icons.person_outline, size: 14, color: AppTheme.textMuted),
          const SizedBox(width: 4),
          Text('Organisé par ${ev.organisateur}', style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
        ]),
      ])),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ECO SCREEN
// ════════════════════════════════════════════════════════════════════════════
class EcoScreen extends StatelessWidget {
  const EcoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true, expandedHeight: 140,
          backgroundColor: const Color(0xFF27500A),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              color: const Color(0xFF27500A),
              child: SafeArea(child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Impact collectif 🌿', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
                  Text('Quartier ${p.selectedQuartier}', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                  Text('Score éco ce mois : ${p.ecoScore} / 100', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, children: [
                    _chip('247 participants'), _chip('+12% ce mois'),
                  ]),
                ]),
              )),
            ),
          ),
        ),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionHeader(title: 'Progression du mois'),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
              _ecoBar('Tri sélectif', p.triProgress, AppTheme.primary),
              const SizedBox(height: 10),
              _ecoBar('Réduction plastique', p.plastiqueProgress, const Color(0xFF639922)),
              const SizedBox(height: 10),
              _ecoBar('Points de collecte utilisés', p.collecteProgress, const Color(0xFF0F6E56)),
            ]))),

            SectionHeader(title: 'Score éco — graphique'),
            Card(child: Padding(padding: const EdgeInsets.all(16),
              child: SizedBox(height: 180, child: BarChart(BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
                    getTitlesWidget: (v, _) => Text('${v.toInt()}', style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted)))),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true,
                    getTitlesWidget: (v, _) {
                      const labels = ['Jan','Fév','Mar','Avr','Mai','Jui'];
                      return Text(v.toInt() < labels.length ? labels[v.toInt()] : '', style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted));
                    })),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(show: true, horizontalInterval: 25),
                borderData: FlBorderData(show: false),
                barGroups: [45, 55, 60, 70, 72, 78].asMap().entries.map((e) =>
                  BarChartGroupData(x: e.key, barRods: [
                    BarChartRodData(toY: e.value.toDouble(), color: AppTheme.primary, width: 28, borderRadius: BorderRadius.circular(4)),
                  ])).toList(),
              ))),
            )),

            SectionHeader(title: 'Actions à venir'),
            ...p.evenements.where((e) => e.categorie == EvenementCategorie.eco).map((e) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Text(e.categorieEmoji, style: const TextStyle(fontSize: 24)),
                title: Text(e.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                subtitle: Text('${e.lieu} · ${e.participants} inscrits', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                trailing: ElevatedButton(
                  onPressed: () => p.toggleInscription(e.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: e.isInscrit ? Colors.grey : AppTheme.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    textStyle: GoogleFonts.poppins(fontSize: 12),
                  ),
                  child: Text(e.isInscrit ? 'Inscrit' : 'S\'inscrire'),
                ),
              ),
            )),

            SectionHeader(title: 'Conseils du jour'),
            ...[
              {'icon': '💧', 'tip': 'Fermez le robinet en vous brossant les dents.'},
              {'icon': '♻️', 'tip': 'Triez vos déchets : plastique, verre, organique.'},
              {'icon': '🌿', 'tip': 'Préférez les sacs réutilisables au marché.'},
            ].map((t) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Text(t['icon']!, style: const TextStyle(fontSize: 22)),
                title: Text(t['tip']!, style: GoogleFonts.poppins(fontSize: 13)),
              ),
            )),
            const SizedBox(height: 20),
          ]),
        )),
      ]),
    );
  }

  Widget _chip(String l) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
    child: Text(l, style: GoogleFonts.poppins(fontSize: 11, color: Colors.white)),
  );

  Widget _ecoBar(String label, double val, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 13)),
        Text('${(val * 100).toInt()}%', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(value: val, backgroundColor: AppTheme.border, color: color, minHeight: 10)),
    ]);
  }
}

// ════════════════════════════════════════════════════════════════════════════
// NOTIFICATIONS SCREEN
// ════════════════════════════════════════════════════════════════════════════
class NotifsScreen extends StatelessWidget {
  const NotifsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: p.markAllNotifsRead,
            child: Text('Tout lire', style: GoogleFonts.poppins(color: AppTheme.primary, fontSize: 13)),
          ),
        ],
      ),
      body: p.notifications.isEmpty
          ? const EmptyState(emoji: '🔔', title: 'Aucune notification', subtitle: 'Vous êtes à jour !')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: p.notifications.length,
              itemBuilder: (_, i) {
                final n = p.notifications[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: n.isRead ? null : AppTheme.primary.withOpacity(0.03),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => p.markNotifRead(n.id),
                    child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
                      Container(width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: n.isRead ? AppTheme.border.withOpacity(0.5) : AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10)),
                        child: Center(child: Text(n.emoji, style: const TextStyle(fontSize: 20)))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(n.title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: n.isRead ? FontWeight.normal : FontWeight.w600)),
                        Text(n.body, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(timeAgo(n.createdAt), style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                      ])),
                      if (!n.isRead) Container(width: 8, height: 8,
                        decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
                    ])),
                  ),
                );
              },
            ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// PROFILE SCREEN
// ════════════════════════════════════════════════════════════════════════════
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final user = p.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true, expandedHeight: 200,
          backgroundColor: AppTheme.primary,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotifsScreen())),
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: Colors.white),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              color: AppTheme.primary,
              child: SafeArea(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                CircleAvatar(radius: 36, backgroundColor: Colors.white24,
                  child: const Text('👤', style: TextStyle(fontSize: 32))),
                const SizedBox(height: 10),
                Text(user?.name ?? 'Riverain', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('${user?.quartier} · ${p.userLevel}', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, children: [
                  _badge('⭐ ${user?.points ?? 0} pts'),
                  _badge('🔥 Actif'),
                ]),
              ])),
            ),
          ),
        ),

        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // Stats
            Row(children: [
              Expanded(child: StatCard(emoji: '🚨', label: 'Signalements', value: '${user?.signalements ?? 0}', color: AppTheme.danger)),
              const SizedBox(width: 10),
              Expanded(child: StatCard(emoji: '💬', label: 'Messages', value: '${user?.messages ?? 0}', color: AppTheme.info)),
              const SizedBox(width: 10),
              Expanded(child: StatCard(emoji: '📅', label: 'Événements', value: '${user?.evenements ?? 0}', color: AppTheme.secondary)),
            ]),

            // Badges
            SectionHeader(title: 'Mes badges'),
            p.userBadges.isEmpty
                ? Card(child: Padding(padding: const EdgeInsets.all(16),
                    child: Text('Participez au quartier pour gagner des badges !', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted))))
                : Wrap(spacing: 8, runSpacing: 8, children: p.userBadges.map((b) =>
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: AppTheme.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.secondary.withOpacity(0.3))),
                      child: Text(b, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                    )).toList()),

            // Mes Favoris commerces
            SectionHeader(title: 'Commerces favoris'),
            ...p.commerces.where((c) => c.isFavorite).take(3).map((c) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Text(c.categorieEmoji, style: const TextStyle(fontSize: 22)),
                title: Text(c.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                subtitle: Text('${c.distanceM.toInt()} m', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                trailing: const Icon(Icons.favorite_rounded, color: Colors.red, size: 18),
              ),
            )).toList(),
            if (p.commerces.where((c) => c.isFavorite).isEmpty)
              Card(child: Padding(padding: const EdgeInsets.all(16),
                child: Text('Ajoutez des commerces à vos favoris !', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)))),

            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: OutlinedButton.icon(
              onPressed: () async {
                await p.logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
              },
              icon: const Icon(Icons.logout_rounded, color: AppTheme.danger),
              label: Text('Se déconnecter', style: GoogleFonts.poppins(color: AppTheme.danger)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.danger)),
            )),
            const SizedBox(height: 24),
          ]),
        )),
      ]),
    );
  }

  static Widget _badge(String t) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
    child: Text(t, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white)),
  );
}

// ════════════════════════════════════════════════════════════════════════════
// SETTINGS SCREEN
// ════════════════════════════════════════════════════════════════════════════
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final u = context.read<AppProvider>().currentUser;
    _nameCtrl.text = u?.name ?? '';
    _phoneCtrl.text = u?.phone ?? '';
  }

  @override
  void dispose() { _nameCtrl.dispose(); _phoneCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(padding: const EdgeInsets.all(16), children: [

        // Profil
        _section('Modifier le profil'),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nom', prefixIcon: Icon(Icons.person_outline))),
          const SizedBox(height: 12),
          TextFormField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Téléphone', prefixIcon: Icon(Icons.phone_outlined))),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              await p.updateProfile(_nameCtrl.text.trim(), _phoneCtrl.text.trim());
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil mis à jour ✅'), backgroundColor: AppTheme.primary));
            },
            child: const Text('Enregistrer'),
          )),
        ]))),

        _section('Apparence'),
        Card(child: _toggle('Mode sombre', p.isDarkMode, (v) => p.toggleDarkMode())),

        _section('Notifications'),
        Card(child: Column(children: [
          _toggle('Alertes urgentes', p.notifAlertes, (v) => p.setNotif('alertes', v)),
          const Divider(height: 1),
          _toggle('Forum & Chat', p.notifForum, (v) => p.setNotif('forum', v)),
          const Divider(height: 1),
          _toggle('Événements', p.notifEvenements, (v) => p.setNotif('evenements', v)),
          const Divider(height: 1),
          _toggle('Écologie', p.notifEco, (v) => p.setNotif('eco', v)),
        ])),

        _section('À propos'),
        Card(child: Column(children: [
          _infoTile('VoisinApp', 'Version 1.0.0'),
          const Divider(height: 1),
          _infoTile('Quartier actuel', p.selectedQuartier),
          const Divider(height: 1),
          _infoTile('Développé par', 'Équipe L1 IT'),
        ])),

        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(t, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMuted, letterSpacing: .5)),
  );

  Widget _toggle(String label, bool val, Function(bool) onChanged) => SwitchListTile(
    title: Text(label, style: GoogleFonts.poppins(fontSize: 14)),
    value: val, onChanged: onChanged, activeColor: AppTheme.primary,
  );

  Widget _infoTile(String label, String value) => ListTile(
    title: Text(label, style: GoogleFonts.poppins(fontSize: 14)),
    trailing: Text(value, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)),
  );
}
