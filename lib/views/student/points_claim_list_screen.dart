import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/student_provider.dart';
import 'create_points_claim_screen.dart';

class PointsClaimListScreen extends StatefulWidget {
  const PointsClaimListScreen({super.key});

  @override
  State<PointsClaimListScreen> createState() => _PointsClaimListScreenState();
}

class _PointsClaimListScreenState extends State<PointsClaimListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).fetchPoints();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Klaim Poin Keaktifan'),
      ),
      body: Consumer<StudentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.pointClaims.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchPoints(),
            color: AppTheme.primary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Total Points Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppTheme.waveGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Poin Disetujui',
                          style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.stars_rounded, color: Colors.amber, size: 36),
                            const SizedBox(width: 8),
                            Text(
                              '${provider.totalApprovedPoints} Poin',
                              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Riwayat Klaim Poin 📝',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 16),

                  if (provider.pointClaims.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.stars_outlined, size: 64, color: AppTheme.textMuted),
                          SizedBox(height: 16),
                          Text('Belum ada riwayat klaim poin.', style: TextStyle(color: AppTheme.textMuted)),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.pointClaims.length,
                      itemBuilder: (context, index) {
                        final claim = provider.pointClaims[index];
                        final submitted = DateTime.parse(claim['created_at']);
                        final format = DateFormat('dd MMM yyyy');
                        
                        Color statusColor = AppTheme.textMuted;
                        String statusText = 'Pending';
                        if (claim['status'] == 'approved') {
                          statusColor = Colors.green;
                          statusText = 'Disetujui';
                        } else if (claim['status'] == 'rejected') {
                          statusColor = AppTheme.accent;
                          statusText = 'Ditolak';
                        }

                        // Map category
                        String catText = claim['category'];
                        switch (claim['category']) {
                          case 'pengurus': catText = 'Pengurus'; break;
                          case 'kepanitiaan': catText = 'Kepanitiaan'; break;
                          case 'seminar': catText = 'Seminar'; break;
                          case 'pelatihan': catText = 'Pelatihan'; break;
                          case 'prestasi': catText = 'Prestasi'; break;
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      format.format(submitted),
                                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        statusText,
                                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  claim['title'],
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textDark),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Kategori: $catText',
                                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                                    ),
                                    Text(
                                      '+${claim['points']} Poin',
                                      style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                  ],
                                ),
                                
                                if (claim['status'] == 'rejected' && claim['note'] != null) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accent.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppTheme.accent.withOpacity(0.2)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Catatan Penolakan:', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.bold, fontSize: 11)),
                                        const SizedBox(height: 4),
                                        Text(claim['note'], style: const TextStyle(fontSize: 12, color: AppTheme.textDark)),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreatePointsClaimScreen()),
          );
        },
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
