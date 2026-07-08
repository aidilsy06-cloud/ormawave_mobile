import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ormawa_provider.dart';
import '../../providers/event_provider.dart';
import 'verify_members_screen.dart';
import 'create_event_screen.dart';
import 'create_announcement_screen.dart';
import 'presence_report_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int? _ormawaId;
  String _ormawaName = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      final ormawas = Provider.of<OrmawaProvider>(context, listen: false).ormawas;

      if (user != null) {
        if (user.ormawaId != null) {
          _ormawaId = user.ormawaId;
          final match = ormawas.firstWhere((o) => o.id == _ormawaId, 
              orElse: () => ormawas.isNotEmpty ? ormawas.first : ormawas.first);
          _ormawaName = match.name;
        } else if (ormawas.isNotEmpty) {
          // Fallback simulation for testing if the user has no assigned ormawa yet
          _ormawaId = ormawas.first.id;
          _ormawaName = ormawas.first.name;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ormawas = Provider.of<OrmawaProvider>(context).ormawas;
    final eventProv = Provider.of<EventProvider>(context);

    // Filter events organized by this ormawa
    final myEvents = eventProv.events.where((e) => e.ormawaId == _ormawaId).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Pengurus'),
      ),
      body: _ormawaId == null
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mengelola Organisasi:',
                          style: TextStyle(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _ormawaName,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                            ),
                            // Simulated Ormawa Switcher (for testing convenience)
                            if (ormawas.length > 1)
                              PopupMenuButton<int>(
                                icon: const Icon(Icons.swap_horiz_rounded, color: AppTheme.primary),
                                tooltip: 'Ganti Ormawa Simulasi',
                                onSelected: (id) {
                                  setState(() {
                                    _ormawaId = id;
                                    _ormawaName = ormawas.firstWhere((o) => o.id == id).name;
                                  });
                                },
                                itemBuilder: (context) => ormawas
                                    .map((o) => PopupMenuItem(
                                          value: o.id,
                                          child: Text(o.name),
                                        ))
                                    .toList(),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  Text(
                    'Manajemen Organisasi',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 16),

                  // Menu Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.1,
                    children: [
                      _buildMenuCard(
                        context,
                        title: 'Verifikasi\nAnggota',
                        subtitle: 'Pendaftar baru',
                        icon: Icons.people_outline_rounded,
                        color: Colors.blue,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => VerifyMembersScreen(ormawaId: _ormawaId!),
                            ),
                          );
                        },
                      ),
                      _buildMenuCard(
                        context,
                        title: 'Buat\nKegiatan',
                        subtitle: 'Tambah event baru',
                        icon: Icons.event_available_outlined,
                        color: Colors.teal,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CreateEventScreen(ormawaId: _ormawaId!),
                            ),
                          );
                        },
                      ),
                      _buildMenuCard(
                        context,
                        title: 'Buat\nPengumuman',
                        subtitle: 'Publikasi info',
                        icon: Icons.announcement_outlined,
                        color: Colors.orange,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CreateAnnouncementScreen(ormawaId: _ormawaId!),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Event reports list
                  Text(
                    'Laporan Kehadiran Kegiatan',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  myEvents.isEmpty
                      ? _buildEmptyState('Belum ada kegiatan yang diselenggarakan')
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: myEvents.length,
                          itemBuilder: (context, index) {
                            final event = myEvents[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: const Icon(Icons.insert_chart_outlined_rounded, color: AppTheme.primary),
                                title: Text(
                                  event.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'Kode Presensi: ${event.presenceCode ?? "-"}',
                                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                ),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => PresenceReportScreen(event: event),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      height: 1.2,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
        ),
      ),
    );
  }
}
