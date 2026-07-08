import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/event_model.dart';
import '../../providers/event_provider.dart';

class PresenceReportScreen extends StatefulWidget {
  final EventModel event;

  const PresenceReportScreen({super.key, required this.event});

  @override
  State<PresenceReportScreen> createState() => _PresenceReportScreenState();
}

class _PresenceReportScreenState extends State<PresenceReportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EventProvider>(context, listen: false).fetchPresenceReport(widget.event.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final eventProv = Provider.of<EventProvider>(context);
    final list = eventProv.presenceReport;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Kehadiran'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Brief Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.event.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textDark),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.pin_rounded, color: AppTheme.primary, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Kode Presensi: ',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    ),
                    Text(
                      widget.event.presenceCode ?? '-',
                      style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.people_alt_outlined, color: AppTheme.textMuted, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Jumlah Kehadiran: ',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    ),
                    Text(
                      '${list.length} Peserta',
                      style: const TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.borderLight),

          // Presences List
          Expanded(
            child: eventProv.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : list.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final presence = list[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.primaryLight,
                                child: Text(
                                  presence.userName.substring(0, 1).toUpperCase(),
                                  style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(
                                presence.userName,
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  'NIM: ${presence.userNim}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'Hadir',
                                      style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    DateFormat('HH:mm').format(presence.presenceTime) + ' WIB',
                                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline_rounded, color: AppTheme.textMuted, size: 48),
          const SizedBox(height: 12),
          Text(
            'Belum ada peserta hadir',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark),
          ),
          const SizedBox(height: 4),
          Text(
            'Bagikan kode presensi saat kegiatan berlangsung.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
