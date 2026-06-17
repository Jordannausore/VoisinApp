import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/shared_widgets.dart';

class AlertesScreen extends StatelessWidget {
  const AlertesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alertes = context.watch<AppProvider>().alertes;
    return Scaffold(
      appBar: AppBar(title: const Text('Alertes')),
      body: alertes.isEmpty
          ? const Center(child: Text('Aucune alerte'))
          : ListView(
        padding: const EdgeInsets.all(16),
        children: alertes
            .map((a) => AlerteCard(
          alerte: a,
          onTap: () => context.read<AppProvider>().markAlerteRead(a.id),
        ))
            .toList(),
      ),
    );
  }
}