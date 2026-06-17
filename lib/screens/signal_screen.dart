import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../models/models.dart';

const _uuid = Uuid();

// ════════════════════════════════════════════════════════════════════════════
// ALERTES SCREEN
// ════════════════════════════════════════════════════════════════════════════
class AlertesScreen extends StatelessWidget {
  const AlertesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Alertes & Annonces'),
        actions: [
          TextButton(
            onPressed: p.markAllAlertesRead,
            child: Text('Tout lire', style: GoogleFonts.poppins(color: AppTheme.primary, fontSize: 13)),
          ),
        ],
      ),
      body: p.alertes.isEmpty
          ? const EmptyState(emoji: '🔔', title: 'Aucune alerte', subtitle: 'Pas d\'annonce pour l\'instant.')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: p.alertes.length,
              itemBuilder: (_, i) => AlerteCard(
                alerte: p.alertes[i],
                onTap: () {
                  p.markAlerteRead(p.alertes[i].id);
                  _showAlerteDetail(context, p.alertes[i]);
                },
              ),
            ),
    );
  }

  void _showAlerteDetail(BuildContext ctx, Alerte a) {
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(a.type == AlertType.urgent ? '🚨' : a.type == AlertType.eco ? '♻️' : '📢',
              style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Expanded(child: Text(a.title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600))),
            AlerteBadge(a.type),
          ]),
          const SizedBox(height: 14),
          Text(a.description, style: GoogleFonts.poppins(fontSize: 14, height: 1.6, color: AppTheme.textMuted)),
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.location_on_outlined, size: 16, color: AppTheme.textMuted),
            const SizedBox(width: 4),
            Text(a.zone, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)),
            const Spacer(),
            Text(timeAgo(a.createdAt), style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
          ]),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SIGNAL SCREEN (liste + formulaire)
// ════════════════════════════════════════════════════════════════════════════
class SignalScreen extends StatefulWidget {
  const SignalScreen({super.key});
  @override
  State<SignalScreen> createState() => _SignalScreenState();
}

class _SignalScreenState extends State<SignalScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Signalements'),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textMuted,
          indicatorColor: AppTheme.primary,
          tabs: const [Tab(text: 'Liste'), Tab(text: 'Signaler')],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: const [_SignalList(), _SignalForm()],
      ),
    );
  }
}

class _SignalList extends StatelessWidget {
  const _SignalList();

  @override
  Widget build(BuildContext context) {
    final signals = context.watch<AppProvider>().signalements;
    if (signals.isEmpty) return const EmptyState(emoji: '✅', title: 'Aucun signalement', subtitle: 'Le quartier va bien !');
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: signals.length,
      itemBuilder: (_, i) => _SignalCard(s: signals[i]),
    );
  }
}

class _SignalCard extends StatelessWidget {
  final Signalement s;
  const _SignalCard({required this.s});

  String get emoji {
    switch (s.type) {
      case SignalType.voirie: return '🕳️';
      case SignalType.eclairage: return '💡';
      case SignalType.proprete: return '🗑️';
      case SignalType.securite: return '🔒';
      case SignalType.autre: return '📌';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.read<AppProvider>();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 40, height: 40,
                decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20)))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                Text('${s.typeLabel} · ${s.zone}', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
              ])),
              StatusBadge(s.status),
            ]),
            const SizedBox(height: 10),
            Text(s.description, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 10),
            Row(children: [
              Icon(Icons.person_outline, size: 14, color: AppTheme.textMuted),
              const SizedBox(width: 4),
              Text(s.userName, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
              const SizedBox(width: 12),
              Icon(Icons.thumb_up_outlined, size: 14, color: AppTheme.textMuted),
              const SizedBox(width: 4),
              Text('${s.confirmations} confirmations', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
              const Spacer(),
              Text(timeAgo(s.createdAt), style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
            ]),
            if (s.status != SignalStatus.resolu) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () { p.confirmerSignalement(s.id); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Confirmation envoyée !')));},
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: Text('Confirmer ce problème', style: GoogleFonts.poppins(fontSize: 12)),
                style: TextButton.styleFrom(foregroundColor: AppTheme.primary, padding: EdgeInsets.zero),
              ),
            ],
          ]),
        ),
      ),
    );
  }

  void _showDetail(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6, maxChildSize: 0.9, minChildSize: 0.4,
        expand: false,
        builder: (_, sc) => SingleChildScrollView(
          controller: sc,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Row(children: [
                Text(emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(child: Text(s.title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600))),
                StatusBadge(s.status),
              ]),
              const SizedBox(height: 12),
              Text(s.description, style: GoogleFonts.poppins(fontSize: 14, height: 1.6)),
              const SizedBox(height: 12),
              _detailRow(Icons.category_outlined, 'Type', s.typeLabel),
              _detailRow(Icons.location_on_outlined, 'Zone', s.zone),
              _detailRow(Icons.person_outline, 'Signalé par', s.userName),
              _detailRow(Icons.thumb_up_outlined, 'Confirmations', '${s.confirmations}'),
              _detailRow(Icons.access_time, 'Date', timeAgo(s.createdAt)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(icon, size: 18, color: AppTheme.textMuted),
        const SizedBox(width: 10),
        Text(label, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)),
        const Spacer(),
        Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

class _SignalForm extends StatefulWidget {
  const _SignalForm();
  @override
  State<_SignalForm> createState() => _SignalFormState();
}

class _SignalFormState extends State<_SignalForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  SignalType _type = SignalType.voirie;
  String _zone = 'Zone A';
  String? _imagePath;
  bool _loading = false;

  final _zones = ['Zone A', 'Zone B', 'Zone C', 'Zone D', 'Tout le quartier'];

  Future<void> _pickImage() async {
    final img = await ImagePicker().pickImage(source: ImageSource.camera);
    if (img != null) setState(() => _imagePath = img.path);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    final p = context.read<AppProvider>();
    p.addSignalement(Signalement(
      id: _uuid.v4(),
      userId: p.currentUser?.id ?? 'me',
      userName: p.currentUser?.name ?? 'Vous',
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      type: _type, zone: _zone,
      imagePath: _imagePath,
      createdAt: DateTime.now(),
    ));
    setState(() { _loading = false; _titleCtrl.clear(); _descCtrl.clear(); _imagePath = null; });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const Text('Signalement envoyé ! +5 pts 🎉'), backgroundColor: AppTheme.primary));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Signaler un problème', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),

        // Photo
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            height: 120, width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.primary.withOpacity(0.3), style: BorderStyle.solid),
            ),
            child: _imagePath != null
                ? ClipRRect(borderRadius: BorderRadius.circular(14),
                    child: Image.network(_imagePath!, fit: BoxFit.cover))
                : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.add_a_photo_outlined, color: AppTheme.primary, size: 32),
                    const SizedBox(height: 8),
                    Text('Ajouter une photo', style: GoogleFonts.poppins(color: AppTheme.primary, fontWeight: FontWeight.w500)),
                  ]),
          ),
        ),
        const SizedBox(height: 16),

        // Type
        Text('Type de problème', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8,
          children: SignalType.values.map((t) {
            final labels = {'Voirie': '🕳️', 'Éclairage': '💡', 'Propreté': '🗑️', 'Sécurité': '🔒', 'Autre': '📌'};
            final typeLbl = Signalement(id: '', userId: '', userName: '', title: '', description: '', type: t, zone: '', createdAt: DateTime.now()).typeLabel;
            final sel = _type == t;
            return GestureDetector(
              onTap: () => setState(() => _type = t),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? AppTheme.primary : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: sel ? AppTheme.primary : AppTheme.border),
                ),
                child: Text('${labels[typeLbl]} $typeLbl',
                  style: GoogleFonts.poppins(fontSize: 13, color: sel ? Colors.white : AppTheme.textDark, fontWeight: FontWeight.w500)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Titre
        Text('Titre', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleCtrl,
          decoration: const InputDecoration(hintText: 'Ex: Nid-de-poule rue 12'),
          validator: (v) => v!.isEmpty ? 'Titre requis' : null,
        ),
        const SizedBox(height: 14),

        // Description
        Text('Description', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descCtrl,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Décrivez le problème en détail...'),
          validator: (v) => v!.isEmpty ? 'Description requise' : null,
        ),
        const SizedBox(height: 14),

        // Zone
        Text('Zone concernée', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _zone,
          decoration: const InputDecoration(),
          items: _zones.map((z) => DropdownMenuItem(value: z, child: Text(z))).toList(),
          onChanged: (v) => setState(() => _zone = v!),
        ),
        const SizedBox(height: 24),

        SizedBox(width: double.infinity, height: 52,
          child: ElevatedButton.icon(
            onPressed: _loading ? null : _submit,
            icon: _loading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.send_rounded),
            label: const Text('Envoyer le signalement'),
          )),
        const SizedBox(height: 20),
      ])),
    );
  }
}
