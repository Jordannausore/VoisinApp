import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import 'package:intl/intl.dart';

// ── Alerte Badge ─────────────────────────────────────────────────────────────
class AlerteBadge extends StatelessWidget {
  final AlertType type;
  const AlerteBadge(this.type, {super.key});

  @override
  Widget build(BuildContext context) {
    Color bg; Color fg; String label;
    switch (type) {
      case AlertType.urgent:
        bg = const Color(0xFFFCEBEB); fg = const Color(0xFFA32D2D); label = 'Urgent'; break;
      case AlertType.info:
        bg = const Color(0xFFE6F1FB); fg = const Color(0xFF0C447C); label = 'Info'; break;
      case AlertType.eco:
        bg = const Color(0xFFEAF3DE); fg = const Color(0xFF27500A); label = 'Éco'; break;
      case AlertType.evenement:
        bg = const Color(0xFFEEEDFE); fg = const Color(0xFF3C3489); label = 'Événement'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

// ── Status Badge ──────────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final SignalStatus status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    Color bg; Color fg; String label;
    switch (status) {
      case SignalStatus.enAttente:
        bg = const Color(0xFFFCEBEB); fg = const Color(0xFFA32D2D); label = 'En attente'; break;
      case SignalStatus.enCours:
        bg = const Color(0xFFFAEEDA); fg = const Color(0xFF633806); label = 'En cours'; break;
      case SignalStatus.resolu:
        bg = const Color(0xFFEAF3DE); fg = const Color(0xFF27500A); label = 'Résolu'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

// ── Alerte Card ───────────────────────────────────────────────────────────────
class AlerteCard extends StatelessWidget {
  final Alerte alerte;
  final VoidCallback? onTap;
  const AlerteCard({super.key, required this.alerte, this.onTap});

  String get emoji {
    switch (alerte.type) {
      case AlertType.urgent: return '🚨';
      case AlertType.info: return '📢';
      case AlertType.eco: return '♻️';
      case AlertType.evenement: return '📅';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: alerte.isRead
                      ? AppTheme.border.withOpacity(0.5)
                      : AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(alerte.title,
                            style: GoogleFonts.poppins(
                              fontSize: 14, fontWeight: FontWeight.w600,
                              color: alerte.isRead ? AppTheme.textMuted : AppTheme.textDark),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        AlerteBadge(alerte.type),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(alerte.description,
                      style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      '${alerte.zone} · ${_timeAgo(alerte.createdAt)}',
                      style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              if (!alerte.isRead)
                Container(width: 8, height: 8, margin: const EdgeInsets.only(left: 6),
                  decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: GoogleFonts.poppins(
            fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!, style: GoogleFonts.poppins(
                fontSize: 13, color: AppTheme.primary, fontWeight: FontWeight.w500)),
            ),
        ],
      ),
    );
  }
}

// ── Stat Card ────────────────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String emoji, label, value;
  final Color color;
  const StatCard({super.key, required this.emoji, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final String emoji, title, subtitle;
  const EmptyState({super.key, required this.emoji, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(subtitle, style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textMuted), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ── Stars Widget ──────────────────────────────────────────────────────────────
class StarsWidget extends StatelessWidget {
  final double rating;
  final int count;
  const StarsWidget({super.key, required this.rating, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (i) => Icon(
          i < rating.floor() ? Icons.star_rounded
              : i < rating ? Icons.star_half_rounded
              : Icons.star_outline_rounded,
          size: 14, color: AppTheme.secondary,
        )),
        const SizedBox(width: 4),
        Text('($count)', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
      ],
    );
  }
}

// ── Time Ago Helper ───────────────────────────────────────────────────────────
String _timeAgo(DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
  if (diff.inDays < 7) return 'Il y a ${diff.inDays} j';
  return DateFormat('dd/MM/yyyy').format(dt);
}

String timeAgo(DateTime dt) => _timeAgo(dt);
