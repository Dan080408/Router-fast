import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../utils/haversine.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final history = context.watch<AppProvider>().history;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Rutas'),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Borrar historial',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Borrar historial'),
                    content: const Text('¿Estás seguro de que quieres borrar todo el historial?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () {
                          context.read<AppProvider>().clearHistory();
                          Navigator.of(ctx).pop();
                        },
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                        child: const Text('Borrar'),
                      ),
                    ],
                  ),
                );
              },
            )
        ],
      ),
      body: history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off, size: 80, color: Colors.grey[400])
                      .animate()
                      .scale(duration: 400.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 16),
                  Text('No hay rutas guardadas', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final item = history[index];
                return Dismissible(
                  key: Key(item.id),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (direction) async {
                    return await showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Borrar ruta'),
                        content: const Text('¿Quieres borrar esta ruta del historial?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            style: TextButton.styleFrom(foregroundColor: Colors.red),
                            child: const Text('Borrar'),
                          ),
                        ],
                      ),
                    );
                  },
                  onDismissed: (_) {
                    context.read<AppProvider>().removeHistory(item.id);
                  },
                  child: InkWell(
                    onTap: () {
                      final provider = context.read<AppProvider>();
                      provider.setPrefilledAddress(item.toName);
                      provider.setTabIndex(0); // Cambiar a pestaña Offline
                    },
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat('dd MMM yyyy - HH:mm').format(item.date),
                                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                                Text(
                                  HaversineUtils.formatDistance(item.distance),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              children: [
                                const Icon(Icons.my_location, size: 16, color: Colors.blue),
                                const SizedBox(width: 8),
                                Expanded(child: Text(item.fromName, style: const TextStyle(fontSize: 14))),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.location_on, size: 16, color: Colors.red),
                                const SizedBox(width: 8),
                                Expanded(child: Text(item.toName, style: const TextStyle(fontSize: 14))),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _TimeBadge(icon: Icons.directions_walk, time: item.walkTime),
                                _TimeBadge(icon: Icons.directions_bike, time: item.bikeTime),
                                _TimeBadge(icon: Icons.directions_car, time: item.carTime),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ).animate().slideX(begin: 0.2, delay: (index * 100).ms, duration: 300.ms),
                  ),
                );
              },
            ),
    );
  }
}

class _TimeBadge extends StatelessWidget {
  final IconData icon;
  final String time;

  const _TimeBadge({Key? key, required this.icon, required this.time}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(time, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
