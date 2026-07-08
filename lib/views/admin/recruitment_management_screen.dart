import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/ormawa_admin_provider.dart';

class RecruitmentManagementScreen extends StatefulWidget {
  const RecruitmentManagementScreen({super.key});

  @override
  State<RecruitmentManagementScreen> createState() => _RecruitmentManagementScreenState();
}

class _RecruitmentManagementScreenState extends State<RecruitmentManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _descController = TextEditingController();
  bool _recruitmentOpen = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<OrmawaAdminProvider>(context, listen: false);
      await provider.fetchRecruitmentData();
      setState(() {
        _recruitmentOpen = provider.recruitmentOpen;
        _descController.text = provider.recruitmentDescription;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final success = await Provider.of<OrmawaAdminProvider>(context, listen: false)
        .updateRecruitmentSettings(_recruitmentOpen, _descController.text.trim());
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan rekrutmen berhasil diperbarui.')),
      );
    }
  }

  Widget _buildApplicationCard(dynamic app, bool isPending) {
    final user = app['user'] ?? {};
    final name = user['name'] ?? '-';
    final nim = user['nim'] ?? '-';
    final email = user['email'] ?? '-';
    final status = app['status'] ?? 'pending';
    final date = app['created_at'] != null
        ? DateTime.parse(app['created_at']).toLocal().toString().substring(0, 16)
        : '-';

    Color statusColor = Colors.orange;
    String statusText = 'Pending';
    if (status == 'accepted') {
      statusColor = Colors.green;
      statusText = 'Diterima';
    } else if (status == 'rejected') {
      statusColor = Colors.red;
      statusText = 'Ditolak';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                Text(
                  date,
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.textDark),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.badge_outlined, size: 16, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Text('NIM: $nim', style: const TextStyle(color: AppTheme.textDark, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.email_outlined, size: 16, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Text('Email: $email', style: const TextStyle(color: AppTheme.textDark, fontSize: 13)),
              ],
            ),
            if (isPending) ...[
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        final success = await Provider.of<OrmawaAdminProvider>(context, listen: false)
                            .processApplication(app['id'], 'accepted');
                        if (success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Pendaftaran mahasiswa berhasil diterima!')),
                          );
                        }
                      },
                      child: const Text('Terima'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        final success = await Provider.of<OrmawaAdminProvider>(context, listen: false)
                            .processApplication(app['id'], 'rejected');
                        if (success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Pendaftaran mahasiswa telah ditolak.')),
                          );
                        }
                      },
                      child: const Text('Tolak'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrmawaAdminProvider>(context);

    // Filter applications
    final pendingApps = provider.applications.where((a) => a['status'] == 'pending').toList();
    final historyApps = provider.applications.where((a) => a['status'] != 'pending').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Rekrutmen Anggota'),
      ),
      body: provider.isLoading && provider.applications.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : Column(
              children: [
                // Settings Card
                Card(
                  margin: const EdgeInsets.all(16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pengaturan Pendaftaran 📢',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Buka Pendaftaran (OR)', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('Siswa dapat mendaftar masuk organisasi ini'),
                          value: _recruitmentOpen,
                          onChanged: (val) {
                            setState(() {
                              _recruitmentOpen = val;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _descController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Persyaratan / Deskripsi Rekrutmen',
                            hintText: 'Tulis kualifikasi, berkas, atau info lainnya...',
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                            onPressed: provider.isLoading ? null : _saveSettings,
                            child: const Text('Simpan Pengaturan', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Tab Header
                TabBar(
                  controller: _tabController,
                  labelColor: AppTheme.primary,
                  unselectedLabelColor: AppTheme.textMuted,
                  indicatorColor: AppTheme.primary,
                  tabs: [
                    Tab(text: 'Pendaftar Baru (${pendingApps.length})'),
                    Tab(text: 'Riwayat Pendaftaran (${historyApps.length})'),
                  ],
                ),

                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // PENDING TAB
                      RefreshIndicator(
                        onRefresh: () => provider.fetchRecruitmentData(),
                        child: pendingApps.isEmpty
                            ? const Center(child: Text('Belum ada pendaftar baru.'))
                            : ListView.builder(
                                padding: const EdgeInsets.all(16.0),
                                itemCount: pendingApps.length,
                                itemBuilder: (context, index) {
                                  return _buildApplicationCard(pendingApps[index], true);
                                },
                              ),
                      ),
                      // HISTORY TAB
                      RefreshIndicator(
                        onRefresh: () => provider.fetchRecruitmentData(),
                        child: historyApps.isEmpty
                            ? const Center(child: Text('Belum ada riwayat pendaftaran.'))
                            : ListView.builder(
                                padding: const EdgeInsets.all(16.0),
                                itemCount: historyApps.length,
                                itemBuilder: (context, index) {
                                  return _buildApplicationCard(historyApps[index], false);
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
