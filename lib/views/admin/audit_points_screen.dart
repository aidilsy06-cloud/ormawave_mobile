import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/mpm_provider.dart';

class AuditPointsScreen extends StatefulWidget {
  const AuditPointsScreen({super.key});

  @override
  State<AuditPointsScreen> createState() => _AuditPointsScreenState();
}

class _AuditPointsScreenState extends State<AuditPointsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MpmProvider>(context, listen: false).fetchPointClaims();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showImageDialog(String? proofPath) {
    if (proofPath == null || proofPath.isEmpty) return;
    final imageUrl = 'http://10.0.2.2:8000/storage/$proofPath';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Bukti Sertifikat / SK'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            InteractiveViewer(
              child: Image.network(
                imageUrl,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Icon(Icons.broken_image, size: 48, color: Colors.grey),
                        SizedBox(height: 8),
                        Text('Gagal memuat gambar bukti.'),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRejectDialog(int claimId) {
    _noteController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak Klaim Poin'),
        content: TextField(
          controller: _noteController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Masukkan alasan penolakan...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (_noteController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alasan penolakan harus diisi.')),
                );
                return;
              }
              Navigator.of(context).pop();
              final success = await Provider.of<MpmProvider>(context, listen: false)
                  .processPointClaim(claimId, 'rejected', note: _noteController.text.trim());
              
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Klaim poin berhasil ditolak.')),
                );
              }
            },
            child: const Text('Tolak', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildClaimCard(dynamic claim, bool isPending) {
    final user = claim['user'] ?? {};
    final userName = user['name'] ?? '-';
    final userNim = user['nim'] ?? '-';
    final category = claim['category'] ?? '';
    final points = claim['points'] ?? 0;
    final status = claim['status'] ?? 'pending';
    final statusNote = claim['status_note'];
    final date = claim['created_at'] != null 
        ? DateTime.parse(claim['created_at']).toLocal().toString().substring(0, 16) 
        : '-';

    Color statusColor = Colors.orange;
    String statusText = 'Pending';
    if (status == 'approved') {
      statusColor = Colors.green;
      statusText = 'Disetujui';
    } else if (status == 'rejected') {
      statusColor = Colors.red;
      statusText = 'Ditolak';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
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
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              claim['title'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textDark),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 16, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Text(
                  '$userName ($userNim)',
                  style: const TextStyle(color: AppTheme.textDark, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    category.toString().toUpperCase(),
                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.stars_rounded, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text(
                  '$points Poin',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            if (statusNote != null) ...[
              const SizedBox(height: 8),
              Text(
                'Alasan Penolakan: "$statusNote"',
                style: const TextStyle(color: Colors.red, fontSize: 13, fontStyle: FontStyle.italic),
              ),
            ],
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.image_search_rounded, size: 18),
                    label: const Text('Lihat Sertifikat'),
                    onPressed: () => _showImageDialog(claim['proof']),
                  ),
                ),
              ],
            ),
            if (isPending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        final success = await Provider.of<MpmProvider>(context, listen: false)
                            .processPointClaim(claim['id'], 'approved');
                        if (success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Klaim poin berhasil disetujui.')),
                          );
                        }
                      },
                      child: const Text('Setujui'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _showRejectDialog(claim['id']),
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
    final mpmProvider = Provider.of<MpmProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Poin Keaktifan'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Menunggu Persetujuan'),
            Tab(text: 'Riwayat Audit'),
          ],
        ),
      ),
      body: mpmProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                // PENDING TAB
                RefreshIndicator(
                  onRefresh: () => mpmProvider.fetchPointClaims(),
                  child: mpmProvider.pendingPoints.isEmpty
                      ? const Center(child: Text('Tidak ada klaim poin pending.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: mpmProvider.pendingPoints.length,
                          itemBuilder: (context, index) {
                            return _buildClaimCard(mpmProvider.pendingPoints[index], true);
                          },
                        ),
                ),
                // PROCESSED TAB
                RefreshIndicator(
                  onRefresh: () => mpmProvider.fetchPointClaims(),
                  child: mpmProvider.processedPoints.isEmpty
                      ? const Center(child: Text('Belum ada riwayat audit poin.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: mpmProvider.processedPoints.length,
                          itemBuilder: (context, index) {
                            return _buildClaimCard(mpmProvider.processedPoints[index], false);
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
