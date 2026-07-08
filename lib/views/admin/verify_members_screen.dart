import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/ormawa_provider.dart';

class VerifyMembersScreen extends StatefulWidget {
  final int ormawaId;

  const VerifyMembersScreen({super.key, required this.ormawaId});

  @override
  State<VerifyMembersScreen> createState() => _VerifyMembersScreenState();
}

class _VerifyMembersScreenState extends State<VerifyMembersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrmawaProvider>(context, listen: false).fetchPendingMembers(widget.ormawaId);
    });
  }

  void _verify(int registrationId, String status) async {
    final provider = Provider.of<OrmawaProvider>(context, listen: false);
    final success = await provider.verifyMember(registrationId, status);
    
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(status == 'approved' 
              ? 'Anggota berhasil disetujui!' 
              : 'Pendaftaran anggota berhasil ditolak.'),
          backgroundColor: status == 'approved' ? Colors.green : AppTheme.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Gagal memverifikasi pendaftaran.'),
          backgroundColor: AppTheme.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrmawaProvider>(context);
    final list = provider.pendingMembers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Pendaftaran'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : list.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final member = list[index];
                    final user = member['user'];
                    final regId = member['id'];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    user.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textDark),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Pending',
                                    style: TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(color: AppTheme.borderLight, height: 24),
                            _buildInfoRow(Icons.badge_outlined, 'NIM: ${user.nim ?? "-"}'),
                            const SizedBox(height: 6),
                            _buildInfoRow(Icons.email_outlined, 'Email: ${user.email}'),
                            const SizedBox(height: 6),
                            _buildInfoRow(Icons.phone_outlined, 'WA: ${user.phone ?? "-"}'),
                            const SizedBox(height: 18),
                            
                            // Action buttons
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppTheme.accent,
                                      side: const BorderSide(color: AppTheme.accent),
                                      minimumSize: const Size.fromHeight(40),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    onPressed: () => _verify(regId, 'rejected'),
                                    child: const Text('Tolak', style: TextStyle(fontSize: 14)),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size.fromHeight(40),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    onPressed: () => _verify(regId, 'approved'),
                                    child: const Text('Setujui', style: TextStyle(fontSize: 14)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.textMuted, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 64),
          const SizedBox(height: 16),
          Text(
            'Semua bersih!',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
          ),
          const SizedBox(height: 6),
          Text(
            'Tidak ada pendaftaran anggota baru yang tertunda.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
